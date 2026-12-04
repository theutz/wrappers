-- LazyVim extra: lang.yaml — yamlls with SchemaStore.nvim schemas.
-- Nix side: _extras/lang-yaml.nix. SchemaStore.nvim (and its lze spec) belong
-- to lang-json; without it yamlls just runs without the extra schemas.

return {
  {
    "yamlls",
    for_cat = "lang-yaml",
    lsp = {
      -- Have to add this for yamlls to understand that we support line folding
      capabilities = {
        textDocument = {
          foldingRange = {
            dynamicRegistration = false,
            lineFoldingOnly = true,
          },
        },
      },
      -- lazy-load schemastore when needed
      before_init = function(_, new_config)
        local ok, schemastore = pcall(require, "schemastore")
        if ok then
          new_config.settings.yaml.schemas =
            vim.tbl_deep_extend("force", new_config.settings.yaml.schemas or {}, schemastore.yaml.schemas())
        end
      end,
      settings = {
        redhat = { telemetry = { enabled = false } },
        yaml = {
          keyOrdering = false,
          format = {
            enable = true,
          },
          validate = true,
          schemaStore = {
            -- Must disable built-in schemaStore support to use
            -- schemas from SchemaStore.nvim plugin
            enable = false,
            -- Avoid TypeError: Cannot read properties of undefined (reading 'length')
            url = "",
          },
        },
      },
    },
  },
}
