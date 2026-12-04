# LazyVim extra: lang.yaml — see lua/plugins/lang/yaml.lua
# SchemaStore.nvim is shipped by lang-json (a plugin may live in only one
# fragment); lang/yaml.lua uses it when it is installed.
{ pkgs, ... }:
{
  config.specs.lang-yaml = {
    data = null;
    runtimePkgs = with pkgs; [ yaml-language-server ];
  };
}
