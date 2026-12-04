-- LazyVim extra: lang.docker — dockerls, docker_compose_language_service, hadolint.
-- Nix side: _extras/lang-docker.nix
local Util = require("util")

if Util.cat("lang-docker") then
  -- hadolint isn't provided by nix (broken in nixpkgs); use one from PATH if present
  if vim.fn.executable("hadolint") == 1 then
    Util.linters_by_ft.dockerfile = { "hadolint" }
  end
end

return {
  {
    "dockerls",
    for_cat = "lang-docker",
    lsp = {},
  },
  {
    "docker_compose_language_service",
    for_cat = "lang-docker",
    lsp = {},
  },
}
