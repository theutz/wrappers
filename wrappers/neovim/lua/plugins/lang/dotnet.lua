-- LazyVim extra: lang.dotnet — omnisharp (+ omnisharp-extended), fsautocomplete,
-- csharpier/fantomas, netcoredbg, neotest-dotnet. Nix side: _extras/lang-dotnet.nix
local Util = require("util")

if Util.cat("lang-dotnet") then
  Util.formatters_by_ft.cs = { "csharpier" }
  Util.formatters_by_ft.fsharp = { "fantomas" }
  -- LazyVim uses neotest-vstest (not in nixpkgs); neotest-dotnet is the older adapter
  Util.registry.neotest_adapters["neotest-dotnet"] = function()
    return require("neotest-dotnet")
  end
end

return {
  { "omnisharp-extended-lsp.nvim", for_cat = "lang-dotnet", on_require = "omnisharp_extended" },
  { "fsautocomplete", for_cat = "lang-dotnet", lsp = {} },
  {
    "omnisharp",
    for_cat = "lang-dotnet",
    lsp = {
      handlers = {
        ["textDocument/definition"] = function(...)
          return require("omnisharp_extended").handler(...)
        end,
      },
      -- LazyVim's enable_roslyn_analyzers / organize_imports_on_format / enable_import_completion
      settings = {
        FormattingOptions = { OrganizeImports = true },
        RoslynExtensionsOptions = { EnableAnalyzersSupport = true, EnableImportCompletion = true },
      },
    },
    -- registered in `after`, i.e. after core's LspAttach keymaps, so this `gd` wins
    after = function()
      Util.on_attach(function(_, buf)
        vim.keymap.set("n", "gd", function()
          require("omnisharp_extended").lsp_definitions()
        end, { buffer = buf, desc = "Goto Definition" })
      end, "omnisharp")
    end,
  },

  -- DAP: netcoredbg. No adapter plugin, so a virtual spec configures nvim-dap when it loads.
  {
    "dap-netcoredbg",
    for_cat = "lang-dotnet",
    enabled = Util.cat("dap-core"),
    on_plugin = "nvim-dap",
    load = function() end, -- nothing to packadd
    after = function()
      local dap = require("dap")
      if not dap.adapters["netcoredbg"] then
        dap.adapters["netcoredbg"] = {
          type = "executable",
          command = vim.fn.exepath("netcoredbg"),
          args = { "--interpreter=vscode" },
          options = { detached = false },
        }
      end
      for _, lang in ipairs({ "cs", "fsharp", "vb" }) do
        if not dap.configurations[lang] then
          dap.configurations[lang] = {
            {
              type = "netcoredbg",
              name = "Launch file",
              request = "launch",
              ---@diagnostic disable-next-line: redundant-parameter
              program = function()
                return vim.fn.input("Path to dll: ", vim.fn.getcwd() .. "/", "file")
              end,
              cwd = "${workspaceFolder}",
            },
          }
        end
      end
    end,
  },

  { "neotest-dotnet", for_cat = "lang-dotnet", enabled = Util.cat("test-core"), dep_of = "neotest" },
}
