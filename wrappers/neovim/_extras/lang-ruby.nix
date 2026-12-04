# LazyVim extra: lang.ruby — see lua/plugins/lang/ruby.lua
# LazyVim defaults: ruby_lsp + rubocop. For vim.g.lazyvim_ruby_lsp = "solargraph"
# add `solargraph`; for vim.g.lazyvim_ruby_formatter = "standardrb" add `rubyPackages.standard`.
{ pkgs, ... }:
{
  config.specs.lang-ruby = {
    lazy = true;
    data = with pkgs.vimPlugins; [
      nvim-dap-ruby
      neotest-rspec
    ];
    runtimePkgs = with pkgs; [
      ruby-lsp # ruby-lsp
      rubocop # rubocop
      rubyPackages.erb-formatter # erb-format
    ];
  };
}
