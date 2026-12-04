-- LazyVim extra: editor.inc-rename — incremental LSP rename with command preview.
-- Nix side: _extras/editor-inc-rename.nix
-- The noice `inc_rename` preset lives in lua/plugins/ui.lua (core).
local Util = require("util")

if Util.cat("editor-inc-rename") then
  -- Override the core `<leader>cr` (lua/plugins/lsp.lua). Both are buffer-local
  -- and set on LspAttach; the core autocmd is created later than this one, so
  -- defer ours to run after it.
  Util.on_attach(function(client, buf)
    if not client:supports_method("textDocument/rename", buf) then
      return
    end
    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(buf) then
        return
      end
      vim.keymap.set("n", "<leader>cr", function()
        local inc_rename = require("inc_rename")
        return ":" .. inc_rename.config.cmd_name .. " " .. vim.fn.expand("<cword>")
      end, { buffer = buf, expr = true, desc = "Rename (inc-rename.nvim)", silent = true })
    end)
  end)
end

return {
  {
    "inc-rename.nvim",
    for_cat = "editor-inc-rename",
    cmd = "IncRename",
    on_require = "inc_rename",
    after = function()
      require("inc_rename").setup({})
    end,
  },
}
