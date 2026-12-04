-- Lua: lua_ls + lazydev (LazyVim core), stylua via conform.
-- Tools come from `specs.lua.runtimePkgs` in module.nix.
local function lib(name, words)
  local path = nixInfo.plugin_path(name)
  return path and { path = path .. "/lua", words = words } or nil
end

return {
  {
    "lazydev.nvim",
    for_cat = "lua",
    ft = "lua",
    cmd = "LazyDev",
    after = function()
      require("lazydev").setup({
        library = vim.tbl_filter(function(v)
          return v ~= nil
        end, {
          { path = "${3rd}/luv/library", words = { "vim%.uv" } },
          lib("snacks.nvim", { "Snacks" }),
          lib("lze", { "nixInfo%.lze" }),
          lib("lzextras", { "nixInfo%.lze" }),
        }),
      })
    end,
  },
  {
    "lua_ls",
    for_cat = "lua",
    lsp = {
      filetypes = { "lua" },
      settings = {
        Lua = {
          workspace = { checkThirdParty = false },
          codeLens = { enable = true },
          completion = { callSnippet = "Replace" },
          doc = { privateName = { "^_" } },
          hint = {
            enable = true,
            setType = false,
            paramType = true,
            paramName = "Disable",
            semicolon = "Disable",
            arrayIndex = "Disable",
          },
          diagnostics = { globals = { "nixInfo" } },
        },
      },
    },
  },
}
