{
  flake.wrappers.btop = { wlib, ... }: {
    imports = [ wlib.wrapperModules.btop ];
    settings = {
      color_theme = "TTY";
      vim_keys = true;
      theme_background = false;
    };
  };
}
