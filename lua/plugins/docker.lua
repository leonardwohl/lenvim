local wrapper = require("config.wrapper")

return {
  -- The Nix wrapper doesn't ship hadolint (its Haskell deps break often); drop the extra's linter there
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = {
      linters_by_ft = {
        dockerfile = wrapper.has("hadolint") and { "hadolint" } or {},
      },
    },
  },
}
