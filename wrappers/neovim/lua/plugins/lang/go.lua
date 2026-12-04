-- LazyVim extra: lang.go — gopls, goimports/gofumpt, golangci-lint,
-- nvim-dap-go (with dap-core) and neotest-golang (with test-core).
-- Nix side: _extras/lang-go.nix
local Util = require("util")

if Util.cat("lang-go") then
  Util.formatters_by_ft.go = { "goimports", "gofumpt" }
  Util.linters_by_ft.go = { "golangcilint" }

  Util.registry.neotest_adapters["neotest-golang"] = function()
    return require("neotest-golang")({
      -- Here we can set options for neotest-golang, e.g.
      -- go_test_args = { "-v", "-race", "-count=1", "-timeout=60s" },
      dap_go_enabled = Util.cat("dap-core"), -- requires nvim-dap-go
    })
  end

  -- workaround for gopls not supporting semanticTokensProvider
  -- https://github.com/golang/go/issues/54531#issuecomment-1464982242
  Util.on_attach(function(client)
    if
      client.config
      and client.config.init_options
      and client.config.init_options.semanticTokens
      and not client.server_capabilities.semanticTokensProvider
    then
      local semantic = client.config.capabilities.textDocument.semanticTokens
      client.server_capabilities.semanticTokensProvider = {
        full = true,
        legend = {
          tokenTypes = semantic.tokenTypes,
          tokenModifiers = semantic.tokenModifiers,
        },
        range = true,
      }
    end
  end, "gopls")
end

return {
  {
    "gopls",
    for_cat = "lang-go",
    lsp = {
      init_options = {
        semanticTokens = true,
      },
      settings = {
        gopls = {
          gofumpt = true,
          codelenses = {
            gc_details = false,
            generate = true,
            regenerate_cgo = true,
            run_govulncheck = true,
            test = true,
            tidy = true,
            upgrade_dependency = true,
            vendor = true,
          },
          hints = {
            assignVariableTypes = true,
            compositeLiteralFields = true,
            compositeLiteralTypes = true,
            constantValues = true,
            functionTypeParameters = true,
            parameterNames = true,
            rangeVariableTypes = true,
          },
          analyses = {
            nilness = true,
            unusedparams = true,
            unusedwrite = true,
            useany = true,
          },
          usePlaceholders = true,
          completeUnimported = true,
          staticcheck = true,
          directoryFilters = { "-.git", "-.vscode", "-.idea", "-.vscode-test", "-node_modules" },
        },
      },
    },
  },
  {
    "nvim-dap-go",
    for_cat = "lang-go",
    enabled = Util.cat("dap-core"),
    on_plugin = "nvim-dap",
    on_require = "dap-go",
    after = function()
      require("dap-go").setup({})
    end,
  },
  {
    "neotest-golang",
    for_cat = "lang-go",
    enabled = Util.cat("test-core"),
    dep_of = "neotest",
  },
}
