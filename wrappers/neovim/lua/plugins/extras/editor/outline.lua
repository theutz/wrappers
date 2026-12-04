-- LazyVim extra: editor.outline — symbols outline sidebar (outline.nvim) on <leader>cs.
-- Nix side: _extras/editor-outline.nix
-- The edgy window for it is declared in lua/plugins/extras/ui/edgy.lua.
local Util = require("util")

if Util.cat("editor-outline") then
  -- LazyVim disables trouble's `<leader>cs` (core, lua/plugins/editor.lua).
  -- lze would load both plugins on a shared lhs, so instead of a `keys` entry
  -- map it once startup is done, replacing trouble's lazy-load stub. `:Outline`
  -- loads outline.nvim through its `cmd` trigger.
  local function map()
    vim.keymap.set("n", "<leader>cs", "<cmd>Outline<cr>", { desc = "Toggle Outline" })
  end
  if vim.v.vim_did_enter == 1 then
    map()
  else
    vim.api.nvim_create_autocmd("VimEnter", { once = true, callback = map })
  end
end

return {
  {
    "outline.nvim",
    for_cat = "editor-outline",
    cmd = "Outline",
    after = function()
      local defaults = require("outline.config").defaults
      local opts = {
        symbols = {
          icons = {},
          filter = vim.deepcopy(Util.kind_filter),
        },
        keymaps = {
          up_and_jump = "<up>",
          down_and_jump = "<down>",
        },
      }

      for kind, symbol in pairs(defaults.symbols.icons) do
        opts.symbols.icons[kind] = {
          icon = Util.icons.kinds[kind] or symbol.icon,
          hl = symbol.hl,
        }
      end
      require("outline").setup(opts)
    end,
  },
}
