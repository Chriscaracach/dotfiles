-- Follows the desktop theme switcher: ~/.config/themes/current -> <theme>/
-- Each theme folder has an nvim.lua that loads and sets its colorscheme.
local themes = vim.fn.expand("~/.config/themes")
local current = themes .. "/current"

local function apply()
  local file = current .. "/nvim.lua"
  if not vim.uv.fs_stat(file) then return vim.cmd.colorscheme("default") end
  local ok, err = pcall(dofile, file)
  if not ok then vim.notify("theme: " .. err, vim.log.levels.WARN) end
end

apply()

-- The switcher flips the symlink; watch the folder and re-apply live
local target = vim.uv.fs_readlink(current)
local watcher = vim.uv.new_fs_event()
if watcher and vim.uv.fs_stat(themes) then
  watcher:start(themes, {}, vim.schedule_wrap(function()
    local new = vim.uv.fs_readlink(current)
    if new and new ~= target then
      target = new
      apply()
    end
  end))
end
