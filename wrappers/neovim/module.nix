{
  flake.wrappers.neovim =
    {
      config,
      wlib,
      lib,
      pkgs,
      options,
      ...
    }:
    {
      imports = [
        wlib.wrapperModules.neovim
      ]
      # LazyVim extras: one fragment per extra (plugins + runtimePkgs as a
      # spec), paired with lua/plugins/{extras,lang}/*.lua. Remove a file, or
      # set `specs.<name>.enable = false`, to drop that extra.
      ++ lib.pipe (builtins.readDir ./_extras) [
        (lib.filterAttrs (n: t: t == "regular" && lib.hasSuffix ".nix" n))
        builtins.attrNames
        (map (n: ./_extras + "/${n}"))
      ];

      # Tell lua which top-level specs are enabled (used by the `for_cat` lze field).
      options.settings.cats = lib.mkOption {
        readOnly = true;
        type = lib.types.attrsOf lib.types.bool;
        default = builtins.mapAttrs (_: v: v.enable) config.specs;
      };

      config.settings.config_directory = ./.;
      config.settings.compile_generated_lua = false;

      # ── Plugin loader ────────────────────────────────────────────────
      config.specs.lze = with pkgs.vimPlugins; [
        lze
        lzextras
      ];

      # ── LazyVim core ─────────────────────────────────────────────────
      # Loaded on demand by lze (see lua/plugins/*.lua).
      config.specs.core = {
        lazy = true;
        data = with pkgs.vimPlugins; [
          # util
          snacks-nvim
          persistence-nvim
          plenary-nvim
          # ui
          bufferline-nvim
          lualine-nvim
          noice-nvim
          nui-nvim
          mini-icons
          # editor
          grug-far-nvim
          flash-nvim
          which-key-nvim
          gitsigns-nvim
          trouble-nvim
          todo-comments-nvim
          # coding
          mini-pairs
          mini-ai
          ts-comments-nvim
          blink-cmp
          friendly-snippets
          # lsp / formatting / linting
          nvim-lspconfig
          conform-nvim
          nvim-lint
        ];
        runtimePkgs = with pkgs; [
          git
          ripgrep
          fd
          lazygit
        ];
      };

      config.specs.colorscheme = {
        lazy = true;
        data = with pkgs.vimPlugins; [
          rose-pine
          tokyonight-nvim
          catppuccin-nvim
        ];
      };

      # Parsers come from nix; nvim-treesitter never downloads/compiles anything.
      # (the grammars themselves are collated into a start plugin by the wrapper)
      config.specs.treesitter = {
        lazy = true;
        data = with pkgs.vimPlugins; [
          nvim-treesitter.withAllGrammars
          nvim-treesitter-textobjects
          nvim-ts-autotag
        ];
        runtimePkgs = [ pkgs.tree-sitter ];
      };

      # ── Languages ────────────────────────────────────────────────────
      # Each language carries the LSPs/formatters/linters it needs. Disabling a
      # spec (`specs.<lang>.enable = false`) also drops its tools from PATH and
      # disables its lze specs (`for_cat`).
      config.specs.lua = {
        lazy = true;
        data = with pkgs.vimPlugins; [ lazydev-nvim ];
        runtimePkgs = with pkgs; [
          lua-language-server
          stylua
        ];
      };

      config.specs.nix = {
        data = null;
        runtimePkgs = with pkgs; [
          nil
          nixfmt
          statix
        ];
      };

      config.specs.sh = {
        data = null;
        runtimePkgs = with pkgs; [ shfmt ];
      };

      # ── Plumbing (from the nix-wrapper-modules neovim template) ──────
      # Adds a `runtimePkgs` field to every spec; collected onto PATH below,
      # only for enabled specs.
      config.specMods =
        { ... }:
        {
          options.runtimePkgs = options.runtimePkgs // {
            description = "Packages to put on PATH when this spec is enabled.";
          };
        };
      config.runtimePkgs = config.specCollect (acc: v: acc ++ (v.runtimePkgs or [ ])) [ ];
    };
}
