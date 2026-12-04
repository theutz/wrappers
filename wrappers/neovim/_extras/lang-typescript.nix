# LazyVim extras: lang.typescript + lang.typescript.tsc — see lua/plugins/lang/typescript.lua
# With the tsc extra enabled LazyVim uses the `tsc` LSP (TypeScript 7) instead of vtsls.
{ pkgs, ... }:
{
  config.specs.lang-typescript = {
    data = null;
    runtimePkgs = with pkgs; [
      typescript_7 # `tsc` (TypeScript 7 native compiler, has `--lsp`)
      vscode-js-debug # `js-debug` (dapDebugServer.js), i.e. js-debug-adapter
    ];
  };
}
