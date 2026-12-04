-- LazyVim extra: lang.elixir — elixirls (+ pipe keys), credo via nvim-lint,
-- neotest-elixir. Nix side: _extras/lang-elixir.nix
local Util = require("util")

if Util.cat("lang-elixir") then
  vim.treesitter.language.register("markdown", "livebook")
  Util.linters_by_ft.elixir = { "credo" }
  Util.linters.credo = {
    condition = function(ctx)
      return vim.fs.find({ ".credo.exs" }, { path = ctx.filename, upward = true })[1]
    end,
  }
  Util.registry.neotest_adapters["neotest-elixir"] = function()
    return require("neotest-elixir")
  end
end

-- LazyVim.lsp.execute stand-in: run a pipe command on the elixirls client
local function pipe(direction)
  return function()
    local client = vim.lsp.get_clients({ name = "elixirls", bufnr = 0 })[1]
    if not client then
      return
    end
    local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
    client:exec_cmd({
      title = direction,
      command = "manipulatePipes:serverid",
      arguments = { direction, params.textDocument.uri, params.position.line, params.position.character },
    }, { bufnr = 0 })
  end
end

return {
  {
    "elixirls",
    for_cat = "lang-elixir",
    lsp = {},
    before = function()
      Util.on_attach(function(_, buf)
        vim.keymap.set("n", "<leader>cp", pipe("toPipe"), { buffer = buf, desc = "To Pipe" })
        vim.keymap.set("n", "<leader>cP", pipe("fromPipe"), { buffer = buf, desc = "From Pipe" })
      end, "elixirls")
    end,
  },
  { "neotest-elixir", for_cat = "lang-elixir", enabled = Util.cat("test-core"), dep_of = "neotest" },
}
