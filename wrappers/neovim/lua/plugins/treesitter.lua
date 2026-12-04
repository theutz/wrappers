-- Port of LazyVim's lua/lazyvim/plugins/treesitter.lua.
-- Parsers are provided by nix (nvim-treesitter.withAllGrammars); nothing is
-- ever installed at runtime.
local Util = require("util")

---@param lang string
---@param query string
local function has_query(lang, query)
  local ok, q = pcall(vim.treesitter.query.get, lang, query)
  return ok and q ~= nil
end

return {
  {
    "nvim-treesitter",
    lazy = false,
    after = function()
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("lazyvim_treesitter", { clear = true }),
        callback = function(ev)
          local lang = vim.treesitter.language.get_lang(ev.match)
          if not (lang and vim.treesitter.language.add(lang)) then
            return
          end
          if has_query(lang, "highlights") then
            pcall(vim.treesitter.start, ev.buf, lang)
          end
          if has_query(lang, "indents") then
            vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
          if has_query(lang, "folds") then
            local win = vim.api.nvim_get_current_win()
            if vim.api.nvim_win_get_buf(win) == ev.buf then
              vim.wo[win][0].foldmethod = "expr"
              vim.wo[win][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
            end
          end
        end,
      })
    end,
  },

  {
    "nvim-treesitter-textobjects",
    event = Util.VeryLazy,
    on_require = "nvim-treesitter-textobjects",
    after = function()
      local opts = {
        move = {
          enable = true,
          set_jumps = true,
          keys = {
            goto_next_start = { ["]f"] = "@function.outer", ["]c"] = "@class.outer", ["]a"] = "@parameter.inner" },
            goto_next_end = { ["]F"] = "@function.outer", ["]C"] = "@class.outer", ["]A"] = "@parameter.inner" },
            goto_previous_start = { ["[f"] = "@function.outer", ["[c"] = "@class.outer", ["[a"] = "@parameter.inner" },
            goto_previous_end = { ["[F"] = "@function.outer", ["[C"] = "@class.outer", ["[A"] = "@parameter.inner" },
          },
        },
      }
      require("nvim-treesitter-textobjects").setup(opts)

      local function attach(buf)
        local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
        if not (lang and has_query(lang, "textobjects")) then
          return
        end
        for method, keymaps in pairs(opts.move.keys) do
          for key, query in pairs(keymaps) do
            local part = query:gsub("@", ""):gsub("%..*", "")
            part = part:sub(1, 1):upper() .. part:sub(2)
            local desc = (key:sub(1, 1) == "[" and "Prev " or "Next ")
              .. part
              .. (key:sub(2, 2) == key:sub(2, 2):upper() and " End" or " Start")
            if not (vim.wo.diff and key:find("[cC]")) then
              vim.keymap.set({ "n", "x", "o" }, key, function()
                require("nvim-treesitter-textobjects.move")[method](query, "textobjects")
              end, { buffer = buf, desc = desc, silent = true })
            end
          end
        end
      end

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("lazyvim_treesitter_textobjects", { clear = true }),
        callback = function(ev)
          attach(ev.buf)
        end,
      })
      vim.tbl_map(attach, vim.api.nvim_list_bufs())
    end,
  },

  {
    "nvim-ts-autotag",
    event = Util.LazyFile,
    after = function()
      require("nvim-ts-autotag").setup({})
    end,
  },
}
