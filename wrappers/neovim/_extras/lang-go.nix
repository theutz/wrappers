# LazyVim extra: lang.go — see lua/plugins/lang/go.lua
{ pkgs, ... }:
{
  config.specs.lang-go = {
    lazy = true;
    # neotest-golang's nixpkgs `.dependencies` (neotest, nvim-nio, nvim-dap-go,
    # nvim-treesitter, plenary) come from their own specs; don't add them at startup.
    pluginDeps = false;
    data = with pkgs.vimPlugins; [
      nvim-dap-go # used when dap-core is enabled
      neotest-golang # used when test-core is enabled
    ];
    runtimePkgs = with pkgs; [
      gopls
      gotools # goimports
      gofumpt
      golangci-lint
      delve # dlv, for nvim-dap-go
    ];
  };
}
