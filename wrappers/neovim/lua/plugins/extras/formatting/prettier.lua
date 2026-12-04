-- LazyVim extra: formatting.prettier — prettier through conform.nvim for web
-- filetypes. Nix side: _extras/formatting-prettier.nix
-- Set `vim.g.lazyvim_prettier_needs_config = true` to only format when a
-- prettier config file is found for the file.
local Util = require("util")

---@alias ConformCtx {buf: number, filename: string, dirname: string}
local M = {}

local supported = {
  "css",
  "graphql",
  "handlebars",
  "html",
  "javascript",
  "javascriptreact",
  "json",
  "jsonc",
  "less",
  "markdown",
  "markdown.mdx",
  "scss",
  "typescript",
  "typescriptreact",
  "vue",
  "yaml",
}

--- Checks if a Prettier config file exists for the given context
---@param ctx ConformCtx
function M.has_config(ctx)
  vim.fn.system({ "prettier", "--find-config-path", ctx.filename })
  return vim.v.shell_error == 0
end

--- Checks if a parser can be inferred for the given context:
--- * If the filetype is in the supported list, return true
--- * Otherwise, check if a parser can be inferred
---@param ctx ConformCtx
function M.has_parser(ctx)
  local ft = vim.bo[ctx.buf].filetype --[[@as string]]
  -- default filetypes are always supported
  if vim.tbl_contains(supported, ft) then
    return true
  end
  -- otherwise, check if a parser can be inferred
  local ret = vim.fn.system({ "prettier", "--file-info", ctx.filename })
  ---@type boolean, string?
  local ok, parser = pcall(function()
    return vim.fn.json_decode(ret).inferredParser
  end)
  return ok and parser and parser ~= vim.NIL
end

-- stand-in for LazyVim.memoize: cache results per (buffer filetype, filename)
local function memoize(fn)
  local cache = {}
  return function(ctx)
    local key = (vim.bo[ctx.buf].filetype or "") .. "\0" .. (ctx.filename or "")
    if cache[key] == nil then
      cache[key] = fn(ctx) and true or false
    end
    return cache[key]
  end
end

M.has_config = memoize(M.has_config)
M.has_parser = memoize(M.has_parser)

if Util.cat("formatting-prettier") then
  for _, ft in ipairs(supported) do
    -- prettier runs first (LazyVim's markdown order: prettier, markdownlint-cli2, markdown-toc)
    local list = Util.formatters_by_ft[ft] or {}
    if not vim.tbl_contains(list, "prettier") then
      table.insert(list, 1, "prettier")
    end
    Util.formatters_by_ft[ft] = list
  end

  Util.formatters.prettier = vim.tbl_deep_extend("force", Util.formatters.prettier or {}, {
    condition = function(_, ctx)
      return M.has_parser(ctx) and (vim.g.lazyvim_prettier_needs_config ~= true or M.has_config(ctx))
    end,
  })
end

return {}
