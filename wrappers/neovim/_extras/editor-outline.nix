# LazyVim extra: editor.outline — see lua/plugins/extras/editor/outline.lua
{ pkgs, ... }:
{
  config.specs.editor-outline = {
    lazy = true;
    data = with pkgs.vimPlugins; [ outline-nvim ];
  };
}
