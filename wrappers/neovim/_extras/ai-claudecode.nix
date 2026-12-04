# LazyVim extra: ai.claudecode — see lua/plugins/extras/ai/claudecode.lua
# The `claude` CLI is expected on PATH already (not provided here).
{ pkgs, ... }:
{
  config.specs.ai-claudecode = {
    lazy = true;
    data = with pkgs.vimPlugins; [ claudecode-nvim ];
  };
}
