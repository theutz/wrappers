# LazyVim extra: lang.typst — see lua/plugins/lang/typst.lua
{ pkgs, ... }:
{
  config.specs.lang-typst = {
    lazy = true;
    data = with pkgs.vimPlugins; [ typst-preview-nvim ];
    runtimePkgs = with pkgs; [
      tinymist
      typstyle
    ];
  };
}
