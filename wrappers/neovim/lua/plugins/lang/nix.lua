-- Port of LazyVim's extras/lang/nix.lua: nil_ls, nixfmt, statix.
-- Tools come from `specs.nix.runtimePkgs` in module.nix.
local Util = require("util")

if Util.cat("nix") then
  Util.formatters_by_ft.nix = { "nixfmt" }
  Util.linters_by_ft.nix = { "statix" }
end

return {
  {
    "nil_ls",
    for_cat = "nix",
    lsp = { filetypes = { "nix" } },
  },
}
