require("gitsigns").setup({
  current_line_blame_opts = { delay = 300 },
})

require("diffview").setup({
  enhanced_diff_hl = true,
  view = { merge_tool = { layout = "diff3_mixed" } },
})

require("octo").setup({ picker = "fzf-lua" })

-- lazygit in a floating terminal, no plugin needed
local function float_term(cmd)
  local buf = vim.api.nvim_create_buf(false, true)
  local width = math.floor(vim.o.columns * 0.9)
  local height = math.floor(vim.o.lines * 0.9)
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = math.floor((vim.o.lines - height) / 2),
    col = math.floor((vim.o.columns - width) / 2),
    style = "minimal",
  })
  vim.fn.jobstart(cmd, {
    term = true,
    on_exit = function()
      if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
      pcall(vim.api.nvim_buf_delete, buf, { force = true })
      vim.cmd.checktime()
    end,
  })
  vim.cmd.startinsert()
end

vim.api.nvim_create_user_command("LazyGit", function() float_term({ "lazygit" }) end, {})
vim.api.nvim_create_user_command("LazyGitFile", function()
  float_term({ "lazygit", "-f", vim.fn.expand("%:p") })
end, {})

-- Review the whole branch (commits + uncommitted work) against the default branch
local function default_branch()
  local origin = vim.trim(vim.fn.system("git rev-parse --abbrev-ref origin/HEAD"))
  if vim.v.shell_error == 0 then return origin end
  for _, name in ipairs({ "main", "master" }) do
    vim.fn.system({ "git", "rev-parse", "--verify", "--quiet", name })
    if vim.v.shell_error == 0 then return name end
  end
end

vim.api.nvim_create_user_command("ReviewBranch", function()
  local base = default_branch()
  if not base then return vim.notify("ReviewBranch: no origin/HEAD, main or master", vim.log.levels.WARN) end
  vim.cmd("DiffviewOpen " .. base .. "...HEAD --imply-local")
end, {})
