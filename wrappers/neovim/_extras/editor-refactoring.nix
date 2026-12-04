# LazyVim extra: editor.refactoring — see lua/plugins/extras/editor/refactoring.lua
{ pkgs, ... }:
{
  config.specs.editor-refactoring = {
    lazy = true;
    data = with pkgs.vimPlugins; [
      refactoring-nvim
      async-nvim
    ];
  };
}
