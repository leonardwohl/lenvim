-- Markdown editing on top of LazyVim's lang.markdown extra (enabled in lazyvim.json).
local vault = vim.fn.expand("~/obsidian")

return {
  -- List continuation on <CR>/o, renumbering, checkbox toggling
  {
    "bullets-vim/bullets.vim",
    ft = { "markdown", "text", "gitcommit" },
    init = function()
      vim.g.bullets_enabled_file_types = { "markdown", "text", "gitcommit" }
      -- Its defaults, except checkbox toggle: <leader>x is LazyVim's diagnostics/Trouble group
      vim.g.bullets_checkbox_markers = " x" -- [ ]/[x] like Obsidian (default cycles partial states and [X])
      vim.g.bullets_set_mappings = 0
      vim.g.bullets_custom_mappings = {
        { "imap", "<cr>", "<Plug>(bullets-newline)" },
        { "inoremap", "<C-cr>", "<cr>" },
        { "nmap", "o", "<Plug>(bullets-newline)" },
        { "vmap", "gN", "<Plug>(bullets-renumber)" },
        { "nmap", "gN", "<Plug>(bullets-renumber)" },
        { "nmap", "<leader>ct", "<Plug>(bullets-toggle-checkbox)" },
        { "imap", "<C-t>", "<Plug>(bullets-demote)" },
        { "nmap", ">>", "<Plug>(bullets-demote)" },
        { "vmap", ">", "<Plug>(bullets-demote)" },
        { "imap", "<C-d>", "<Plug>(bullets-promote)" },
        { "nmap", "<<", "<Plug>(bullets-promote)" },
        { "vmap", "<", "<Plug>(bullets-promote)" },
      }
    end,
  },

  -- Obsidian vault support: [[wiki links]], backlinks, daily notes, search
  {
    "obsidian-nvim/obsidian.nvim",
    version = "*",
    ft = "markdown",
    cond = vim.uv.fs_stat(vault) ~= nil,
    opts = {
      workspaces = { { name = "notes", path = vault } },
      legacy_commands = false, -- `:Obsidian <cmd>` only, not the deprecated `:ObsidianCmd`
      -- Default rewrites id/aliases/tags frontmatter on every save; keep notes as written
      frontmatter = { enabled = false },
      -- Name new notes by their title, like the Obsidian app (default is a random id)
      note_id_func = function(title)
        return title or require("obsidian.builtin").zettel_id()
      end,
      -- render-markdown.nvim (from the markdown extra) does the in-buffer rendering
      ui = { enable = false },
      -- Only the checkbox states the Obsidian app understands
      checkbox = { order = { " ", "x" } },
    },
  },

  -- Prose completion: friendly-snippets' markdown snippets (prefixes like "t", "n", "date")
  -- match almost any word, and with the first item preselected <CR> accepted them.
  -- In markdown: only links/tags/headings (obsidian-ls, marksman) and paths, nothing preselected.
  {
    "saghen/blink.cmp",
    opts = {
      sources = { per_filetype = { markdown = { "lsp", "path" } } },
      completion = {
        list = {
          selection = {
            preselect = function()
              return vim.bo.filetype ~= "markdown"
            end,
          },
        },
      },
    },
  },

  -- Don't let prettier/markdownlint rewrite notes on save: every save is auto-pushed
  {
    "LazyVim/LazyVim",
    init = function()
      vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
        group = vim.api.nvim_create_augroup("vault_no_autoformat", { clear = true }),
        pattern = vault .. "/*",
        callback = function(ev)
          vim.b[ev.buf].autoformat = false
        end,
      })
    end,
  },
}
