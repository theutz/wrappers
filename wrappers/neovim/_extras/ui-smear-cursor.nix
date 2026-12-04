# LazyVim extra: ui.smear-cursor — see lua/plugins/extras/ui/smear-cursor.lua
{ pkgs, ... }:
{
  config.specs.ui-smear-cursor = {
    lazy = true;
    data = with pkgs.vimPlugins; [ smear-cursor-nvim ];
  };
}
