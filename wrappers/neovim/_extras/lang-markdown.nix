# LazyVim extra: lang.markdown — see lua/plugins/lang/markdown.lua
{ pkgs, ... }:
{
  config.specs.lang-markdown = {
    lazy = true;
    data = with pkgs.vimPlugins; [
      markdown-preview-nvim # nixpkgs bundles app/node_modules; nodejs comes via its runtimeDeps
      render-markdown-nvim
    ];
    runtimePkgs = with pkgs; [
      marksman
      markdownlint-cli2
      markdown-toc
    ];
  };
}
