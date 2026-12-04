# LazyVim extra: lang.dotnet — see lua/plugins/lang/dotnet.lua
{ pkgs, ... }:
{
  config.specs.lang-dotnet = {
    lazy = true;
    data = with pkgs.vimPlugins; [
      omnisharp-extended-lsp-nvim
      # LazyVim uses neotest-vstest, which is not in nixpkgs
      neotest-dotnet
    ];
    runtimePkgs = with pkgs; [
      omnisharp-roslyn # OmniSharp
      fsautocomplete
      csharpier
      fantomas
      netcoredbg
    ];
  };
}
