-- LazyVim extra: lang.typst — tinymist, typstyle, typst-preview.nvim.
-- Nix side: _extras/lang-typst.nix
local Util = require("util")

if Util.cat("lang-typst") then
  Util.formatters_by_ft.typst = { "typstyle", lsp_format = "prefer" }
end

-- LazyVim.lsp.execute stand-in for tinymist.pinMain
local function pin_main()
  local buf_name = vim.api.nvim_buf_get_name(0)
  local file_name = vim.fn.fnamemodify(buf_name, ":t")
  local client = vim.lsp.get_clients({ name = "tinymist", bufnr = 0 })[1]
  if not client then
    return
  end
  client:exec_cmd({ title = "Pin Main", command = "tinymist.pinMain", arguments = { buf_name } }, { bufnr = 0 })
  vim.notify("Tinymist: Pinned " .. file_name, vim.log.levels.INFO)
end

return {
  {
    "tinymist",
    for_cat = "lang-typst",
    lsp = {
      settings = {
        formatterMode = "typstyle",
      },
    },
    before = function()
      Util.on_attach(function(_, buf)
        vim.keymap.set("n", "<leader>cP", pin_main, { buffer = buf, desc = "Pin main file" })
      end, "tinymist")
    end,
  },
  {
    "typst-preview.nvim",
    for_cat = "lang-typst",
    cmd = { "TypstPreview", "TypstPreviewToggle", "TypstPreviewUpdate" },
    keys = {
      {
        "<leader>cp",
        ft = "typst",
        "<cmd>TypstPreviewToggle<cr>",
        desc = "Toggle Typst Preview",
      },
    },
    after = function()
      require("typst-preview").setup({
        dependencies_bin = {
          tinymist = "tinymist",
        },
      })
    end,
  },
}
