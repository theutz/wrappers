-- LazyVim extra: editor.mini-diff — git diff signs/overlay with mini.diff (replaces gitsigns).
-- Nix side: _extras/editor-mini-diff.nix
-- Disabling gitsigns and pointing the lualine `diff` source at
-- `vim.b.minidiff_summary` happen in core (lua/plugins/{editor,ui}.lua).
local Util = require("util")

return {
  {
    "mini.diff",
    for_cat = "editor-mini-diff",
    event = Util.VeryLazy,
    on_require = "mini.diff",
    keys = {
      {
        "<leader>go",
        function()
          require("mini.diff").toggle_overlay(0)
        end,
        desc = "Toggle mini.diff overlay",
      },
    },
    after = function()
      require("mini.diff").setup({
        view = {
          style = "sign",
          signs = {
            add = "▎",
            change = "▎",
            delete = "",
          },
        },
      })
      Snacks.toggle({
        name = "Mini Diff Signs",
        get = function()
          return vim.g.minidiff_disable ~= true
        end,
        set = function(state)
          vim.g.minidiff_disable = not state
          if state then
            require("mini.diff").enable(0)
          else
            require("mini.diff").disable(0)
          end
          -- HACK: redraw to update the signs
          vim.defer_fn(function()
            vim.cmd([[redraw!]])
          end, 200)
        end,
      }):map("<leader>uG")
    end,
  },
}
