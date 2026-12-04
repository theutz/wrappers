{
  flake.wrappers.neovim =
    { wlib, pkgs, ... }:
    {
      imports = [ wlib.wrapperModules.neovim ];

      settings.config_directory = ./.;
      settings.compile_generated_lua = false;

      # Every plugin is installed into the `opt` pack dir. Nothing is loaded by
      # neovim itself: lazy.nvim (driven by LazyVim) loads them, resolving each
      # plugin name to its nix store path via the nix-info plugin (see init.lua).
      specs.lazyvim = {
        lazy = true;
        data = with pkgs.vimPlugins; [
          lazy-nvim
          LazyVim

          # lazyvim.plugins (core)
          snacks-nvim
          bufferline-nvim
          lualine-nvim
          noice-nvim
          nui-nvim
          mini-icons
          mini-ai
          mini-pairs
          ts-comments-nvim
          lazydev-nvim
          tokyonight-nvim
          catppuccin-nvim
          grug-far-nvim
          flash-nvim
          which-key-nvim
          gitsigns-nvim
          trouble-nvim
          todo-comments-nvim
          conform-nvim
          nvim-lint
          nvim-lspconfig
          nvim-treesitter
          nvim-treesitter-textobjects
          nvim-ts-autotag
          persistence-nvim
          plenary-nvim

          # default extras (blink.cmp completion)
          blink-cmp
          friendly-snippets
        ];
      };

      # Treesitter parsers, provided by nix instead of :TSInstall.
      specs.treesitter-grammars = {
        data = pkgs.vimPlugins.nvim-treesitter.withAllGrammars.dependencies;
      };

      # LSPs / formatters / tools LazyVim expects on PATH (Mason is disabled).
      runtimePkgs = with pkgs; [
        ripgrep
        fd
        lazygit
        tree-sitter
        lua-language-server
        stylua
        # extras.lang.nix
        nil
        nixfmt
        statix
      ];
    };
}
