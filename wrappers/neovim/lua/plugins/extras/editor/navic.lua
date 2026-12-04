-- LazyVim extra: editor.navic — LSP symbol breadcrumbs (where you are in the code)
-- in the statusline. Nix side: _extras/editor-navic.nix
local Util = require("util")

if Util.cat("editor-navic") then
  -- attach to every client that can provide document symbols
  Util.on_attach(function(client, buf)
    if client:supports_method("textDocument/documentSymbol", buf) then
      require("nvim-navic").attach(client, buf)
    end
  end)

  -- lualine integration (LazyVim only adds it when trouble's lualine symbols
  -- are off, i.e. `vim.g.trouble_lualine = false`)
  table.insert(Util.registry.lualine.lualine_c, {
    "navic",
    color_correction = "dynamic",
    cond = function()
      return not vim.g.trouble_lualine
    end,
  })
end

return {
  {
    "nvim-navic",
    for_cat = "editor-navic",
    -- nvim-navic ships the lualine component (lualine.components.navic)
    on_require = { "nvim-navic", "lualine.components.navic" },
    beforeAll = function()
      vim.g.navic_silence = true
    end,
    after = function()
      require("nvim-navic").setup({
        separator = " ",
        highlight = true,
        depth_limit = 5,
        icons = Util.icons.kinds,
        lazy_update_context = true,
      })
    end,
  },
}
