-- LazyVim extra: ui.treesitter-context — show the context of the current function
-- at the top of the window. Nix side: _extras/ui-treesitter-context.nix
local Util = require("util")

return {
  {
    "nvim-treesitter-context",
    for_cat = "ui-treesitter-context",
    event = Util.LazyFile,
    on_require = "treesitter-context",
    after = function()
      local tsc = require("treesitter-context")
      Snacks.toggle({
        name = "Treesitter Context",
        get = tsc.enabled,
        set = function(state)
          if state then
            tsc.enable()
          else
            tsc.disable()
          end
        end,
      }):map("<leader>ut")
      tsc.setup({ mode = "cursor", max_lines = 3 })
    end,
  },
}
