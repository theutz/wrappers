# LazyVim extra: dap.nlua — see lua/plugins/extras/dap/nlua.lua
{ pkgs, ... }:
{
  config.specs.dap-nlua = {
    lazy = true;
    data = with pkgs.vimPlugins; [ one-small-step-for-vimkind ];
  };
}
