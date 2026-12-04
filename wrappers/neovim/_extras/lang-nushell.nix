# LazyVim extra: lang.nushell — see lua/plugins/lang/nushell.lua
{ pkgs, ... }:
{
  config.specs.lang-nushell = {
    lazy = true;
    data = null;
    runtimePkgs = with pkgs; [ nushell ]; # nu --lsp
  };
}
