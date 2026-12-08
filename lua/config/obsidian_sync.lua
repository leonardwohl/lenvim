-- Auto-sync the Obsidian vault with git.
--   * opening a vault file -> git pull --rebase --autostash (then reload buffers)
--   * :w on a vault file   -> git add -A, commit, pull --rebase, push
--   * quitting Neovim      -> waits for any in-flight sync to finish
-- Never force-pushes. On any failure it warns and stops.

local M = {}

local vault ---@type string
local queue = {} ---@type string[]  -- pending tasks: "pull" | "sync"
local busy = false
local last_pull = 0
local PULL_THROTTLE_S = 60

local function notify(msg, level)
  vim.notify(msg, level or vim.log.levels.INFO, { title = "obsidian-sync" })
end

local function in_vault(buf)
  local name = vim.api.nvim_buf_get_name(buf)
  if name == "" or vim.bo[buf].buftype ~= "" then
    return false
  end
  local path = vim.uv.fs_realpath(name) or name
  return path:sub(1, #vault + 1) == vault .. "/"
end

-- Run git asynchronously from inside a coroutine; returns vim.SystemCompleted.
local function git(args)
  local co = coroutine.running()
  vim.system(vim.list_extend({ "git" }, args), {
    cwd = vault,
    text = true,
    env = { GIT_TERMINAL_PROMPT = "0" },
  }, function(res)
    vim.schedule(function()
      coroutine.resume(co, res)
    end)
  end)
  return coroutine.yield()
end

-- Returns true on success; warns and returns false otherwise.
local function ok(res, what)
  if res.code == 0 then
    return true
  end
  local err = vim.trim((res.stderr ~= "" and res.stderr) or res.stdout or "")
  notify(what .. " failed:\n" .. err, vim.log.levels.WARN)
  return false
end

local function rebase_in_progress()
  local gitdir = vault .. "/.git/"
  return vim.uv.fs_stat(gitdir .. "rebase-merge") or vim.uv.fs_stat(gitdir .. "rebase-apply")
end

local function pull()
  local res = git({ "pull", "--rebase", "--autostash" })
  if ok(res, "git pull") then
    last_pull = os.time()
    vim.cmd("checktime") -- reload buffers changed on disk
    return true
  end
  return false
end

local tasks = {
  pull = pull,
  sync = function()
    if not ok(git({ "add", "-A" }), "git add") then
      return
    end
    -- exit 1 = something staged
    if git({ "diff", "--cached", "--quiet" }).code == 1 then
      local msg = "vault backup: " .. os.date("%Y-%m-%d %H:%M:%S")
      if not ok(git({ "commit", "-q", "-m", msg }), "git commit") then
        return
      end
    end
    -- pull first so the push isn't rejected if the phone pushed meanwhile
    if pull() then
      ok(git({ "push", "-q" }), "git push")
    end
  end,
}

local function run_queue()
  if busy or #queue == 0 then
    return
  end
  busy = true
  local task = table.remove(queue, 1)
  coroutine.wrap(function()
    if rebase_in_progress() then
      notify("rebase in progress in " .. vault .. " — resolve it manually; sync paused", vim.log.levels.ERROR)
      queue = {}
    else
      tasks[task]()
    end
    busy = false
    run_queue()
  end)()
end

local function enqueue(task)
  if queue[#queue] ~= task then -- collapse duplicates
    table.insert(queue, task)
  end
  run_queue()
end

function M.setup(opts)
  opts = opts or {}
  local path = vim.fn.expand(opts.path or "~/obsidian")
  vault = vim.uv.fs_realpath(path)
  if not vault or not vim.uv.fs_stat(vault .. "/.git") then
    return
  end

  local group = vim.api.nvim_create_augroup("obsidian_sync", { clear = true })

  vim.api.nvim_create_autocmd("BufReadPost", {
    group = group,
    callback = function(ev)
      if in_vault(ev.buf) and os.time() - last_pull >= PULL_THROTTLE_S then
        enqueue("pull")
      end
    end,
  })

  vim.api.nvim_create_autocmd("BufWritePost", {
    group = group,
    callback = function(ev)
      if in_vault(ev.buf) then
        enqueue("sync")
      end
    end,
  })

  vim.api.nvim_create_autocmd("VimLeavePre", {
    group = group,
    callback = function()
      if busy or #queue > 0 then
        vim.wait(20000, function()
          return not busy and #queue == 0
        end, 50)
      end
    end,
  })
end

return M
