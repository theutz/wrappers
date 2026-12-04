# LazyVim extra: util.octo — see lua/plugins/extras/util/octo.lua
{ pkgs, ... }:
{
  config.specs.util-octo = {
    lazy = true;
    data = with pkgs.vimPlugins; [ octo-nvim ];
    # also used by util-gh (gh.nvim)
    runtimePkgs = with pkgs; [ gh ];
  };
}
