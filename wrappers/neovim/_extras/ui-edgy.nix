# LazyVim extra: ui.edgy — see lua/plugins/extras/ui/edgy.lua
{ pkgs, ... }:
{
  config.specs.ui-edgy = {
    lazy = true;
    data = with pkgs.vimPlugins; [ edgy-nvim ];
  };
}
