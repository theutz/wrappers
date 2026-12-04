-- LazyVim extra: editor.overseer — task runner.
-- Nix side: _extras/editor-overseer.nix. neotest/nvim-dap integration lives in
-- extras/test/core.lua and extras/dap/core.lua (they check for overseer).
local Util = require("util")

if Util.cat("editor-overseer") then
  table.insert(Util.registry.which_key, { "<leader>o", group = "overseer" })
end

return {
  {
    "overseer.nvim",
    for_cat = "editor-overseer",
    cmd = {
      "OverseerOpen",
      "OverseerClose",
      "OverseerToggle",
      "OverseerRun",
      "OverseerTaskAction",
    },
    on_require = { "overseer", "neotest.consumers.overseer" },
    -- stylua: ignore
    keys = {
      { "<leader>ow", "<cmd>OverseerToggle!<cr>",    desc = "Task list" },
      { "<leader>oo", "<cmd>OverseerRun<cr>",        desc = "Run task" },
      { "<leader>ot", "<cmd>OverseerTaskAction<cr>", desc = "Task action" },
    },
    after = function()
      require("overseer").setup({
        dap = false,
        task_list = {
          keymaps = {
            ["<C-j>"] = false,
            ["<C-k>"] = false,
          },
        },
        form = {
          win_opts = {
            winblend = 0,
          },
        },
        task_win = {
          win_opts = {
            winblend = 0,
          },
        },
      })
    end,
  },
}
