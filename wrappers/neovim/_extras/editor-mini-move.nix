# LazyVim extra: editor.mini-move — see lua/plugins/extras/editor/mini-move.lua
{ pkgs, ... }:
{
  config.specs.editor-mini-move = {
    lazy = true;
    data = with pkgs.vimPlugins; [ mini-move ];
  };
}
