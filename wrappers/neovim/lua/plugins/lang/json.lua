-- LazyVim extra: lang.json — jsonls with SchemaStore.nvim schemas.
-- Nix side: _extras/lang-json.nix (also ships SchemaStore.nvim for lang/yaml.lua)

return {
  -- json/yaml schema support (loaded by jsonls/yamlls `before_init`)
  {
    "SchemaStore.nvim",
    for_cat = "lang-json",
    on_require = "schemastore",
  },

  {
    "jsonls",
    for_cat = "lang-json",
    lsp = {
      -- lazy-load schemastore when needed
      before_init = function(_, new_config)
        new_config.settings.json.schemas = new_config.settings.json.schemas or {}
        vim.list_extend(new_config.settings.json.schemas, require("schemastore").json.schemas())
      end,
      settings = {
        json = {
          format = {
            enable = true,
          },
          validate = { enable = true },
        },
      },
    },
  },
}
