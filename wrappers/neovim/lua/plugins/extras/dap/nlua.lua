-- LazyVim extra: dap.nlua — debug Neovim Lua with one-small-step-for-vimkind (osv).
-- Nix side: _extras/dap-nlua.nix. Needs dap-core.
return {
  {
    "one-small-step-for-vimkind",
    for_cat = "dap-nlua",
    enabled = require("util").cat("dap-core"),
    on_plugin = "nvim-dap",
    on_require = "osv",
    -- stylua: ignore
    keys = {
      { "<leader>dL", function() require("osv").launch({ port = 8086 }) end, desc = "Launch Lua Adapter Server (osv)" },
    },
    after = function()
      local dap = require("dap")
      dap.adapters.nlua = function(callback, conf)
        local adapter = {
          type = "server",
          host = conf.host or "127.0.0.1",
          port = conf.port or 8086,
        }
        if conf.start_neovim then
          local dap_run = dap.run
          dap.run = function(c)
            adapter.port = c.port
            adapter.host = c.host
          end
          require("osv").run_this()
          dap.run = dap_run
        end
        callback(adapter)
      end
      dap.configurations.lua = {
        {
          type = "nlua",
          request = "attach",
          name = "Run this file",
          start_neovim = {},
        },
        {
          type = "nlua",
          request = "attach",
          name = "Attach to running Neovim instance (port = 8086)",
          port = 8086,
        },
      }
    end,
  },
}
