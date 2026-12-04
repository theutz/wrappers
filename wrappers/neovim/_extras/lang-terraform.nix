# LazyVim extra: lang.terraform — see lua/plugins/lang/terraform.lua
# terraform and packer are BSL (unfree): OpenTofu does fmt/validate, hclfmt formats HCL.
{ pkgs, ... }:
{
  config.specs.lang-terraform = {
    lazy = true;
    data = null;
    runtimePkgs = with pkgs; [
      terraform-ls # terraform-ls
      tflint
      opentofu # tofu
      hclfmt
    ];
  };
}
