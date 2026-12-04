-- LazyVim extra: lang.ruby — ruby_lsp (or solargraph), rubocop (or standardrb),
-- erb-format, nvim-dap-ruby, neotest-rspec. Nix side: _extras/lang-ruby.nix
-- Set vim.g.lazyvim_ruby_lsp / vim.g.lazyvim_ruby_formatter in config/options.lua
-- (non-default choices also need their package added in lang-ruby.nix).
local Util = require("util")

local lsp = vim.g.lazyvim_ruby_lsp or "ruby_lsp"
local formatter = vim.g.lazyvim_ruby_formatter or "rubocop"

if Util.cat("lang-ruby") then
  Util.formatters_by_ft.ruby = { formatter }
  Util.formatters_by_ft.eruby = { "erb_format" }
  Util.registry.neotest_adapters["neotest-rspec"] = function()
    -- NOTE: neotest-rspec uses the system-wide rspec gem instead of the one through bundler;
    -- pass { rspec_cmd = function() return { "bundle", "exec", "rspec" } end } to change that.
    return require("neotest-rspec")
  end
end

-- `for_cat` overrides `enabled`, so the server choice decides which specs exist.
local specs = {
  { lsp, for_cat = "lang-ruby", lsp = {} }, -- ruby_lsp or solargraph
  {
    "nvim-dap-ruby",
    for_cat = "lang-ruby",
    enabled = Util.cat("dap-core"),
    on_plugin = "nvim-dap",
    after = function()
      require("dap-ruby").setup()
    end,
  },
  { "neotest-rspec", for_cat = "lang-ruby", enabled = Util.cat("test-core"), dep_of = "neotest" },
}

-- If Solargraph and Rubocop are both enabled as an LSP, diagnostics will be
-- duplicated because Solargraph already calls Rubocop if it is installed
if formatter == "rubocop" and lsp ~= "solargraph" then
  table.insert(specs, { "rubocop", for_cat = "lang-ruby", lsp = {} })
elseif formatter == "standardrb" then
  table.insert(specs, { "standardrb", for_cat = "lang-ruby", lsp = {} })
end

return specs
