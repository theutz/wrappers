# LazyVim extra: lsp.neoconf — see lua/plugins/extras/lsp/neoconf.lua
{ pkgs, ... }:
{
  config.specs.lsp-neoconf = {
    lazy = true;
    data = with pkgs.vimPlugins; [ neoconf-nvim ];
  };
}
