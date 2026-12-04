-- LazyVim extra: lang.php — phpactor (LazyVim's default; intelephense is unfree),
-- phpcs, php-cs-fixer, php-debug-adapter, neotest-pest/phpunit. Nix side: _extras/lang-php.nix
local Util = require("util")

if Util.cat("lang-php") then
  Util.linters_by_ft.php = { "phpcs" }
  Util.formatters_by_ft.php = { "php_cs_fixer" }
  Util.registry.neotest_adapters["neotest-pest"] = function()
    return require("neotest-pest")
  end
  Util.registry.neotest_adapters["neotest-phpunit"] = function()
    return require("neotest-phpunit")({ root_ignore_files = { "tests/Pest.php" } })
  end
end

return {
  { "phpactor", for_cat = "lang-php", lsp = {} },

  -- DAP: php-debug-adapter. No adapter plugin, so a virtual spec configures nvim-dap when it loads.
  {
    "dap-php",
    for_cat = "lang-php",
    enabled = Util.cat("dap-core"),
    on_plugin = "nvim-dap",
    load = function() end, -- nothing to packadd
    after = function()
      require("dap").adapters.php = {
        type = "executable",
        command = "php-debug-adapter",
        args = {},
      }
    end,
  },

  { "neotest-pest", for_cat = "lang-php", enabled = Util.cat("test-core"), dep_of = "neotest" },
  { "neotest-phpunit", for_cat = "lang-php", enabled = Util.cat("test-core"), dep_of = "neotest" },
}
