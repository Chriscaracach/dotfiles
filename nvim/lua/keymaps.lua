-- Every map has a desc: the mod+F3 cheatsheet lists them.
-- Built in: K hover, grr references, grn rename, gra code action, [d ]d errors, ]c [c changes in diffs.
local map = vim.keymap.set
local fzf = require("fzf-lua")

-- General
map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })
map("n", "<leader>/", "gcc", { remap = true, desc = "Toggle comment" })
map("x", "<leader>/", "gc", { remap = true, desc = "Toggle comment" })
map("n", "<leader>fm", function() require("conform").format({ lsp_format = "fallback" }) end, { desc = "Format file" })
map("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })

-- Completion popup: Tab/S-Tab move, Enter accepts (else autopairs' Enter)
local function pum_or(key, pum_key, snippet_dir)
  return function()
    if vim.fn.pumvisible() == 1 then return pum_key end
    if vim.snippet.active({ direction = snippet_dir }) then
      return string.format("<cmd>lua vim.snippet.jump(%d)<cr>", snippet_dir)
    end
    return key
  end
end
map("i", "<Tab>", pum_or("<Tab>", "<C-n>", 1), { expr = true, desc = "Next completion item" })
map("i", "<S-Tab>", pum_or("<S-Tab>", "<C-p>", -1), { expr = true, desc = "Previous completion item" })
map("i", "<CR>", function()
  if vim.fn.pumvisible() == 1 and vim.fn.complete_info({ "selected" }).selected ~= -1 then
    return vim.keycode("<C-y>")
  end
  return require("nvim-autopairs").autopairs_cr()
end, { expr = true, replace_keycodes = false, desc = "Accept completion" })

-- Buffers
map("n", "<Tab>", "<cmd>bnext<cr>", { desc = "Next buffer" })
map("n", "<S-Tab>", "<cmd>bprevious<cr>", { desc = "Previous buffer" })
map("n", "<leader>x", function()
  local buf = vim.api.nvim_get_current_buf()
  vim.cmd.bprevious()
  if vim.api.nvim_get_current_buf() == buf then vim.cmd.enew() end
  vim.cmd("confirm bdelete " .. buf)
end, { desc = "Close buffer" })
map("n", "<leader>X", "<cmd>confirm %bdelete<cr>", { desc = "Close all buffers" })

-- Files
map("n", "<C-n>", "<cmd>NvimTreeToggle<cr>", { desc = "Toggle file tree" })
map("n", "<leader>e", "<cmd>NvimTreeFocus<cr>", { desc = "Focus file tree" })
map("n", "<leader>ff", fzf.files, { desc = "Find files" })
map("n", "<leader>fw", fzf.live_grep, { desc = "Live grep" })
map("n", "<leader>fz", fzf.blines, { desc = "Search in buffer" })

-- Review
map("n", "<leader>gm", "<cmd>ReviewBranch<cr>", { desc = "Review branch vs main" })
map("n", "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", { desc = "File history" })
map("n", "<leader>gq", "<cmd>DiffviewClose<cr>", { desc = "Close diff view" })
map("n", "<leader>gp", "<cmd>Octo pr list<cr>", { desc = "PR list" })
map("n", "<leader>gg", "<cmd>LazyGit<cr>", { desc = "LazyGit" })

-- Bottom terminal: hiding it keeps the shell running
local term_buf
map("n", "<leader>t", function()
  local win = term_buf and vim.fn.bufwinid(term_buf) or -1
  if win ~= -1 then return pcall(vim.api.nvim_win_close, win, false) end
  vim.cmd("botright 15split")
  if term_buf and vim.api.nvim_buf_is_valid(term_buf) then
    vim.api.nvim_win_set_buf(0, term_buf)
  else
    vim.cmd.terminal()
    term_buf = vim.api.nvim_get_current_buf()
    vim.bo[term_buf].buflisted = false
  end
  vim.cmd.startinsert()
end, { desc = "Toggle terminal" })

-- Claude Code
map("n", "<leader>ac", "<cmd>ClaudeCode<cr>", { desc = "Claude toggle" })
map("n", "<leader>af", "<cmd>ClaudeCodeFocus<cr>", { desc = "Claude focus" })
map("n", "<leader>ar", "<cmd>ClaudeCode --resume<cr>", { desc = "Claude resume" })
map("n", "<leader>aC", "<cmd>ClaudeCode --continue<cr>", { desc = "Claude continue" })
map("x", "<leader>as", "<cmd>ClaudeCodeSend<cr>", { desc = "Claude send selection" })
map("t", "<C-h>", "<C-\\><C-n><C-w>h", { desc = "Back to code from Claude" })
map("n", "<C-h>", "<cmd>ClaudeCodeFocus<cr>", { desc = "Focus Claude" })
