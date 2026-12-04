-- LazyVim extra: util.dot — language support for dotfiles: filetype detection,
-- bashls (+ shellcheck). Nix side: _extras/util-dot.nix
-- All treesitter grammars (git_config, hyprlang, fish, rasi…) are installed by nix,
-- so LazyVim's conditional `ensure_installed` additions are not needed.
local Util = require("util")

if Util.cat("util-dot") then
  vim.filetype.add({
    extension = { rasi = "rasi", rofi = "rasi", wofi = "rasi" },
    filename = {
      ["vifmrc"] = "vim",
    },
    pattern = {
      [".*/waybar/config"] = "jsonc",
      [".*/mako/config"] = "dosini",
      [".*/kitty/.+%.conf"] = "kitty",
      [".*/hypr/.+%.conf"] = "hyprlang",
      ["%.env%.[%w_.-]+"] = "sh",
    },
  })
  vim.treesitter.language.register("bash", "kitty")
end

return {
  {
    "bashls",
    for_cat = "util-dot",
    lsp = {},
  },
}
