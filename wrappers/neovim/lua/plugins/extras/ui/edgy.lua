-- LazyVim extra: ui.edgy — predefined window layouts (sidebars/panels) with edgy.nvim.
-- Nix side: _extras/ui-edgy.nix
-- Windows of plugins that aren't installed are simply never matched.
-- (LazyVim's neo-tree and telescope integrations are dropped: neither is installed.)
local Util = require("util")

local function opts()
  local o = {
    bottom = {
      {
        ft = "toggleterm",
        size = { height = 0.4 },
        filter = function(buf, win)
          return vim.api.nvim_win_get_config(win).relative == ""
        end,
      },
      {
        ft = "noice",
        size = { height = 0.4 },
        filter = function(buf, win)
          return vim.api.nvim_win_get_config(win).relative == ""
        end,
      },
      "Trouble",
      { ft = "qf", title = "QuickFix" },
      {
        ft = "help",
        size = { height = 20 },
        -- don't open help files in edgy that we're editing
        filter = function(buf)
          return vim.bo[buf].buftype == "help"
        end,
      },
      { title = "Spectre", ft = "spectre_panel", size = { height = 0.4 } },
      { title = "Neotest Output", ft = "neotest-output-panel", size = { height = 15 } },
    },
    left = {
      { title = "Neotest Summary", ft = "neotest-summary" },
      -- "neo-tree",
    },
    right = {
      { title = "Grug Far", ft = "grug-far", size = { width = 0.4 } },
    },
    keys = {
      -- increase width
      ["<c-Right>"] = function(win)
        win:resize("width", 2)
      end,
      -- decrease width
      ["<c-Left>"] = function(win)
        win:resize("width", -2)
      end,
      -- increase height
      ["<c-Up>"] = function(win)
        win:resize("height", 2)
      end,
      -- decrease height
      ["<c-Down>"] = function(win)
        win:resize("height", -2)
      end,
    },
  }

  -- trouble
  for _, pos in ipairs({ "top", "bottom", "left", "right" }) do
    o[pos] = o[pos] or {}
    table.insert(o[pos], {
      ft = "trouble",
      filter = function(_buf, win)
        return vim.w[win].trouble
          and vim.w[win].trouble.position == pos
          and vim.w[win].trouble.type == "split"
          and vim.w[win].trouble.relative == "editor"
          and not vim.w[win].trouble_preview
      end,
    })
  end

  -- snacks terminal
  for _, pos in ipairs({ "top", "bottom", "left", "right" }) do
    o[pos] = o[pos] or {}
    table.insert(o[pos], {
      ft = "snacks_terminal",
      size = { height = 0.4 },
      title = "%{b:snacks_terminal.id}: %{b:term_title}",
      filter = function(_buf, win)
        return vim.w[win].snacks_win
          and vim.w[win].snacks_win.position == pos
          and vim.w[win].snacks_win.relative == "editor"
          and not vim.w[win].trouble_preview
      end,
    })
  end

  -- outline.nvim (from the editor.outline extra). It is pinned with an `open`
  -- command, so only add it when that extra is enabled.
  if Util.cat("editor-outline") then
    table.insert(o.right, {
      title = "Outline",
      ft = "Outline",
      pinned = true,
      open = "Outline",
    })
  end

  return o
end

-- Fix bufferline offsets when edgy is loaded
local function patch_bufferline_offset()
  local Offset = require("bufferline.offset")
  if not Offset.edgy then
    local get = Offset.get
    Offset.get = function()
      if package.loaded.edgy then
        local old_offset = get()
        local layout = require("edgy.config").layout
        local ret = { left = "", left_size = 0, right = "", right_size = 0 }
        for _, pos in ipairs({ "left", "right" }) do
          local sb = layout[pos]
          local title = " Sidebar" .. string.rep(" ", sb.bounds.width - 8)
          if sb and #sb.wins > 0 then
            ret[pos] = old_offset[pos .. "_size"] > 0 and old_offset[pos]
              or pos == "left" and ("%#Bold#" .. title .. "%*" .. "%#BufferLineOffsetSeparator#│%*")
              or pos == "right" and ("%#BufferLineOffsetSeparator#│%*" .. "%#Bold#" .. title .. "%*")
            ret[pos .. "_size"] = old_offset[pos .. "_size"] > 0 and old_offset[pos .. "_size"] or sb.bounds.width
          end
        end
        ret.total_size = ret.left_size + ret.right_size
        if ret.total_size > 0 then
          return ret
        end
      end
      return get()
    end
    Offset.edgy = true
  end
end

return {
  {
    "edgy.nvim",
    for_cat = "ui-edgy",
    event = Util.VeryLazy,
    on_require = "edgy",
    keys = {
      {
        "<leader>ue",
        function()
          require("edgy").toggle()
        end,
        desc = "Edgy Toggle",
      },
      -- stylua: ignore
      { "<leader>uE", function() require("edgy").select() end, desc = "Edgy Select Window" },
    },
    after = function()
      require("edgy").setup(opts())
    end,
  },

  -- Not a plugin: runs the bufferline offset patch once bufferline.nvim loads.
  {
    "edgy-bufferline-offset",
    for_cat = "ui-edgy",
    on_plugin = "bufferline.nvim",
    load = function() end,
    after = patch_bufferline_offset,
  },
}
