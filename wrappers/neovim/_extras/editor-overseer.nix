# LazyVim extra: editor.overseer — see lua/plugins/extras/editor/overseer.lua
{ pkgs, ... }:
{
  config.specs.editor-overseer = {
    lazy = true;
    data = with pkgs.vimPlugins; [ overseer-nvim ];
  };
}
