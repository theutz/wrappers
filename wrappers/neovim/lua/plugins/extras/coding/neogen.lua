-- LazyVim extra: coding.neogen — generate annotations/docstrings.
-- Nix side: _extras/coding-neogen.nix. Snippet engine: native vim.snippet (what blink uses here).
return {
  {
    "neogen",
    for_cat = "coding-neogen",
    cmd = "Neogen",
    on_require = "neogen",
    keys = {
      {
        "<leader>cn",
        function()
          require("neogen").generate()
        end,
        desc = "Generate Annotations (Neogen)",
      },
    },
    after = function()
      require("neogen").setup({ snippet_engine = "nvim" })
    end,
  },
}
