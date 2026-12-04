# LazyVim extra: lang.elixir — see lua/plugins/lang/elixir.lua
{ pkgs, ... }:
{
  config.specs.lang-elixir = {
    lazy = true;
    data = with pkgs.vimPlugins; [ neotest-elixir ];
    runtimePkgs = with pkgs; [
      elixir-ls # elixir-ls
      # credo runs as `mix credo` from the project, so it has no package here
    ];
  };
}
