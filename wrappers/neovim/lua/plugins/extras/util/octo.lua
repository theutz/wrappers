-- LazyVim extra: util.octo — GitHub issues/PRs/reviews inside Neovim (octo.nvim,
-- Snacks picker). Nix side: _extras/util-octo.nix (also provides the `gh` CLI).
-- LazyVim also imports lang.git (treesitter grammars + cmp-git for nvim-cmp);
-- grammars are already installed and blink.cmp is used here, so nothing to port.
local Util = require("util")

if Util.cat("util-octo") then
  -- LazyVim disables snacks' <leader>gi/gI/gp/gP (core, lua/plugins/snacks.lua)
  -- and replaces them with Octo's. Snacks maps them eagerly at startup, after
  -- this file's lze key stubs would be set, so map Octo's keys once startup is
  -- done. `:Octo` loads octo.nvim through its `cmd` trigger.
  local function map()
    -- stylua: ignore
    for _, k in ipairs({
      { "<leader>gi", "<cmd>Octo issue list<CR>", desc = "List Issues (Octo)" },
      { "<leader>gI", "<cmd>Octo issue search<CR>", desc = "Search Issues (Octo)" },
      { "<leader>gp", "<cmd>Octo pr list<CR>", desc = "List PRs (Octo)" },
      { "<leader>gP", "<cmd>Octo pr search<CR>", desc = "Search PRs (Octo)" },
      { "<leader>gr", "<cmd>Octo repo list<CR>", desc = "List Repos (Octo)" },
      { "<leader>gS", "<cmd>Octo search<CR>", desc = "Search (Octo)" },
    }) do
      vim.keymap.set("n", k[1], k[2], { desc = k.desc, silent = true })
    end
  end
  if vim.v.vim_did_enter == 1 then
    map()
  else
    vim.api.nvim_create_autocmd("VimEnter", { once = true, callback = map })
  end
end

return {
  {
    "octo.nvim",
    for_cat = "util-octo",
    cmd = "Octo",
    event = "BufReadCmd octo://*",
    on_require = "octo",
    keys = {
      { "<localleader>a", "", desc = "+assignee (Octo)", ft = "octo" },
      { "<localleader>c", "", desc = "+comment/code (Octo)", ft = "octo" },
      { "<localleader>l", "", desc = "+label (Octo)", ft = "octo" },
      { "<localleader>i", "", desc = "+issue (Octo)", ft = "octo" },
      { "<localleader>r", "", desc = "+react (Octo)", ft = "octo" },
      { "<localleader>p", "", desc = "+pr (Octo)", ft = "octo" },
      { "<localleader>pr", "", desc = "+rebase (Octo)", ft = "octo" },
      { "<localleader>ps", "", desc = "+squash (Octo)", ft = "octo" },
      { "<localleader>v", "", desc = "+review (Octo)", ft = "octo" },
      { "<localleader>g", "", desc = "+goto_issue (Octo)", ft = "octo" },
      { "@", "@<C-x><C-o>", mode = "i", ft = "octo", silent = true },
      { "#", "#<C-x><C-o>", mode = "i", ft = "octo", silent = true },
    },
    after = function()
      vim.treesitter.language.register("markdown", "octo")

      -- Keep some empty windows in sessions
      vim.api.nvim_create_autocmd("ExitPre", {
        group = vim.api.nvim_create_augroup("octo_exit_pre", { clear = true }),
        callback = function(ev)
          local keep = { "octo" }
          for _, win in ipairs(vim.api.nvim_list_wins()) do
            local buf = vim.api.nvim_win_get_buf(win)
            if vim.tbl_contains(keep, vim.bo[buf].filetype) then
              vim.bo[buf].buftype = "" -- set buftype to empty to keep the window
            end
          end
        end,
      })

      require("octo").setup({
        enable_builtin = true,
        default_to_projects_v2 = true,
        default_merge_method = "squash",
        picker = "snacks",
      })
    end,
  },
}
