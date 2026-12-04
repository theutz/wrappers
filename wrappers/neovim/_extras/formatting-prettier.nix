# LazyVim extra: formatting.prettier — see lua/plugins/extras/formatting/prettier.lua
{ pkgs, ... }:
{
  config.specs.formatting-prettier = {
    lazy = true;
    data = null;
    runtimePkgs = with pkgs; [ prettier ];
  };
}
