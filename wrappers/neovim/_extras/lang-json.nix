# LazyVim extra: lang.json — see lua/plugins/lang/json.lua
{ pkgs, ... }:
{
  config.specs.lang-json = {
    lazy = true;
    data = with pkgs.vimPlugins; [ SchemaStore-nvim ];
    runtimePkgs = with pkgs; [ vscode-langservers-extracted ]; # vscode-json-language-server
  };
}
