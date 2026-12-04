# LazyVim extra: dap.core — see lua/plugins/extras/dap/core.lua
{ pkgs, ... }:
{
  config.specs.dap-core = {
    lazy = true;
    data = with pkgs.vimPlugins; [
      nvim-dap
      nvim-dap-ui
      nvim-dap-virtual-text
      nvim-nio
    ];
  };
}
