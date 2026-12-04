-- LazyVim extra: editor.mini-move — move lines/selections with Alt+hjkl.
-- Nix side: _extras/editor-mini-move.nix
local Util = require("util")

return {
  {
    "mini.move",
    for_cat = "editor-mini-move",
    event = Util.VeryLazy,
    after = function()
      require("mini.move").setup({})
    end,
  },
}
