# LazyVim extra: editor.inc-rename — see lua/plugins/extras/editor/inc-rename.lua
{ pkgs, ... }:
{
  config.specs.editor-inc-rename = {
    lazy = true;
    data = with pkgs.vimPlugins; [ inc-rename-nvim ];
  };
}
