{ inputs, ... }:
{
  flake.wrappers.claude-code =
    {
      config,
      wlib,
      lib,
      pkgs,
      ...
    }:
    let
      # Only pass a flag when its option is actually set, so the wrapper is a
      # transparent drop-in for the plain `claude` binary (subcommands, daemon
      # respawns, --resume, etc. all see the same argv as an unwrapped claude).
      unlessEmpty = v: x: if v == { } || v == [ ] then null else x;
    in
    {
      imports = [ wlib.wrapperModules.claude-code ];

      # Track numtide/llm-agents.nix for the latest claude-code release
      # instead of waiting on nixpkgs.
      package = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-code;

      # The upstream module's defaults diverge from a stock install:
      # CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC / DISABLE_TELEMETRY turn off
      # feature-flag fetching, which hides gated features (background/remote
      # sessions, etc). The package's own launcher already sets
      # DISABLE_AUTOUPDATER and DISABLE_INSTALLATION_CHECKS like nixpkgs does.
      unsetVar = [ ];
      envDefault = { };

      flags = lib.mkForce {
        "--agents" = unlessEmpty config.agents (builtins.toJSON config.agents);
        "--mcp-config" = unlessEmpty config.mcpConfig config.constructFiles.generatedMcpConfig.path;
        "--plugin-dir" = config.pluginDirs;
        "--settings" = unlessEmpty config.settings config.constructFiles.generatedSettings.path;
        "--strict-mcp-config" = config.strictMcpConfig;
      };
    };
}
