# LazyVim extra: lang.sql — see lua/plugins/lang/sql.lua
{ pkgs, ... }:
{
  config.specs.lang-sql = {
    lazy = true;
    data = with pkgs.vimPlugins; [
      vim-dadbod
      vim-dadbod-ui
      vim-dadbod-completion
    ];
    runtimePkgs = with pkgs; [ sqlfluff ];
  };
}
