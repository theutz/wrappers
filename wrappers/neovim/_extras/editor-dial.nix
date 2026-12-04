# LazyVim extra: editor.dial — see lua/plugins/extras/editor/dial.lua
{ pkgs, ... }:
{
  config.specs.editor-dial = {
    lazy = true;
    data = with pkgs.vimPlugins; [ dial-nvim ];
  };
}
