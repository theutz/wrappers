-- Port of LazyVim's lua/lazyvim/plugins/coding.lua + the default blink.cmp extra.
local Util = require("util")

return {
  {
    "mini.pairs",
    event = Util.VeryLazy,
    after = function()
      require("util.mini").pairs({
        modes = { insert = true, command = true, terminal = false },
        -- skip autopair when next character is one of these
        skip_next = [=[[%w%%%'%[%"%.%`%$]]=],
        -- skip autopair when the cursor is inside these treesitter nodes
        skip_ts = { "string" },
        -- skip autopair when next character is closing pair
        -- and there are more closing pairs than opening pairs
        skip_unbalanced = true,
        -- better deal with markdown code blocks
        markdown = true,
      })
    end,
  },

  {
    "ts-comments.nvim",
    event = Util.VeryLazy,
    after = function()
      require("ts-comments").setup({
        lang = { typst = { "// %s", "/* %s */" } }, -- from LazyVim's lang.typst
      })
    end,
  },

  {
    "mini.ai",
    event = Util.VeryLazy,
    after = function()
      local ai = require("mini.ai")
      local opts = {
        n_lines = 500,
        custom_textobjects = {
          o = ai.gen_spec.treesitter({ -- code block
            a = { "@block.outer", "@conditional.outer", "@loop.outer" },
            i = { "@block.inner", "@conditional.inner", "@loop.inner" },
          }),
          f = ai.gen_spec.treesitter({ a = "@function.outer", i = "@function.inner" }), -- function
          c = ai.gen_spec.treesitter({ a = "@class.outer", i = "@class.inner" }), -- class
          t = { "<([%p%w]-)%f[^<%w][^<>]->.-</%1>", "^<.->().*()</[^/]->$" }, -- tags
          d = { "%f[%d]%d+" }, -- digits
          e = { -- Word with case
            { "%u[%l%d]+%f[^%l%d]", "%f[%S][%l%d]+%f[^%l%d]", "%f[%P][%l%d]+%f[^%l%d]", "^[%l%d]+%f[^%l%d]" },
            "^().*()$",
          },
          g = require("util.mini").ai_buffer, -- buffer
          u = ai.gen_spec.function_call(), -- u for "Usage"
          U = ai.gen_spec.function_call({ name_pattern = "[%w_]" }), -- without dot in function name
        },
      }
      ai.setup(opts)
      vim.schedule(function()
        if package.loaded["which-key"] then
          require("util.mini").ai_whichkey(opts)
        end
      end)
    end,
  },

  {
    "friendly-snippets",
    dep_of = "blink.cmp",
  },
  {
    "blink.cmp",
    event = { "InsertEnter", "CmdlineEnter" },
    on_require = "blink",
    after = function()
      require("blink.cmp").setup({
        snippets = { preset = "default" },
        appearance = {
          use_nvim_cmp_as_default = false,
          nerd_font_variant = "mono",
          kind_icons = Util.icons.kinds,
        },
        completion = {
          accept = { auto_brackets = { enabled = true } },
          menu = { draw = { treesitter = { "lsp" } } },
          documentation = { auto_show = true, auto_show_delay_ms = 200 },
          ghost_text = { enabled = vim.g.ai_cmp },
        },
        -- extras add sources via Util.registry.blink
        sources = {
          default = Util.registry.blink.default,
          per_filetype = Util.registry.blink.per_filetype,
          providers = Util.registry.blink.providers,
        },
        cmdline = {
          enabled = true,
          keymap = {
            preset = "cmdline",
            ["<Right>"] = false,
            ["<Left>"] = false,
          },
          completion = {
            list = { selection = { preselect = false } },
            menu = {
              auto_show = function()
                return vim.fn.getcmdtype() == ":"
              end,
            },
            ghost_text = { enabled = true },
          },
        },
        keymap = {
          preset = "enter",
          ["<C-y>"] = { "select_and_accept" },
        },
      })
    end,
  },
}
