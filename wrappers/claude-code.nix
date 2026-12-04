{ inputs, ... }:
{
  flake.wrappers.claude-code = { wlib, pkgs, ... }: {
    imports = [ wlib.wrapperModules.claude-code ];
    # Track numtide/llm-agents.nix for the latest claude-code release
    # instead of waiting on nixpkgs.
    package = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-code;
  };
}
