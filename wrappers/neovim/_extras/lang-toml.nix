# LazyVim extra: lang.toml — see lua/plugins/lang/toml.lua
{ pkgs, ... }:
{
  config.specs.lang-toml = {
    data = null;
    runtimePkgs = with pkgs; [ taplo ];
  };
}
