{
  flake.wrappers.ghostty = { wlib, ... }: {
    imports = [ wlib.wrapperModules.ghostty ];
    settings = {
      command = "zsh -c 'exec nu'";
      shell-integration = "nushell";
      theme = "dark:Rose Pine,light:Rose Pine Dawn";
      font-family = map (x: "${x} Nerd Font Propo") [
        "BlexMono"
      ];
      font-size = "16";
      adjust-cell-height = "20%";
      background-opacity = 0.95;
      background-blur = true;
      quit-after-last-window-closed = true;
      quit-after-last-window-closed-delay = "5s";
      keybind = [
        "global:option+period=toggle_quick_terminal"
      ];
      macos-option-as-alt = "left";
      confirm-close-surface = false;
    };
  };
}
