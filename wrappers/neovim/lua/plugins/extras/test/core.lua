-- LazyVim extra: test.core — neotest; adapters come from lang extras.
-- Nix side: _extras/test-core.nix.
--
-- Adapters: lang extras register `Util.registry.neotest_adapters[name] = function() return adapter end`
-- at import time. Each is called when neotest loads (errors are skipped). Optional
-- per-adapter config: `Util.registry.neotest_opts[name] = { ... }` (applied the way
-- LazyVim applies `opts.adapters[name]`), or `= false` to drop that adapter.
local Util = require("util")

if Util.cat("test-core") then
  table.insert(Util.registry.which_key, { "<leader>t", group = "test" })
end

local function adapters()
  local ret = {}
  for name, fn in pairs(Util.registry.neotest_adapters) do
    local config = Util.registry.neotest_opts[name]
    if config ~= false then
      local ok, adapter = pcall(fn)
      if ok and type(config) == "table" and not vim.tbl_isempty(config) then
        ok, adapter = pcall(function()
          local meta = getmetatable(adapter)
          if adapter.setup then
            adapter.setup(config)
          elseif adapter.adapter then
            adapter.adapter(config)
            adapter = adapter.adapter
          elseif meta and meta.__call then
            adapter = adapter(config)
          else
            error("Adapter " .. name .. " does not support setup")
          end
          return adapter
        end)
      end
      if ok and adapter then
        ret[#ret + 1] = adapter
      else
        vim.notify(
          "neotest adapter " .. name .. " failed:\n" .. tostring(adapter),
          vim.log.levels.WARN,
          { title = "neotest" }
        )
      end
    end
  end
  return ret
end

-- stylua: ignore
local keys = {
  { "<leader>ta", function() require("neotest").run.attach() end, desc = "Attach to Test (Neotest)" },
  { "<leader>tt", function() require("neotest").run.run(vim.fn.expand("%")) end, desc = "Run File (Neotest)" },
  { "<leader>tT", function() require("neotest").run.run(vim.uv.cwd()) end, desc = "Run All Test Files (Neotest)" },
  { "<leader>tr", function() require("neotest").run.run() end, desc = "Run Nearest (Neotest)" },
  { "<leader>tl", function() require("neotest").run.run_last() end, desc = "Run Last (Neotest)" },
  { "<leader>ts", function() require("neotest").summary.toggle() end, desc = "Toggle Summary (Neotest)" },
  { "<leader>to", function() require("neotest").output.open({ enter = true, auto_close = true }) end, desc = "Show Output (Neotest)" },
  { "<leader>tO", function() require("neotest").output_panel.toggle() end, desc = "Toggle Output Panel (Neotest)" },
  { "<leader>tS", function() require("neotest").run.stop() end, desc = "Stop (Neotest)" },
  { "<leader>tw", function() require("neotest").watch.toggle(vim.fn.expand("%")) end, desc = "Toggle Watch (Neotest)" },
}
if Util.cat("dap-core") then
  -- stylua: ignore
  table.insert(keys, { "<leader>td", function() require("neotest").run.run({ strategy = "dap" }) end, desc = "Debug Nearest" })
end

return {
  {
    "neotest",
    for_cat = "test-core",
    cmd = "Neotest",
    on_require = "neotest",
    keys = keys,
    after = function()
      local has_trouble = Util.has("trouble.nvim")
      local opts = {
        adapters = adapters(),
        status = { virtual_text = true },
        output = { open_on_run = true },
        quickfix = {
          open = function()
            if has_trouble then
              require("trouble").open({ mode = "quickfix", focus = false })
            else
              vim.cmd("copen")
            end
          end,
        },
        consumers = {},
      }

      local neotest_ns = vim.api.nvim_create_namespace("neotest")
      vim.diagnostic.config({
        virtual_text = {
          format = function(diagnostic)
            -- Replace newline and tab characters with space for more compact diagnostics
            local message = diagnostic.message:gsub("\n", " "):gsub("\t", " "):gsub("%s+", " "):gsub("^%s+", "")
            return message
          end,
        },
      }, neotest_ns)

      if has_trouble then
        -- Refresh and auto close trouble after running tests
        ---@type neotest.Consumer
        opts.consumers.trouble = function(client)
          client.listeners.results = function(adapter_id, results, partial)
            if partial then
              return
            end
            local tree = assert(client:get_position(nil, { adapter = adapter_id }))

            local failed = 0
            for pos_id, result in pairs(results) do
              if result.status == "failed" and tree:get_key(pos_id) then
                failed = failed + 1
              end
            end
            vim.schedule(function()
              local trouble = require("trouble")
              if trouble.is_open() then
                trouble.refresh()
                if failed == 0 then
                  trouble.close()
                end
              end
            end)
            return {}
          end
        end
      end

      -- editor.overseer: run tests as overseer tasks
      if Util.cat("editor-overseer") and Util.has("overseer.nvim") then
        opts.consumers.overseer = require("neotest.consumers.overseer")
      end

      require("neotest").setup(opts)
    end,
  },
}
