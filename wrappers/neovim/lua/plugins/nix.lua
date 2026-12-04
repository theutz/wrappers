-- Adjustments so LazyVim works with nix-provided plugins, parsers and tools.
return {
  -- LSP servers / formatters come from PATH (module.nix runtimePkgs), not Mason.
  { "mason-org/mason.nvim", enabled = false },
  { "mason-org/mason-lspconfig.nvim", enabled = false },

  -- Parsers are installed by nix; never try to download/compile them.
  {
    "nvim-treesitter/nvim-treesitter",
    build = false,
    opts = function(_, opts)
      opts.ensure_installed = {}
    end,
  },
}
