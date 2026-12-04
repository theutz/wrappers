# LazyVim extra: lang.twig — see lua/plugins/lang/twig.lua
# twiggy-language-server, twigcs and twig-cs-fixer are not in nixpkgs;
# twig-language-server (the project twiggy was forked from) stands in for twiggy.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  config.specs.lang-twig = {
    lazy = true;
    data = null;
    runtimePkgs = with pkgs; [ twig-language-server ];
  };

  # The server loads `<initializationOptions.extensionPath>/out/tree-sitter-twig.wasm`
  # (normally the VS Code extension dir) and crashes without it. Recreate that
  # layout and hand the path to lua (lang/twig.lua) via nix-info.
  config.info.twig_extension_path = lib.mkIf config.specs.lang-twig.enable (
    pkgs.runCommand "twig-language-server-extension-path" { } ''
      mkdir -p $out/out
      ln -s ${pkgs.twig-language-server}/lib/node_modules/tree-sitter-twig/tree-sitter-twig.wasm $out/out/
    ''
  );
}
