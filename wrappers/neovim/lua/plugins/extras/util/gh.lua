-- LazyVim extra: util.gh — GitHub PRs/issues/reviews with gh.nvim + litee.nvim.
-- Nix side: _extras/util-gh.nix (the `gh` CLI comes from _extras/util-octo.nix).
-- LazyVim also imports lang.git (treesitter grammars + cmp-git for nvim-cmp);
-- grammars are already installed and blink.cmp is used here, so nothing to port.
local Util = require("util")

if Util.cat("util-gh") then
  vim.list_extend(Util.registry.which_key, {
    { "<leader>G", group = "Github" },
    { "<leader>Gc", group = "Commits" },
    { "<leader>Gi", group = "Issues" },
    { "<leader>Gl", group = "Litee" },
    { "<leader>Gp", group = "Pull Request" },
    { "<leader>Gr", group = "Review" },
    { "<leader>Gt", group = "Threads" },
  })
end

return {
  {
    "litee.nvim",
    for_cat = "util-gh",
    on_require = "litee.lib",
    dep_of = "gh.nvim",
  },
  {
    "gh.nvim",
    for_cat = "util-gh",
    keys = {
      { "<leader>Gcc", "<cmd>GHCloseCommit<cr>", desc = "Close" },
      { "<leader>Gce", "<cmd>GHExpandCommit<cr>", desc = "Expand" },
      { "<leader>Gco", "<cmd>GHOpenToCommit<cr>", desc = "Open To" },
      { "<leader>Gcp", "<cmd>GHPopOutCommit<cr>", desc = "Pop Out" },
      { "<leader>Gcz", "<cmd>GHCollapseCommit<cr>", desc = "Collapse" },
      { "<leader>Gip", "<cmd>GHPreviewIssue<cr>", desc = "Preview" },
      { "<leader>Gio", "<cmd>GHOpenIssue<cr>", desc = "Open" },
      { "<leader>Glt", "<cmd>LTPanel<cr>", desc = "Toggle Panel" },
      { "<leader>Gpc", "<cmd>GHClosePR<cr>", desc = "Close" },
      { "<leader>Gpd", "<cmd>GHPRDetails<cr>", desc = "Details" },
      { "<leader>Gpe", "<cmd>GHExpandPR<cr>", desc = "Expand" },
      { "<leader>Gpo", "<cmd>GHOpenPR<cr>", desc = "Open" },
      { "<leader>Gpp", "<cmd>GHPopOutPR<cr>", desc = "PopOut" },
      { "<leader>Gpr", "<cmd>GHRefreshPR<cr>", desc = "Refresh" },
      { "<leader>Gpt", "<cmd>GHOpenToPR<cr>", desc = "Open To" },
      { "<leader>Gpz", "<cmd>GHCollapsePR<cr>", desc = "Collapse" },
      { "<leader>Grb", "<cmd>GHStartReview<cr>", desc = "Begin" },
      { "<leader>Grc", "<cmd>GHCloseReview<cr>", desc = "Close" },
      { "<leader>Grd", "<cmd>GHDeleteReview<cr>", desc = "Delete" },
      { "<leader>Gre", "<cmd>GHExpandReview<cr>", desc = "Expand" },
      { "<leader>Grs", "<cmd>GHSubmitReview<cr>", desc = "Submit" },
      { "<leader>Grz", "<cmd>GHCollapseReview<cr>", desc = "Collapse" },
      { "<leader>Gtc", "<cmd>GHCreateThread<cr>", desc = "Create" },
      { "<leader>Gtn", "<cmd>GHNextThread<cr>", desc = "Next" },
      { "<leader>Gtt", "<cmd>GHToggleThread<cr>", desc = "Toggle" },
    },
    after = function()
      require("litee.lib").setup()
      require("litee.gh").setup({})
    end,
  },
}
