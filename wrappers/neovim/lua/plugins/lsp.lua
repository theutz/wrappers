-- Port of LazyVim's lua/lazyvim/plugins/lsp (+ snacks_picker LSP keys).
-- Language servers are declared in lua/plugins/lang/*.lua as lze specs with an
-- `lsp` table; the binaries come from module.nix `runtimePkgs` (no Mason).
local Util = require("util")
local icons = Util.icons.diagnostics

local function code_action(kind)
  return function()
    vim.lsp.buf.code_action({ apply = true, context = { only = { kind }, diagnostics = {} } })
  end
end

-- `servers["*"].keys` from LazyVim; `has` = LSP method required on the client.
-- stylua: ignore
local keys = {
  { "<leader>cl", function() Snacks.picker.lsp_config() end, desc = "Lsp Info" },
  { "gd", function() Snacks.picker.lsp_definitions() end, desc = "Goto Definition", has = "definition" },
  { "gr", function() Snacks.picker.lsp_references() end, nowait = true, desc = "References" },
  { "gI", function() Snacks.picker.lsp_implementations() end, desc = "Goto Implementation" },
  { "gy", function() Snacks.picker.lsp_type_definitions() end, desc = "Goto T[y]pe Definition" },
  { "gD", vim.lsp.buf.declaration, desc = "Goto Declaration" },
  { "K", function() return vim.lsp.buf.hover() end, desc = "Hover" },
  { "gK", function() return vim.lsp.buf.signature_help() end, desc = "Signature Help", has = "signatureHelp" },
  { "<c-k>", function() return vim.lsp.buf.signature_help() end, mode = "i", desc = "Signature Help", has = "signatureHelp" },
  { "<leader>ca", vim.lsp.buf.code_action, desc = "Code Action", mode = { "n", "x" }, has = "codeAction" },
  { "<leader>cc", vim.lsp.codelens.run, desc = "Run Codelens", mode = { "n", "x" }, has = "codeLens" },
  { "<leader>cC", function() vim.lsp.codelens.enable(true, { bufnr = 0 }) end, desc = "Refresh & Display Codelens", has = "codeLens" },
  { "<leader>cR", function() Snacks.rename.rename_file() end, desc = "Rename File", has = { "workspace/didRenameFiles", "workspace/willRenameFiles" } },
  { "<leader>cr", vim.lsp.buf.rename, desc = "Rename", has = "rename" },
  { "<leader>cA", code_action("source"), desc = "Source Action", has = "codeAction" },
  { "<leader>co", code_action("source.organizeImports"), desc = "Organize Imports", has = "codeAction" },
  { "]]", function() Snacks.words.jump(vim.v.count1) end, has = "documentHighlight", desc = "Next Reference" },
  { "[[", function() Snacks.words.jump(-vim.v.count1) end, has = "documentHighlight", desc = "Prev Reference" },
  { "<a-n>", function() Snacks.words.jump(vim.v.count1, true) end, has = "documentHighlight", desc = "Next Reference" },
  { "<a-p>", function() Snacks.words.jump(-vim.v.count1, true) end, has = "documentHighlight", desc = "Prev Reference" },
  { "<leader>ss", function() Snacks.picker.lsp_symbols({ filter = { default = Util.kind_filter } }) end, desc = "LSP Symbols", has = "documentSymbol" },
  { "<leader>sS", function() Snacks.picker.lsp_workspace_symbols({ filter = { default = Util.kind_filter } }) end, desc = "LSP Workspace Symbols", has = "workspace/symbol" },
  { "gai", function() Snacks.picker.lsp_incoming_calls() end, desc = "C[a]lls Incoming", has = "callHierarchy/incomingCalls" },
  { "gao", function() Snacks.picker.lsp_outgoing_calls() end, desc = "C[a]lls Outgoing", has = "callHierarchy/outgoingCalls" },
}

---@param client vim.lsp.Client
---@param buf integer
local function set_keys(client, buf)
  for _, k in ipairs(keys) do
    local methods = type(k.has) == "string" and { k.has } or k.has or {}
    local ok = #methods == 0
    for _, m in ipairs(methods) do
      m = m:find("/") and m or ("textDocument/" .. m)
      ok = ok or client:supports_method(m, buf)
    end
    if ok then
      vim.keymap.set(k.mode or "n", k[1], k[2], { buffer = buf, desc = k.desc, nowait = k.nowait, silent = true })
    end
  end
end

return {
  {
    "nvim-lspconfig",
    on_require = "lspconfig",
    -- Runs for every `lsp = {...}` spec when its filetype triggers.
    lsp = function(plugin)
      vim.lsp.config(plugin.name, plugin.lsp or {})
      vim.lsp.enable(plugin.name)
    end,
    before = function()
      vim.diagnostic.config({
        underline = true,
        update_in_insert = false,
        virtual_text = { spacing = 4, source = "if_many", prefix = "●" },
        severity_sort = true,
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = icons.Error,
            [vim.diagnostic.severity.WARN] = icons.Warn,
            [vim.diagnostic.severity.HINT] = icons.Hint,
            [vim.diagnostic.severity.INFO] = icons.Info,
          },
        },
      })

      vim.lsp.config("*", {
        capabilities = vim.tbl_deep_extend("force", require("blink.cmp").get_lsp_capabilities(), {
          workspace = { fileOperations = { didRename = true, willRename = true } },
        }),
      })

      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("lazyvim_lsp", { clear = true }),
        callback = function(ev)
          local client = vim.lsp.get_client_by_id(ev.data.client_id)
          if not client then
            return
          end
          set_keys(client, ev.buf)
          -- inlay hints (LazyVim: opts.inlay_hints.enabled = true)
          if
            client:supports_method("textDocument/inlayHint", ev.buf)
            and vim.bo[ev.buf].buftype == ""
            and not vim.tbl_contains({ "vue" }, vim.bo[ev.buf].filetype)
          then
            vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
          end
        end,
      })
    end,
  },
}
