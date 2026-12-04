# LazyVim extra: editor.navic — see lua/plugins/extras/editor/navic.lua
{ pkgs, ... }:
{
  config.specs.editor-navic = {
    lazy = true;
    data = with pkgs.vimPlugins; [ nvim-navic ];
  };
}
