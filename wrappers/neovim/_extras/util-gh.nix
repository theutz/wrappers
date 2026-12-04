# LazyVim extra: util.gh — see lua/plugins/extras/util/gh.lua
# The `gh` CLI it needs is provided by _extras/util-octo.nix.
{ pkgs, ... }:
{
  config.specs.util-gh = {
    lazy = true;
    data = with pkgs.vimPlugins; [
      gh-nvim
      litee-nvim
    ];
  };
}
