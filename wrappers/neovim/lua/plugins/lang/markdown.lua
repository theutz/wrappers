-- LazyVim extra: lang.markdown — marksman, markdownlint-cli2, markdown-toc,
-- markdown-preview.nvim and render-markdown.nvim. (prettier comes from formatting-prettier.)
-- Nix side: _extras/lang-markdown.nix
local Util = require("util")

if Util.cat("lang-markdown") then
  vim.filetype.add({
    extension = { mdx = "markdown.mdx" },
  })

  Util.formatters["markdown-toc"] = {
    condition = function(_, ctx)
      for _, line in ipairs(vim.api.nvim_buf_get_lines(ctx.buf, 0, -1, false)) do
        if line:find("<!%-%- toc %-%->") then
          return true
        end
      end
    end,
  }
  Util.formatters["markdownlint-cli2"] = {
    condition = function(_, ctx)
      local diag = vim.tbl_filter(function(d)
        return d.source == "markdownlint"
      end, vim.diagnostic.get(ctx.buf))
      return #diag > 0
    end,
  }
  -- LazyVim: { "prettier", "markdownlint-cli2", "markdown-toc" }; prettier is
  -- added by the formatting-prettier extra.
  Util.extend(Util.formatters_by_ft, "markdown", { "markdownlint-cli2", "markdown-toc" })
  Util.extend(Util.formatters_by_ft, "markdown.mdx", { "markdownlint-cli2", "markdown-toc" })

  Util.linters_by_ft.markdown = { "markdownlint-cli2" }
end

return {
  {
    "marksman",
    for_cat = "lang-markdown",
    lsp = {},
  },

  -- Markdown preview
  {
    "markdown-preview.nvim",
    for_cat = "lang-markdown",
    cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
    keys = {
      {
        "<leader>cp",
        ft = "markdown",
        "<cmd>MarkdownPreviewToggle<cr>",
        desc = "Markdown Preview",
      },
    },
    after = function()
      vim.cmd([[do FileType]])
    end,
  },

  {
    "render-markdown.nvim",
    for_cat = "lang-markdown",
    ft = { "markdown", "norg", "rmd", "org", "codecompanion" },
    after = function()
      require("render-markdown").setup({
        code = {
          sign = false,
          width = "block",
          right_pad = 1,
        },
        heading = {
          sign = false,
          icons = {},
        },
        checkbox = {
          enabled = false,
        },
      })
      Snacks.toggle({
        name = "Render Markdown",
        get = require("render-markdown").get,
        set = require("render-markdown").set,
      }):map("<leader>um")
    end,
  },
}
