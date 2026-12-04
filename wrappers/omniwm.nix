{ lib, ... }:
let
  # Latest stable OmniWM release. Upstream's flake only ships dev tooling (no
  # app package), and building from source needs a Swift 6.5 snapshot plus the
  # macOS 26 SDK, so we install the Developer ID–signed release artifact the
  # same way nixpkgs does, bumped to this version.
  version = "0.9.0";
  hash = "sha256-yASw8mAXBvRs58Ue3xcy1Kjh4R0INDnNnsOZqyqCkVc=";
in
{
  flake.wrappers.omniwm = { config, pkgs, wlib, ... }:
    let
      settingsFile = pkgs.writeText "settings.luau" ''
        --!strict
        local settings: OmniWMSettings = ${lib.generators.toLua { } config.settings}
        return settings
      '';

      initFile = pkgs.writeText "init.luau" config.initLua;

      # OmniWM has no --config flag; it reads $XDG_CONFIG_HOME/omniwm (falling
      # back to ~/.config/omniwm). Overriding XDG_CONFIG_HOME would leak into
      # every app OmniWM launches, so instead point the real config files at
      # the store before starting. Pre-existing hand-written files are moved
      # aside, never deleted.
      linkConfig = ''
        omniwm_cfg="''${XDG_CONFIG_HOME:-}"
        case "$omniwm_cfg" in /*) ;; *) omniwm_cfg="$HOME/.config" ;; esac
        omniwm_cfg="$omniwm_cfg/omniwm"
        mkdir -p "$omniwm_cfg"
        omniwm_link() {
          if [ -e "$omniwm_cfg/$2" ] && [ ! -L "$omniwm_cfg/$2" ]; then
            mv "$omniwm_cfg/$2" "$omniwm_cfg/$2.bak.$(date +%s)"
          fi
          ln -sfn "$1" "$omniwm_cfg/$2"
        }
        omniwm_unlink() {
          case "$(readlink "$omniwm_cfg/$1" 2>/dev/null)" in
            /nix/store/*) rm -f "$omniwm_cfg/$1" ;;
          esac
        }
        omniwm_link ${settingsFile} settings.luau
        ${
          if config.initLua == "" then
            "omniwm_unlink init.luau"
          else
            "omniwm_link ${initFile} init.luau"
        }
      '';
    in
    {
      imports = [ wlib.modules.default ];

      options = {
        settings = lib.mkOption {
          type = lib.types.attrsOf lib.types.anything;
          default = { };
          description = ''
            OmniWM settings, rendered to Luau as `settings.luau`. Omitted keys
            take OmniWM's built-in defaults. Use `lib.generators.mkLuaInline`
            for raw Luau expressions.
            See https://omniwm.app/config/settings-reference/
          '';
        };

        initLua = lib.mkOption {
          type = lib.types.lines;
          default = "";
          description = ''
            Contents of the optional `init.luau` (shortcuts, palette commands,
            events, timers, window rules). Left unmanaged when empty.
            See https://omniwm.app/config/init-luau/
          '';
        };
      };

      config = {
        package = pkgs.omniwm.overrideAttrs {
          inherit version;
          src = pkgs.fetchurl {
            url = "https://github.com/OmniNull/OmniWM/releases/download/v${version}/OmniWM-v${version}.zip";
            inherit hash;
          };
        };

        runShell = [ linkConfig ];

        # Empty = every setting at OmniWM's default.
        settings = { };
      };
    };
}
