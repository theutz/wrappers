# LazyVim extra: lang.rust — see lua/plugins/lang/rust.lua
{ pkgs, ... }:
let
  # codelldb ships inside the VS Code extension; expose its adapter as `codelldb`
  # on PATH (rustaceanvim finds it there; lang/rust.lua derives liblldb from it).
  vscode-lldb = pkgs.vscode-extensions.vadimcn.vscode-lldb;
  codelldb = pkgs.runCommand "codelldb" { } ''
    mkdir -p $out/bin
    ln -s ${vscode-lldb}/share/vscode/extensions/vadimcn.vscode-lldb/adapter/codelldb $out/bin/codelldb
  '';
in
{
  config.specs.lang-rust = {
    lazy = true;
    # crates.nvim's `.dependencies` (plenary) comes from core.
    pluginDeps = false;
    data = with pkgs.vimPlugins; [
      rustaceanvim
      crates-nvim
    ];
    runtimePkgs = [
      # prefixed: a rustup `rust-analyzer` proxy elsewhere on PATH fails when the
      # toolchain lacks the component, and would otherwise shadow this one.
      {
        data = pkgs.rust-analyzer;
        prefix = true;
      }
      codelldb
    ];
  };
}
