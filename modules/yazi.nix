{ inputs, lib, ... }:
{
  flake.wrappers.yazi = { wlib, ... }: {
    imports = [ wlib.wrapperModules.yazi ];

    flavors = lib.genAttrs' [ "rose-pine" "rose-pine-dawn" "rose-pine-moon" ] (name: {
      inherit name;
      value = inputs.rose-pine-yazi.outPath + "/flavors/${name}.yazi";
    });

    settings = {
      theme = {
        flavor = {
          dark = "rose-pine";
          light = "rose-pine-dawn";
        };
      };
    };
  };
}
