-- Statusline and buffer tabline, no plugins

local modes = {
  n = "NORMAL", i = "INSERT", v = "VISUAL", V = "V-LINE", ["\22"] = "V-BLOCK",
  c = "COMMAND", R = "REPLACE", t = "TERMINAL", s = "SELECT", S = "SELECT",
}

local function git()
  local head = vim.b.gitsigns_head
  if not head or head == "" then return "" end
  return "   " .. head .. " " .. (vim.b.gitsigns_status or "")
end

local function lsp()
  local names = vim.tbl_map(function(c) return c.name end, vim.lsp.get_clients({ bufnr = 0 }))
  return #names > 0 and ("  " .. table.concat(names, ", ")) or ""
end

function _G.statusline()
  local mode = modes[vim.fn.mode():sub(1, 1)] or vim.fn.mode()
  return table.concat({
    "%#PmenuSel# ", mode, " %*",
    git(),
    "  %<%f %m%r",
    "%=",
    vim.diagnostic.status(),
    lsp(),
    "  %l:%c  %P ",
  })
end

local devicons = require("nvim-web-devicons")

function _G.tabline()
  local cur = vim.api.nvim_get_current_buf()
  local out = {}
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].buflisted then
      local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ":t")
      if name == "" then name = "[No Name]" end
      local icon = devicons.get_icon(name, nil, { default = true })
      out[#out + 1] = string.format(
        "%%#%s#%%%d@v:lua.tabline_click@ %s %s%s %%T",
        buf == cur and "TabLineSel" or "TabLine",
        buf,
        icon,
        name:gsub("%%", "%%%%"),
        vim.bo[buf].modified and " ●" or ""
      )
    end
  end
  out[#out + 1] = "%#TabLineFill#%="
  -- diffview/octo open tab pages; show where we are
  local tabs = vim.fn.tabpagenr("$")
  if tabs > 1 then out[#out + 1] = string.format("%%#TabLineSel# tab %d/%d ", vim.fn.tabpagenr(), tabs) end
  return table.concat(out)
end

function _G.tabline_click(buf)
  if not vim.bo.buflisted then vim.cmd.wincmd("p") end
  vim.api.nvim_set_current_buf(buf)
end

vim.o.statusline = "%!v:lua.statusline()"
vim.o.tabline = "%!v:lua.tabline()"
