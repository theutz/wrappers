-- Format-on-save, modelled on LazyVim.format: conform.nvim with LSP fallback,
-- toggled globally (vim.g.autoformat) or per buffer (vim.b.autoformat).
local M = {}

function M.enabled(buf)
  buf = (buf == nil or buf == 0) and vim.api.nvim_get_current_buf() or buf
  local b = vim.b[buf].autoformat
  if b ~= nil then
    return b
  end
  return vim.g.autoformat == nil or vim.g.autoformat
end

function M.format(opts)
  require("conform").format(vim.tbl_extend("force", { bufnr = 0 }, opts or {}))
end

---@param buffer? boolean
function M.snacks_toggle(buffer)
  return Snacks.toggle({
    name = "Auto Format (" .. (buffer and "Buffer" or "Global") .. ")",
    get = function()
      if buffer then
        return M.enabled()
      end
      return vim.g.autoformat == nil or vim.g.autoformat
    end,
    set = function(state)
      if buffer then
        vim.b.autoformat = state
      else
        vim.g.autoformat = state
        vim.b.autoformat = nil
      end
    end,
  })
end

return M
