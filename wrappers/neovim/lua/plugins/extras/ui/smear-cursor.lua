-- LazyVim extra: ui.smear-cursor — animates cursor movement with a smear effect.
-- Nix side: _extras/ui-smear-cursor.nix
-- (LazyVim also turns off mini.animate's cursor animation; mini.animate isn't installed.)
local Util = require("util")

return {
  {
    "smear-cursor.nvim",
    for_cat = "ui-smear-cursor",
    -- LazyVim: `cond = vim.g.neovide == nil` (no trigger → never loads in Neovide)
    lazy = true,
    event = vim.g.neovide == nil and Util.VeryLazy or nil,
    after = function()
      require("smear_cursor").setup({
        hide_target_hack = true,
        cursor_color = "none",
      })
    end,
  },
}
