# LazyVim extra: editor.mini-diff — see lua/plugins/extras/editor/mini-diff.lua
{ pkgs, ... }:
{
  config.specs.editor-mini-diff = {
    lazy = true;
    data = with pkgs.vimPlugins; [ mini-diff ];
  };
}
