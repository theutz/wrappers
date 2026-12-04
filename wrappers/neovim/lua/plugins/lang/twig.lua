-- LazyVim extra: lang.twig — twiggy_language_server. Nix side: _extras/lang-twig.nix
-- twiggy, twigcs and twig-cs-fixer are not in nixpkgs: the server runs kaermorchen's
-- twig-language-server (which twiggy forked), and there is no twig linter/formatter.
return {
  {
    "twiggy_language_server",
    for_cat = "lang-twig",
    lsp = {
      cmd = { "twig-language-server", "--stdio" },
      -- dir holding out/tree-sitter-twig.wasm (built in _extras/lang-twig.nix)
      init_options = { extensionPath = nixInfo(nil, "info", "twig_extension_path") },
    },
  },
}
