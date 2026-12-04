-- LazyVim extra: lang.rust — rustaceanvim (rust-analyzer + codelldb), crates.nvim,
-- and rustaceanvim's neotest adapter (with test-core).
-- Nix side: _extras/lang-rust.nix
local Util = require("util")

-- "rust-analyzer" (default) or "bacon-ls". bacon-ls isn't shipped by
-- lang-rust.nix; with it, rust-analyzer's own diagnostics are just turned off.
local diagnostics = vim.g.lazyvim_rust_diagnostics or "rust-analyzer"

if Util.cat("lang-rust") then
  -- loaded through rustaceanvim's `on_require` below
  Util.registry.neotest_adapters["rustaceanvim.neotest"] = function()
    return require("rustaceanvim.neotest")
  end
end

--- codelldb adapter from the `codelldb` on PATH (lang-rust.nix symlinks it from
--- vscode-extensions.vadimcn.vscode-lldb), with liblldb from the same extension.
local function codelldb_adapter()
  local codelldb = vim.fn.exepath("codelldb")
  if codelldb == "" then
    return nil
  end
  -- <ext>/adapter/codelldb → <ext>/lldb/lib/liblldb.{dylib,so}
  local ext = vim.fs.dirname(vim.fs.dirname(vim.uv.fs_realpath(codelldb) or codelldb))
  local lib_ext = vim.uv.os_uname().sysname == "Linux" and ".so" or ".dylib"
  local liblldb = ext .. "/lldb/lib/liblldb" .. lib_ext
  if not vim.uv.fs_stat(liblldb) then
    -- same as rustaceanvim's own default for a `codelldb` on PATH
    return {
      type = "server",
      host = "127.0.0.1",
      port = "${port}",
      executable = { command = codelldb, args = { "--port", "${port}" } },
    }
  end
  return require("rustaceanvim.config").get_codelldb_adapter(codelldb, liblldb)
end

return {
  -- LSP for Cargo.toml
  {
    "crates.nvim",
    for_cat = "lang-rust",
    event = { "BufRead Cargo.toml" },
    after = function()
      require("crates").setup({
        completion = {
          crates = {
            enabled = true,
          },
        },
        lsp = {
          enabled = true,
          actions = true,
          completion = true,
          hover = true,
        },
      })
    end,
  },

  {
    "rustaceanvim",
    for_cat = "lang-rust",
    -- not lazy (as in LazyVim): rustaceanvim lazy-loads itself, and it starts
    -- rust-analyzer from its ftplugin, which a FileType-triggered packadd misses.
    lazy = false,
    before = function()
      local opts = {
        server = {
          on_attach = function(_, bufnr)
            vim.keymap.set("n", "<leader>cR", function()
              vim.cmd.RustLsp("codeAction")
            end, { desc = "Code Action", buffer = bufnr })
            vim.keymap.set("n", "<leader>dr", function()
              vim.cmd.RustLsp("debuggables")
            end, { desc = "Rust Debuggables", buffer = bufnr })
          end,
          default_settings = {
            -- rust-analyzer language server configuration
            ["rust-analyzer"] = {
              cargo = {
                allFeatures = true,
                loadOutDirsFromCheck = true,
                buildScripts = {
                  enable = true,
                },
              },
              -- Add clippy lints for Rust if using rust-analyzer
              checkOnSave = diagnostics == "rust-analyzer",
              -- Enable diagnostics if using rust-analyzer
              diagnostics = {
                enable = diagnostics == "rust-analyzer",
              },
              procMacro = {
                enable = true,
              },
              files = {
                exclude = {
                  ".direnv",
                  ".git",
                  ".jj",
                  ".github",
                  ".gitlab",
                  "bin",
                  "node_modules",
                  "target",
                  "venv",
                  ".venv",
                },
                -- Avoid Roots Scanned hanging, see https://github.com/rust-lang/rust-analyzer/issues/12613#issuecomment-2096386344
                watcher = "client",
              },
            },
          },
        },
      }
      if Util.cat("dap-core") then
        -- resolved lazily: rustaceanvim.config is only requireable once loaded
        opts.dap = {
          adapter = function()
            return codelldb_adapter() or false
          end,
        }
      end
      vim.g.rustaceanvim = vim.tbl_deep_extend("keep", vim.g.rustaceanvim or {}, opts)
      if vim.fn.executable("rust-analyzer") == 0 then
        vim.notify(
          "**rust-analyzer** not found in PATH, please install it.\nhttps://rust-analyzer.github.io/",
          vim.log.levels.ERROR,
          { title = "rustaceanvim" }
        )
      end
    end,
  },
}
