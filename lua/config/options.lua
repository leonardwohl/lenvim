-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- rex is libghostty-based but snacks.image doesn't detect it by name; tell snacks it speaks
-- the kitty graphics protocol so mirari previews render inline instead of via rex-open.
if vim.env.TERM_PROGRAM == "rex" then
  vim.env.SNACKS_GHOSTTY = "1"
end
