-- LazyVim extra: lang.terraform — terraformls, tflint; terraform/packer are unfree
-- (BSL), so OpenTofu's `tofu fmt`/`tofu validate` and hclfmt replace them.
-- Nix side: _extras/lang-terraform.nix
local Util = require("util")

if Util.cat("lang-terraform") then
  Util.linters_by_ft.terraform = { "tofu" }
  Util.linters_by_ft.tf = { "tofu" }
  Util.formatters_by_ft.hcl = { "hcl" }
  Util.formatters_by_ft.terraform = { "tofu_fmt" }
  Util.formatters_by_ft.tf = { "tofu_fmt" }
  Util.formatters_by_ft["terraform-vars"] = { "tofu_fmt" }
end

return {
  { "terraformls", for_cat = "lang-terraform", lsp = {} },
}
