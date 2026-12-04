# LazyVim extra: util.dot — see lua/plugins/extras/util/dot.lua
{ pkgs, ... }:
{
  config.specs.util-dot = {
    lazy = true;
    data = null;
    runtimePkgs = with pkgs; [
      bash-language-server # bashls
      shellcheck # run by bash-language-server for diagnostics
    ];
  };
}
