-- LazyVim extra: lang.tailwind — tailwindcss-language-server.
-- Nix side: _extras/lang-tailwind.nix

-- exclude a filetype from the default_config
local filetypes_exclude = { "markdown" }
-- add additional filetypes to the default_config
local filetypes_include = {}

return {
  {
    "tailwindcss",
    for_cat = "lang-tailwind",
    lsp = {
      -- LazyVim's `setup.tailwindcss`: lspconfig defaults - exclude + include
      filetypes = function(name)
        local fallback = nixInfo.lze.h.lsp.get_ft_fallback()
        local fts = vim.tbl_filter(function(ft)
          return not vim.tbl_contains(filetypes_exclude, ft)
        end, fallback and fallback(name) or {})
        return vim.list_extend(fts, filetypes_include)
      end,
      -- defaults for Phoenix projects
      settings = {
        tailwindCSS = {
          includeLanguages = {
            elixir = "html-eex",
            eelixir = "html-eex",
            heex = "html-eex",
          },
        },
      },
    },
  },
}
