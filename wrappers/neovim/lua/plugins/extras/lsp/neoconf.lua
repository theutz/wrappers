-- LazyVim extra: lsp.neoconf — per-project / global LSP settings from json files
-- (.neoconf.json, .vscode/settings.json, coc/nlsp). Nix side: _extras/lsp-neoconf.nix
--
-- Load order: neoconf must be set up before any server is configured. lze's
-- `dep_of = "nvim-lspconfig"` would run neoconf's setup *before* lspconfig is
-- packadd-ed, but neoconf.setup() requires `lspconfig.util`, so it would fail.
-- `on_plugin` runs right after lspconfig is packadd-ed, which is still before
-- any `lsp = {...}` server spec calls vim.lsp.config()/vim.lsp.enable().

return {
  {
    "neoconf.nvim",
    for_cat = "lsp-neoconf",
    cmd = "Neoconf",
    on_require = "neoconf",
    on_plugin = "nvim-lspconfig",
    after = function()
      require("neoconf").setup({})

      -- neoconf injects settings through lspconfig's legacy `setup()` hook
      -- (lspconfig.util.on_setup), which vim.lsp.config()/enable() never call.
      -- Merge its settings in at client start instead. (A server whose own
      -- config defines `before_init` overrides this "*" default.)
      vim.lsp.config("*", {
        before_init = function(_, config)
          local ok, settings = pcall(function()
            return require("neoconf").get("lspconfig." .. config.name, {}, { file = config.root_dir })
          end)
          if ok and type(settings) == "table" and next(settings) then
            config.settings = vim.tbl_deep_extend("force", config.settings or {}, settings)
          end
        end,
      })
    end,
  },
}
