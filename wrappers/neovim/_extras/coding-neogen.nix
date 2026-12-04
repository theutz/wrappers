# LazyVim extra: coding.neogen — see lua/plugins/extras/coding/neogen.lua
{ pkgs, ... }:
{
  config.specs.coding-neogen = {
    lazy = true;
    data = with pkgs.vimPlugins; [ neogen ];
  };
}
