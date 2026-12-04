# LazyVim extra: lang.tailwind — see lua/plugins/lang/tailwind.lua
{ pkgs, ... }:
{
  config.specs.lang-tailwind = {
    lazy = true;
    data = null;
    runtimePkgs = with pkgs; [ tailwindcss-language-server ];
  };
}
