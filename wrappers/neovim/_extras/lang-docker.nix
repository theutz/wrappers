# LazyVim extra: lang.docker — see lua/plugins/lang/docker.lua
{ pkgs, ... }:
{
  config.specs.lang-docker = {
    data = null;
    runtimePkgs = with pkgs; [
      # hadolint: omitted — fails to build in this nixpkgs (Haskell `language-docker`
      # dependency); lang/docker.lua uses a hadolint from PATH if one exists.
      dockerfile-language-server # docker-langserver
      docker-compose-language-service # docker-compose-langserver
    ];
  };
}
