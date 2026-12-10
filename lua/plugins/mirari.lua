-- Render custom MTG cards from YAML decks. Installed from GitHub; machines with a checkout
-- at ~/src/mirari use it instead.
local checkout = vim.fn.expand("~/src/mirari")
local has_checkout = vim.fn.isdirectory(checkout) == 1

return {
  {
    "leonardwohl/mirari",
    dir = has_checkout and checkout or nil,
    ft = "yaml",
    -- load on these too, so :MirariSetup works before any deck is open
    cmd = { "MirariSetup", "MirariInit", "MirariSchema", "MirariPreview", "MirariWatch", "MirariBuild", "MirariSheet", "MirariLint" },
    -- npm ci, not npm install: it never rewrites package-lock.json, which lazy would see as a
    -- local change and refuse to update. The browser is :MirariSetup's job: it uses the Nix
    -- wrapper's chromium, or downloads Playwright's where that can run.
    build = "npm ci --omit=dev",
    opts = {},
  },
}
