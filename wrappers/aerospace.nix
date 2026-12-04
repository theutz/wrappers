{ lib, ... }:
let
  hyper = key: "ctrl-alt-cmd-shift-${key}";

  workspaces =
    map toString (lib.range 1 9)
    ++ lib.stringToCharacters "ABCDEFGIMNOPQRSTUVWXYZ";

  secondaryWorkspaces = [ "6" "7" "8" "9" "M" "S" "O" ];

  appWorkspaces = {
    "com.apple.MobileSMS" = "C";
    "com.fastmail.mac.Fastmail" = "E";
    "com.google.Chrome" = "W";
    "com.google.Chrome.app.fmgjjmmmlfnkbppncabfkddbjimcfncm" = "E";
    "com.google.Chrome.app.kjgfgldnnfoeklkmfkjfagphfepbbdan" = "O";
    "com.spotify.client" = "M";
    "com.tinyspeck.slackmacgap" = "S";
    "com.vivaldi.Vivaldi" = "P";
    "net.whatsapp.WhatsApp" = "C";
    "org.whispersystems.signal-desktop" = "C";
    "se.johnste.finicky" = "F";
  };

  ifApp = id: "test %{app-bundle-id} = ${id}";

  bounded = "--boundaries all-monitors-outer-frame";
  focusLeft = "focus left ${bounded} --boundaries-action stop";
  focusRight = "focus right ${bounded} --boundaries-action stop";
  focusDown = "focus down ${bounded} --boundaries-action fail || workspace next";
  focusUp = "focus up ${bounded} --boundaries-action fail || workspace prev";
  moveLeft = [ "move left ${bounded} --boundaries-action create-implicit-container" ];
  moveRight = [ "move right ${bounded} --boundaries-action create-implicit-container" ];
  moveDown = [ "move down ${bounded} --boundaries-action fail || move-node-to-workspace --focus-follows-window next" ];
  moveUp = [ "move up ${bounded} --boundaries-action fail || move-node-to-workspace --focus-follows-window prev" ];
  prevWorkspace = "list-workspaces --monitor all | workspace --wrap-around --stdin prev";
  nextWorkspace = "list-workspaces --monitor all | workspace --wrap-around --stdin next";

  modeSwitches = {
    ${hyper "q"} = "mode workspace";
    ${hyper "g"} = "mode lock";
  };
