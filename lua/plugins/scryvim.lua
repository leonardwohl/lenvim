-- Installed from GitHub; machines with a checkout at ~/src/scryvim use it instead.
local checkout = vim.fn.expand("~/src/scryvim")
local has_checkout = vim.fn.isdirectory(checkout) == 1

return {
  {
    "leonardwohl/scryvim",
    dir = has_checkout and checkout or nil,
    branch = "main", -- track main, not tagged releases
    version = false,
    lazy = false, -- plugin/ registers the deck filetype, so ft-based lazy loading can't trigger
    init = function()
      vim.g.scryvim = { type_colors = true, icons = true, pane = { tags = true, images = false } }
    end,
    keys = {
      { "<leader>ms", "<Plug>(scryvim-search)", desc = "Scryvim search" },
      { "<leader>mo", "<Plug>(scryvim-sort)", mode = { "n", "x" }, desc = "Scryvim sort" },
      { "<leader>mp", "<Plug>(scryvim-pane)", desc = "Scryvim pane" },
      { "<leader>mP", "<Plug>(scryvim-printing)", desc = "Scryvim printing" },
      { "<leader>mm", "<Plug>(scryvim-matches)", desc = "Scryvim matches" },
    },
  },
  {
    -- deck size and mana symbols in deck buffers; empty elsewhere
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      table.insert(opts.sections.lualine_x, 1, "scryvim")
    end,
  },
}
