-- Port of LazyVim's lua/lazyvim/plugins/formatting.lua.
-- Format on save with conform.nvim (LSP fallback); toggle with <leader>uf / <leader>uF.
local Util = require("util")

return {
  {
    "conform.nvim",
    cmd = "ConformInfo",
    event = "BufWritePre",
    on_require = "conform",
    keys = {
      {
        "<leader>cF",
        function()
          require("conform").format({ formatters = { "injected" }, timeout_ms = 3000 })
        end,
        mode = { "n", "x" },
        desc = "Format Injected Langs",
      },
    },
    after = function()
      require("conform").setup({
        default_format_opts = {
          timeout_ms = 3000,
          async = false,
          quiet = false,
          lsp_format = "fallback",
        },
        formatters_by_ft = Util.formatters_by_ft,
        formatters = vim.tbl_deep_extend("force", {
          injected = { options = { ignore_errors = true } },
        }, Util.formatters),
        format_on_save = function(buf)
          if require("util.format").enabled(buf) then
            return {}
          end
        end,
      })
    end,
  },
}
