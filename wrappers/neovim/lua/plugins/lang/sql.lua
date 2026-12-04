-- LazyVim extra: lang.sql — vim-dadbod (+ ui, + blink completion), sqlfluff.
-- Nix side: _extras/lang-sql.nix
-- Connections: set vim.g.dbs = { dev = "<url>", ... } (or a list of { name, url }).
local Util = require("util")

local sql_ft = { "sql", "mysql", "plsql" }

if Util.cat("lang-sql") then
  -- disable nvim default `sql_completion` plugin to be compatible with blink.cmp's omni
  -- while still showing some keywords from the syntax autocomplete sources
  vim.g.omni_sql_default_compl_type = "syntax"
  vim.g.loaded_sql_completion = true

  -- blink.cmp: dadbod source on SQL buffers only
  Util.registry.blink.providers.dadbod = { name = "Dadbod", module = "vim_dadbod_completion.blink" }
  for _, ft in ipairs(sql_ft) do
    Util.registry.blink.per_filetype[ft] = { inherit_defaults = true, "dadbod" }
  end

  Util.formatters.sqlfluff = { args = { "format", "--dialect=ansi", "-" } }
  for _, ft in ipairs(sql_ft) do
    Util.extend(Util.formatters_by_ft, ft, { "sqlfluff" })
    Util.extend(Util.linters_by_ft, ft, { "sqlfluff" })
  end
end

return {
  {
    "vim-dadbod",
    for_cat = "lang-sql",
    cmd = "DB",
    dep_of = { "vim-dadbod-ui", "vim-dadbod-completion" },
  },
  {
    "vim-dadbod-completion",
    for_cat = "lang-sql",
    ft = sql_ft,
    on_require = "vim_dadbod_completion",
  },
  {
    "vim-dadbod-ui",
    for_cat = "lang-sql",
    cmd = { "DBUI", "DBUIToggle", "DBUIAddConnection", "DBUIFindBuffer" },
    keys = {
      { "<leader>D", "<cmd>DBUIToggle<CR>", desc = "Toggle DBUI" },
    },
    beforeAll = function()
      local data_path = vim.fn.stdpath("data")

      vim.g.db_ui_auto_execute_table_helpers = 1
      vim.g.db_ui_save_location = data_path .. "/dadbod_ui"
      vim.g.db_ui_show_database_icon = true
      vim.g.db_ui_tmp_query_location = data_path .. "/dadbod_ui/tmp"
      vim.g.db_ui_use_nerd_fonts = true
      vim.g.db_ui_use_nvim_notify = true

      -- NOTE: The default behavior of auto-execution of queries on save is disabled
      -- this is useful when you have a big query that you don't want to run every time
      -- you save the file running those queries can crash neovim to run use the
      -- default keymap: <leader>S
      vim.g.db_ui_execute_on_save = false
    end,
  },
}
