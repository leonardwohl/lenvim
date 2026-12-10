-- Render custom MTG cards from YAML decks. Installed from GitHub; machines with a checkout
-- at ~/src/mirari use it instead.
local checkout = vim.fn.expand("~/src/mirari")
local has_checkout = vim.fn.isdirectory(checkout) == 1
local wrapper = require("config.wrapper")

return {
  {
    "leonardwohl/mirari",
    dir = has_checkout and checkout or nil,
    ft = "yaml",
    -- load on these too, so :MirariSetup works before any deck is open
    cmd = { "MirariSetup", "MirariInit", "MirariSchema", "MirariPreview", "MirariWatch", "MirariBuild", "MirariSheet", "MirariLint" },
    -- Under the Nix wrapper on Linux, nixpkgs' chromium is on PATH and Playwright's download
    -- can't run (NixOS), so skip it; mirari falls back to the system chromium.
    -- npm ci, not npm install: install never rewrites package-lock.json, which lazy then
    -- sees as a local change and refuses to update.
    build = (wrapper.active and vim.fn.executable("chromium") == 1) and "npm ci --omit=dev"
      or "npm ci --omit=dev && npx playwright install chromium",
    opts = {},
  },
}
