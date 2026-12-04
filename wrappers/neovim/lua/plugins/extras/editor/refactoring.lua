-- LazyVim extra: editor.refactoring — refactoring.nvim (needs Neovim 0.12; uses async.nvim).
-- Nix side: _extras/editor-refactoring.nix. "Select Refactor" goes through vim.ui.select.
local Util = require("util")

if Util.cat("editor-refactoring") then
  table.insert(Util.registry.which_key, { "<leader>r", group = "refactor", mode = { "n", "x" } })
end

return {
  { "async.nvim", for_cat = "editor-refactoring", on_require = "async" },

  {
    "refactoring.nvim",
    for_cat = "editor-refactoring",
    event = { "BufReadPre", "BufNewFile" },
    on_require = "refactoring",
    keys = {
      {
        "<leader>rs",
        function()
          return require("refactoring").select_refactor()
        end,
        mode = { "n", "x" },
        desc = "Select Refactor",
      },
      {
        "<leader>ri",
        function()
          return require("refactoring").inline_var()
        end,
        mode = { "n", "x" },
        desc = "Inline Variable",
        expr = true,
      },
      {
        "<leader>rP",
        function()
          return require("refactoring.debug").print_loc({ output_location = "below" })
        end,
        desc = "Debug Print Location",
        expr = true,
      },
      {
        "<leader>rp",
        function()
          return require("refactoring.debug").print_var({ output_location = "below" }) .. "iw"
        end,
        mode = { "n", "x" },
        desc = "Debug Print Variable",
        expr = true,
      },
      {
        "<leader>rc",
        function()
          return require("refactoring.debug").cleanup({ restore_view = true }) .. "ag"
        end,
        desc = "Debug Cleanup",
        expr = true,
      },
      {
        "<leader>rf",
        function()
          return require("refactoring").extract_func()
        end,
        mode = { "n", "x" },
        desc = "Extract Function",
        expr = true,
      },
      {
        "<leader>rF",
        function()
          return require("refactoring").extract_func_to_file()
        end,
        mode = { "n", "x" },
        desc = "Extract Function To File",
        expr = true,
      },
      {
        "<leader>rx",
        function()
          return require("refactoring").extract_var()
        end,
        mode = { "n", "x" },
        desc = "Extract Variable",
        expr = true,
      },
    },
    after = function()
      require("refactoring").setup({})
    end,
  },
}
