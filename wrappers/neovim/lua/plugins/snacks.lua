-- snacks.nvim: LazyVim's ui.lua + util.lua snacks opts, plus the default
-- snacks_picker and snacks_explorer extras.
local Util = require("util")

local function term_nav(dir)
  return function(self)
    return self:is_floating() and "<c-" .. dir .. ">" or vim.schedule(function()
      vim.cmd.wincmd(dir)
    end)
  end
end

return {
  {
    "snacks.nvim",
    lazy = false,
    priority = 1000,
    after = function()
      require("snacks").setup({
        bigfile = { enabled = true },
        quickfile = { enabled = true },
        indent = { enabled = true },
        input = { enabled = true },
        notifier = { enabled = true },
        scope = { enabled = true },
        scroll = { enabled = true },
        statuscolumn = { enabled = true },
        words = { enabled = true },
        explorer = {},
        terminal = {
          win = {
            keys = {
              nav_h = { "<C-h>", term_nav("h"), desc = "Go to Left Window", expr = true, mode = "t" },
              nav_j = { "<C-j>", term_nav("j"), desc = "Go to Lower Window", expr = true, mode = "t" },
              nav_k = { "<C-k>", term_nav("k"), desc = "Go to Upper Window", expr = true, mode = "t" },
              nav_l = { "<C-l>", term_nav("l"), desc = "Go to Right Window", expr = true, mode = "t" },
              hide_slash = { "<C-/>", "hide", desc = "Hide Terminal", mode = "t" },
              hide_underscore = { "<c-_>", "hide", desc = "which_key_ignore", mode = "t" },
            },
          },
        },
        picker = {
          win = {
            input = {
              keys = {
                ["<a-c>"] = { "toggle_cwd", mode = { "n", "i" } },
                ["<a-t>"] = { "trouble_open", mode = { "n", "i" } },
              },
            },
          },
          actions = {
            toggle_cwd = function(p)
              local root = Util.root(p.input.filter.current_buf)
              local cwd = vim.fs.normalize(vim.uv.cwd() or ".")
              p:set_cwd(p:cwd() == root and cwd or root)
              p:find()
            end,
            trouble_open = function(...)
              return require("trouble.sources.snacks").actions.trouble_open.action(...)
            end,
          },
        },
        dashboard = {
          preset = {
            header = [[
          ██╗      █████╗ ███████╗██╗   ██╗██╗   ██╗██╗███╗   ███╗          Z
          ██║     ██╔══██╗╚══███╔╝╚██╗ ██╔╝██║   ██║██║████╗ ████║      Z
          ██║     ███████║  ███╔╝  ╚████╔╝ ██║   ██║██║██╔████╔██║   z
          ██║     ██╔══██║ ███╔╝    ╚██╔╝  ╚██╗ ██╔╝██║██║╚██╔╝██║ z
          ███████╗██║  ██║███████╗   ██║    ╚████╔╝ ██║██║ ╚═╝ ██║
          ╚══════╝╚═╝  ╚═╝╚══════╝   ╚═╝     ╚═══╝  ╚═╝╚═╝     ╚═╝
   ]],
            -- No "Lazy" / "Lazy Extras" entries: plugins are managed by nix.
            -- stylua: ignore
            keys = {
              { icon = " ", key = "f", desc = "Find File", action = ":lua Snacks.dashboard.pick('files')" },
              { icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
              { icon = " ", key = "g", desc = "Find Text", action = ":lua Snacks.dashboard.pick('live_grep')" },
              { icon = " ", key = "r", desc = "Recent Files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
              { icon = " ", key = "c", desc = "Config", action = function() Snacks.dashboard.pick("files", { cwd = Util.config_dir() }) end },
              { icon = " ", key = "s", desc = "Restore Session", section = "session" },
              { icon = " ", key = "q", desc = "Quit", action = ":qa" },
            },
          },
          sections = {
            { section = "header" },
            { section = "keys", gap = 1, padding = 1 },
          },
        },
      })

      -- stylua: ignore
      Util.set_keys({
        -- ui.lua / util.lua
        { "<leader>un", function() Snacks.notifier.hide() end, desc = "Dismiss All Notifications" },
        { "<leader>.",  function() Snacks.scratch() end, desc = "Toggle Scratch Buffer" },
        { "<leader>S",  function() Snacks.scratch.select() end, desc = "Select Scratch Buffer" },
        { "<leader>dps", function() Snacks.profiler.scratch() end, desc = "Profiler Scratch Buffer" },
        -- snacks_explorer extra
        { "<leader>fe", function() Snacks.explorer({ cwd = Util.root() }) end, desc = "Explorer Snacks (root dir)" },
        { "<leader>fE", function() Snacks.explorer() end, desc = "Explorer Snacks (cwd)" },
        { "<leader>e", "<leader>fe", desc = "Explorer Snacks (root dir)", remap = true },
        { "<leader>E", "<leader>fE", desc = "Explorer Snacks (cwd)", remap = true },
        -- snacks_picker extra
        { "<leader>,", function() Snacks.picker.buffers() end, desc = "Buffers" },
        { "<leader>/", Util.pick("grep"), desc = "Grep (Root Dir)" },
        { "<leader>:", function() Snacks.picker.command_history() end, desc = "Command History" },
        { "<leader><space>", Util.pick("files"), desc = "Find Files (Root Dir)" },
        { "<leader>n", function() Snacks.picker.notifications() end, desc = "Notification History" },
        { "<leader>fb", function() Snacks.picker.buffers() end, desc = "Buffers" },
        { "<leader>fB", function() Snacks.picker.buffers({ hidden = true, nofile = true }) end, desc = "Buffers (all)" },
        { "<leader>fc", function() Snacks.picker.files({ cwd = Util.config_dir() }) end, desc = "Find Config File" },
        { "<leader>ff", Util.pick("files"), desc = "Find Files (Root Dir)" },
        { "<leader>fF", Util.pick("files", { root = false }), desc = "Find Files (cwd)" },
        { "<leader>fg", function() Snacks.picker.git_files() end, desc = "Find Files (git-files)" },
        { "<leader>fr", Util.pick("recent"), desc = "Recent" },
        { "<leader>fR", function() Snacks.picker.recent({ filter = { cwd = true }}) end, desc = "Recent (cwd)" },
        { "<leader>fp", function() Snacks.picker.projects() end, desc = "Projects" },
        { "<leader>gd", function() Snacks.picker.git_diff() end, desc = "Git Diff (hunks)" },
        { "<leader>gD", function() Snacks.picker.git_diff({ base = "origin", group = true }) end, desc = "Git Diff (origin)" },
        { "<leader>gs", function() Snacks.picker.git_status() end, desc = "Git Status" },
        { "<leader>gS", function() Snacks.picker.git_stash() end, desc = "Git Stash" },
        { "<leader>gi", function() Snacks.picker.gh_issue() end, desc = "GitHub Issues (open)" },
        { "<leader>gI", function() Snacks.picker.gh_issue({ state = "all" }) end, desc = "GitHub Issues (all)" },
        { "<leader>gp", function() Snacks.picker.gh_pr() end, desc = "GitHub Pull Requests (open)" },
        { "<leader>gP", function() Snacks.picker.gh_pr({ state = "all" }) end, desc = "GitHub Pull Requests (all)" },
        { "<leader>sb", function() Snacks.picker.lines() end, desc = "Buffer Lines" },
        { "<leader>sB", function() Snacks.picker.grep_buffers() end, desc = "Grep Open Buffers" },
        { "<leader>sg", Util.pick("grep"), desc = "Grep (Root Dir)" },
        { "<leader>sG", Util.pick("grep", { root = false }), desc = "Grep (cwd)" },
        { "<leader>sw", Util.pick("grep_word"), desc = "Visual selection or word (Root Dir)", mode = { "n", "x" } },
        { "<leader>sW", Util.pick("grep_word", { root = false }), desc = "Visual selection or word (cwd)", mode = { "n", "x" } },
        { '<leader>s"', function() Snacks.picker.registers() end, desc = "Registers" },
        { '<leader>s/', function() Snacks.picker.search_history() end, desc = "Search History" },
        { "<leader>sa", function() Snacks.picker.autocmds() end, desc = "Autocmds" },
        { "<leader>sc", function() Snacks.picker.command_history() end, desc = "Command History" },
        { "<leader>sC", function() Snacks.picker.commands() end, desc = "Commands" },
        { "<leader>sd", function() Snacks.picker.diagnostics() end, desc = "Diagnostics" },
        { "<leader>sD", function() Snacks.picker.diagnostics_buffer() end, desc = "Buffer Diagnostics" },
        { "<leader>sh", function() Snacks.picker.help() end, desc = "Help Pages" },
        { "<leader>sH", function() Snacks.picker.highlights() end, desc = "Highlights" },
        { "<leader>si", function() Snacks.picker.icons() end, desc = "Icons" },
        { "<leader>sj", function() Snacks.picker.jumps() end, desc = "Jumps" },
        { "<leader>sk", function() Snacks.picker.keymaps() end, desc = "Keymaps" },
        { "<leader>sl", function() Snacks.picker.loclist() end, desc = "Location List" },
        { "<leader>sM", function() Snacks.picker.man() end, desc = "Man Pages" },
        { "<leader>sm", function() Snacks.picker.marks() end, desc = "Marks" },
        { "<leader>sR", function() Snacks.picker.resume() end, desc = "Resume" },
        { "<leader>sq", function() Snacks.picker.qflist() end, desc = "Quickfix List" },
        { "<leader>su", function() Snacks.picker.undo() end, desc = "Undotree" },
        { "<leader>uC", function() Snacks.picker.colorschemes() end, desc = "Colorschemes" },
      })
    end,
  },
  { "persistence.nvim",
    event = "BufReadPre",
    on_require = "persistence", -- dashboard "Restore Session"
    after = function()
      require("persistence").setup({})
    end,
    -- stylua: ignore
    keys = {
      { "<leader>qs", function() require("persistence").load() end, desc = "Restore Session" },
      { "<leader>qS", function() require("persistence").select() end,desc = "Select Session" },
      { "<leader>ql", function() require("persistence").load({ last = true }) end, desc = "Restore Last Session" },
      { "<leader>qd", function() require("persistence").stop() end, desc = "Don't Save Current Session" },
    },
  },
  { "plenary.nvim", on_require = "plenary" },
}
