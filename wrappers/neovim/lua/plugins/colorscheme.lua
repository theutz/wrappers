-- Loaded by lze's colorscheme handler on `:colorscheme <name>`.
-- The default is set by `vim.g.colorscheme` in lua/config/options.lua.
return {
  {
    "rose-pine",
    colorscheme = { "rose-pine", "rose-pine-main", "rose-pine-moon", "rose-pine-dawn" },
    after = function()
      require("rose-pine").setup({
        styles = {
          transparency = true,
        },
      })
    end,
  },
  {
    "tokyonight.nvim",
    colorscheme = { "tokyonight", "tokyonight-moon", "tokyonight-night", "tokyonight-storm", "tokyonight-day" },
    after = function()
      require("tokyonight").setup({ style = "moon" })
    end,
  },
  {
    "catppuccin-nvim",
    colorscheme = { "catppuccin", "catppuccin-latte", "catppuccin-frappe", "catppuccin-macchiato", "catppuccin-mocha" },
    after = function()
      require("catppuccin").setup({
        lsp_styles = {
          underlines = {
            errors = { "undercurl" },
            hints = { "undercurl" },
            warnings = { "undercurl" },
            information = { "undercurl" },
          },
        },
        integrations = {
          blink_cmp = true,
          flash = true,
          grug_far = true,
          gitsigns = true,
          lsp_trouble = true,
          mini = true,
          noice = true,
          snacks = true,
          treesitter = true,
          which_key = true,
        },
      })
    end,
  },
}