in
{
  flake.wrappers.aerospace = { config, pkgs, wlib, ... }: {
    imports = [ wlib.modules.default ];

    options.settings = lib.mkOption {
      type = (pkgs.formats.toml { }).type;
      default = { };
      description = "AeroSpace config, rendered to TOML and passed via --config-path.";
    };

    config = {
      package = pkgs.aerospace;

      # bin/aerospace is the CLI client and takes no config; the server lives
      # inside the app bundle and accepts --config-path.
      wrapperVariants.AeroSpace = {
        mirror = false;
        package = pkgs.aerospace;
        wrapperImplementation = "binary";
        exePath = "Applications/AeroSpace.app/Contents/MacOS/AeroSpace";
        binDir = "Applications/AeroSpace.app/Contents/MacOS";
        addFlag = [
          "--config-path"
          "${(pkgs.formats.toml { }).generate "aerospace.toml" config.settings}"
        ];
      };

      settings = {
        config-version = 2;
        after-startup-command = [
          "exec-and-forget borders active_color=0xfff6c177 inactive_color=0x8831748f width=8.0"
        ] ++ map (ws: "move-workspace-to-monitor --workspace ${ws} secondary") secondaryWorkspaces;
        start-at-login = true;
        auto-reload-config = true;
        enable-normalization-flatten-containers = true;
        enable-normalization-opposite-orientation-for-nested-containers = true;
        accordion-padding = 32;
        default-root-container-layout = "tiles";
        default-root-container-orientation = "auto";
        on-focused-monitor-changed = [ "move-mouse monitor-lazy-center" ];
        automatically-unhide-macos-hidden-apps = false;
        persistent-workspaces = workspaces;
        on-mode-changed = [ ];
        on-window-detected =
          lib.mapAttrsToList (id: ws: {
            "if" = ifApp id;
            run = [ "move-node-to-workspace ${ws}" ];
          }) appWorkspaces
          ++ [
            {
              "if" = ifApp "com.xiaomi.mihome";
              run = [ "layout floating" ];
            }
          ];

        focus-follows-mouse.enabled = false;
        key-mapping.preset = "qwerty";

        gaps = {
          inner = { horizontal = 16; vertical = 16; };
          outer = { left = 16; bottom = 16; top = 16; right = 16; };
        };

        workspace-to-monitor-force-assignment = {
          "1" = "main";
          "9" = "secondary";
        };

        mode.main.binding = modeSwitches // {
          ${hyper "h"} = focusLeft;
          ${hyper "j"} = focusDown;
          ${hyper "k"} = focusUp;
          ${hyper "l"} = focusRight;
          ${hyper "a"} = moveLeft;
          ${hyper "d"} = moveRight;
          ${hyper "s"} = moveDown;
          ${hyper "w"} = moveUp;
          ${hyper "n"} = "list-workspaces --monitor all --empty no | workspace --wrap-around --stdin next";
          ${hyper "p"} = "list-workspaces --monitor all --empty no | workspace --wrap-around --stdin prev";
          ${hyper "leftSquareBracket"} = "focus-monitor --wrap-around prev";
          ${hyper "rightSquareBracket"} = "focus-monitor --wrap-around next";
          ${hyper "equal"} = "resize smart +50";
          ${hyper "minus"} = "resize smart -50";
          ${hyper "b"} = prevWorkspace;
          ${hyper "f"} = nextWorkspace;
          ${hyper "0"} = "balance-sizes";
          ${hyper "o"} = "focus-back-and-forth || workspace-back-and-forth";
          ${hyper "z"} = "workspace-back-and-forth";
          ${hyper "m"} = "move-node-to-monitor --wrap-around --focus-follows-window next";
          ${hyper "space"} = "fullscreen";
          ${hyper "r"} = "layout tiles horizontal vertical";
          ${hyper "e"} = "layout accordion horizontal vertical";
          ${hyper "u"} = "layout floating tiling";
          ${hyper "backslash"} = "move-workspace-to-monitor --wrap-around next";
          ${hyper "semicolon"} = "exec-and-forget ghostty";
          # Tuxedo in its own Ghostty window, tiled like any other.
          # exec-and-forget runs through bash, so $HOME expands: tuxedo reads ~/todo/todo.txt.
          ${hyper "t"} = "exec-and-forget ghostty --title=tuxedo --env=TODO_DIR=$HOME/todo -e tuxedo";
        };

        mode.lock.binding = modeSwitches // {
          esc = "mode main";
          semicolon = "exec-and-forget ghostty";
          h = focusLeft;
          cmd-h = "swap left";
          shift-h = [ "join-with left" ];
          j = focusDown;
          cmd-j = "swap down";
          shift-j = [ "join-with down" ];
          k = focusUp;
          cmd-k = "swap up";
          shift-k = [ "join-with up" ];
          l = focusRight;
          cmd-l = "swap right";
          shift-l = [ "join-with right" ];
          b = prevWorkspace;
          f = nextWorkspace;
          a = moveLeft;
          ${hyper "a"} = [ "join-with left || move left" "mode main" ];
          d = moveRight;
          ${hyper "d"} = [ "join-with right || move right" "mode main" ];
          s = moveDown;
          ${hyper "s"} = [ "join-with down || move-node-to-workspace prev --focus-follows-window" "mode main" ];
          w = moveUp;
          ${hyper "w"} = [ "join-with up || move-node-to-workspace next --focus-follows-window" "mode main" ];
        };

        mode.workspace.binding =
          modeSwitches
          // { esc = "mode main"; }
          // lib.listToAttrs (
            lib.concatMap (ws:
              let key = lib.toLower ws; in [
                (lib.nameValuePair key [ "workspace ${ws}" ])
                (lib.nameValuePair "shift-${key}" [
                  "move-node-to-workspace --focus-follows-window ${ws}"
                  "mode main"
                ])
              ]) workspaces
          );

        # GUI apps get launchd's minimal PATH; prepend the Nix profiles so
        # exec-and-forget finds nix-installed tools by name.
        exec = {
          inherit-env-vars = true;
          env-vars.PATH = "/etc/profiles/per-user/\${USER}/bin:/run/current-system/sw/bin:/nix/var/nix/profiles/default/bin:\${PATH}";
        };
      };
    };
  };
}
