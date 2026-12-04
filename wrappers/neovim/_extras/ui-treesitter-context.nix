# LazyVim extra: ui.treesitter-context — see lua/plugins/extras/ui/treesitter-context.lua
{ pkgs, ... }:
{
  config.specs.ui-treesitter-context = {
    lazy = true;
    data = with pkgs.vimPlugins; [ nvim-treesitter-context ];
  };
}
