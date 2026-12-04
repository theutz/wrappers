# LazyVim extra: test.core — see lua/plugins/extras/test/core.lua
# (nvim-nio comes from dap-core; neotest also gets it on LUA_PATH as a lua dep)
{ pkgs, ... }:
{
  config.specs.test-core = {
    lazy = true;
    data = with pkgs.vimPlugins; [ neotest ];
  };
}
