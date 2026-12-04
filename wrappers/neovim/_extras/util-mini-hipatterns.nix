# LazyVim extra: util.mini-hipatterns — see lua/plugins/extras/util/mini-hipatterns.lua
{ pkgs, ... }:
{
  config.specs.util-mini-hipatterns = {
    lazy = true;
    data = with pkgs.vimPlugins; [ mini-hipatterns ];
  };
}
