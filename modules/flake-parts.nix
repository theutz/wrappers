{ lib, inputs, ... }:
{
  imports = [
    inputs.wrappers.flakeModules.wrappers
  ];

  systems = lib.platforms.all;
}
