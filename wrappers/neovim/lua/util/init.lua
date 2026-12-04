-- Minimal stand-ins for the `LazyVim.*` helpers that LazyVim's config relies on.
local M = {}

M.icons = {
  misc = { dots = "󰇘" },
  diagnostics = { Error = " ", Warn = " ", Hint = " ", Info = " " },
  git = { added = " ", modified = " ", removed = " " },
  kinds = {
    Array = " ", Boolean = "󰨙 ", Class = " ", Color = " ", Control = " ",
    Collapsed = " ", Constant = "󰏿 ", Constructor = " ", Enum = " ",
    EnumMember = " ", Event = " ", Field = " ", File = " ", Folder = " ",
    Function = "󰊕 ", Interface = " ", Key = " ", Keyword = " ", Method = "󰊕 ",
    Module = " ", Namespace = "󰦮 ", Null = " ", Number = "󰎠 ", Object = " ",
    Operator = " ", Package = " ", Property = " ", Reference = " ",
    Snippet = "󱄽 ", String = " ", Struct = "󰆼 ", Text = " ",
    TypeParameter = " ", Unit = " ", Value = " ", Variable = "󰀫 ",
  },
}

-- Symbol kinds shown by the LSP symbol pickers (LazyVim's `kind_filter`).
M.kind_filter = {
  "Class", "Constructor", "Enum", "Field", "Function", "Interface", "Method",
  "Module", "Namespace", "Package", "Property", "Struct", "Trait",
}

-- Shared per-filetype tool registries. lazy.nvim merged plugin `opts` from
-- every spec; here lua/plugins/lang/*.lua add to these tables instead, and
-- conform / nvim-lint read them when they load.
M.formatters_by_ft = {
  lua = { "stylua" },
  fish = { "fish_indent" },
  sh = { "shfmt" },
}
M.linters_by_ft = {
  fish = { "fish" },
}
-- conform `formatters` / nvim-lint `linters` option overrides, by tool name
-- (deep-merged into the tool's defaults; nvim-lint also honours `prepend_args`).
M.formatters = {}
M.linters = {}

-- Other registries filled at import time by lua/plugins/{extras,lang}/*.lua and
-- read when the owning plugin loads (see the consumer named in each comment).
M.registry = {
  -- plugins/coding.lua → blink.cmp `sources`
  blink = {
    default = { "lsp", "path", "snippets", "buffer" },
    per_filetype = {}, ---@type table<string, string[]>
    providers = {}, ---@type table<string, table>
  },
  -- plugins/editor.lua → which-key `spec` (entries appended as-is)
  which_key = {},
  -- plugins/ui.lua → extra lualine components, appended to the section
  lualine = { lualine_c = {}, lualine_x = {} },
  -- extras/test/core.lua → neotest adapters: name → fun(): adapter
  neotest_adapters = {}, ---@type table<string, fun(): table>
  -- extras/test/core.lua → per-adapter neotest config, by adapter name
  neotest_opts = {},
}

--- Is the top-level spec `name` from module.nix (or a _extras/*.nix fragment) enabled?
function M.cat(name)
  -- under nix a spec missing from settings.cats (e.g. its _extras file was
  -- deleted) is disabled, matching the `for_cat` handler in init.lua
  return nixInfo(not nixInfo.isNix, "settings", "cats", name)
end

--- Was plugin `name` (its pname / pack dir name) installed by nix?
function M.has(name)
  return nixInfo.plugin_path(name) ~= nil
end

--- Run `fn(client, buf)` whenever an LSP client attaches, optionally only for
--- the client called `name` (stand-in for LazyVim.lsp.on_attach).
---@param fn fun(client: vim.lsp.Client, buf: integer)
---@param name? string
function M.on_attach(fn, name)
  return vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(ev)
      local client = vim.lsp.get_client_by_id(ev.data.client_id)
      if client and (not name or client.name == name) then
        fn(client, ev.buf)
      end
    end,
  })
end

--- Append `items` to list `t[key]`, creating it (dedupes).
function M.extend(t, key, items)
  t[key] = t[key] or {}
  for _, v in ipairs(items) do
    if not vim.tbl_contains(t[key], v) then
      table.insert(t[key], v)
    end
  end
  return t[key]
end

-- LazyVim's event aliases, translated for lze.
M.LazyFile = { "BufReadPost", "BufNewFile", "BufWritePre" }
M.VeryLazy = "DeferredUIEnter"

local function norm(p)
  return p and vim.fs.normalize(p) or nil
end

--- Root dir detection, after LazyVim's `vim.g.root_spec`: lsp → patterns → cwd.
---@param buf? integer
---@return string
function M.root(buf)
  buf = (buf == nil or buf == 0) and vim.api.nvim_get_current_buf() or buf
  local name = vim.api.nvim_buf_get_name(buf)
  local path = name ~= "" and norm(vim.uv.fs_realpath(name) or name) or nil
  if path then
    local ignore = vim.g.root_lsp_ignore or {}
    for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
      if not vim.tbl_contains(ignore, client.name) then
        local roots = vim.tbl_map(function(ws)
          return vim.uri_to_fname(ws.uri)
        end, client.config.workspace_folders or {})
        roots[#roots + 1] = client.root_dir
        for _, r in ipairs(roots) do
          r = norm(r)
          -- a parent dir of the file, not just a string prefix (/src/app vs /src/app-v2)
          if r and (path == r or path:sub(1, #r + 1) == r .. "/") then
            return r
          end
        end
      end
    end
    local r = vim.fs.root(buf, { ".git", "lua" })
    if r then
      return norm(r)
    end
  end
  return norm(vim.uv.cwd())
end

--- The config dir neovim actually uses (settings.config_directory, a nix store
--- path unless made impure in module.nix), not ~/.config/nvim.
function M.config_dir()
  return nixInfo(vim.fn.stdpath("config"), "settings", "config_directory")
end

--- Root of the git repo of the current buffer (or cwd).
function M.git_root()
  return norm(vim.fs.root(0, ".git")) or M.root()
end

--- Picker helper: like `LazyVim.pick(source, opts)`; uses the root dir unless `root = false`.
function M.pick(source, opts)
  return function()
    -- copy per call: the captured `opts` must keep `root`/no `cwd` for next time
    local o = vim.deepcopy(opts or {})
    if o.root ~= false then
      o.cwd = o.cwd or M.root()
    end
    o.root = nil
    Snacks.picker.pick(source, o)
  end
end

--- Set a list of lazy.nvim/lze-style key specs immediately (for eager plugins).
---@param keys table[]
function M.set_keys(keys)
  for _, k in ipairs(keys) do
    local opts = {}
    for key, v in pairs(k) do
      if type(key) == "string" and key ~= "mode" and key ~= "ft" then
        opts[key] = v
      end
    end
    vim.keymap.set(k.mode or "n", k[1], k[2], opts)
  end
end

return M
