{
  flake.wrappers.nushell = { wlib, ... }: {
    imports = [ wlib.wrapperModules.nushell ];

    "env.nu".content = ''
      # XDG Config
      $env.XDG_CONFIG_HOME = $env.XDG_CONFIG_HOME? | default ($env.HOME | path join .config)
      $env.XDG_DATA_HOME = $env.XDG_DATA_HOME? | default ($env.HOME | path join .local share)
      $env.XDG_STATE_HOME = $env.XDG_STATE_HOME? | default ($env.HOME | path join .local state)
      $env.XDG_CACHE_HOME = $env.XDG_CACHE_HOME? | default ($env.HOME | path join .cache)

      # PATH Configuration
      # Local bin files first; Homebrew last so Nix-provided tools win.
      $env.PATH = $env.PATH | prepend ($env.HOME | path join .local bin)
      if ('/opt/homebrew/bin' | path exists) {
        $env.PATH = $env.PATH | append ['/opt/homebrew/bin' '/opt/homebrew/sbin']
      }
      $env.PATH = $env.PATH | uniq

      # Setup mise
      ^mise activate nu | save -f ($nu.default-config-dir | path join mise.nu)
    '';

    "config.nu".content = ''
      # Setup mise
      use ($nu.default-config-dir | path join mise.nu)

      # NuShell Config
      $env.config = {
        edit_mode: "vi"
        show_banner: false
        max_last_result_size: 1MB
        history: {
          path: ($nu.data-dir | path join history.txt)
        }
      }

      # Import modules
      use std/clip

      # Setup Starship
      starship init nu | save -f ($nu.vendor-autoload-dirs | last | path join starship.nu)

      # Setup Zoxide
      zoxide init nushell | save -f ($nu.vendor-autoload-dirs | last | path join zoxide.nu)

      # Setup yazi's auto cd
      def --env y [...args] {
        mktemp -t "yazi-cwd.XXXXXX" | let tmp
        ^yazi ...$args --cwd-file $tmp
        open $tmp | let cwd | if ($cwd != $env.PWD and ($cwd | path exists)) {
          cd $cwd
        }
        rm -fp $tmp
      }

      # Setup Aliases
      alias zj = zellij
      alias za = zellij action

      alias t = tuxedo
      alias j = jjui
    '';
  };
}
