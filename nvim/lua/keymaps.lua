-- Every map has a desc: the mod+F3 cheatsheet lists them.
-- LSP defaults from nvim: K hover, grn rename, gra code action, grr references,
-- gri implementation, gO symbols, [d ]d diagnostics, <C-w>d diagnostic float.
local map = vim.keymap.set
local gs = require("gitsigns")
local fzf = require("fzf-lua")

-- General
map("n", ";", ":", { desc = "Command mode" })
map("i", "jk", "<Esc>", { desc = "Exit insert mode" })
map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })
map("n", "<C-s>", "<cmd>w<cr>", { desc = "Save file" })
map("n", "<leader>/", "gcc", { remap = true, desc = "Toggle comment" })
map("x", "<leader>/", "gc", { remap = true, desc = "Toggle comment" })
map("n", "<leader>fm", function() require("conform").format({ lsp_format = "fallback" }) end, { desc = "Format file" })

-- Windows and terminal
map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
map("n", "<C-j>", "<C-w>j", { desc = "Window down" })
map("n", "<C-k>", "<C-w>k", { desc = "Window up" })
map("n", "<C-l>", "<C-w>l", { desc = "Window right" })
map("t", "<C-x>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
map("t", "<C-h>", "<C-\\><C-n><C-w>h", { desc = "Window left" })

-- Buffers
map("n", "<Tab>", "<cmd>bnext<cr>", { desc = "Next buffer" })
map("n", "<S-Tab>", "<cmd>bprevious<cr>", { desc = "Previous buffer" })
map("n", "<leader>x", function()
  local buf = vim.api.nvim_get_current_buf()
  vim.cmd.bprevious()
  if vim.api.nvim_get_current_buf() == buf then vim.cmd.enew() end
  vim.cmd("confirm bdelete " .. buf)
end, { desc = "Close buffer" })

-- Files and search
map("n", "<C-n>", "<cmd>NvimTreeToggle<cr>", { desc = "Toggle file tree" })
map("n", "<leader>e", "<cmd>NvimTreeFocus<cr>", { desc = "Focus file tree" })
map("n", "<leader>ff", fzf.files, { desc = "Find files" })
map("n", "<leader>fw", fzf.live_grep, { desc = "Live grep" })
map("n", "<leader>fb", fzf.buffers, { desc = "Find buffers" })
map("n", "<leader>fo", fzf.oldfiles, { desc = "Recent files" })
map("n", "<leader>fz", fzf.blines, { desc = "Search in buffer" })
map("n", "<leader>fh", fzf.helptags, { desc = "Help tags" })
map("n", "<leader>fr", fzf.resume, { desc = "Resume last search" })

-- LSP and diagnostics
map("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })
map("n", "gD", vim.lsp.buf.declaration, { desc = "Go to declaration" })
map("n", "<leader>xx", vim.diagnostic.setqflist, { desc = "Diagnostics (all)" })
map("n", "<leader>xX", vim.diagnostic.setloclist, { desc = "Diagnostics (buffer)" })

-- Review: diffs and history
map("n", "<leader>gd", "<cmd>DiffviewOpen<cr>", { desc = "Diff working tree" })
map("n", "<leader>gm", "<cmd>ReviewBranch<cr>", { desc = "Review branch vs main" })
map("n", "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", { desc = "File history" })
map("n", "<leader>gH", "<cmd>DiffviewFileHistory<cr>", { desc = "Repo history" })
map("n", "<leader>gq", "<cmd>DiffviewClose<cr>", { desc = "Close diff view" })
map("n", "<leader>gs", fzf.git_status, { desc = "Changed files" })
map("n", "<leader>gc", fzf.git_commits, { desc = "Commits" })
map("n", "<leader>gg", "<cmd>LazyGit<cr>", { desc = "LazyGit" })
map("n", "<leader>gf", "<cmd>LazyGitFile<cr>", { desc = "LazyGit current file" })

-- Hunks and blame (in diff mode ]c [c also work)
map("n", "]h", function() gs.nav_hunk("next") end, { desc = "Next hunk" })
map("n", "[h", function() gs.nav_hunk("prev") end, { desc = "Previous hunk" })
map("n", "<leader>hs", gs.stage_hunk, { desc = "Stage/unstage hunk" })
map("n", "<leader>hr", gs.reset_hunk, { desc = "Reset hunk" })
map("x", "<leader>hs", function() gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, { desc = "Stage selection" })
map("x", "<leader>hr", function() gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, { desc = "Reset selection" })
map("n", "<leader>hS", gs.stage_buffer, { desc = "Stage buffer" })
map("n", "<leader>hR", gs.reset_buffer, { desc = "Reset buffer" })
map("n", "<leader>hp", gs.preview_hunk_inline, { desc = "Preview hunk" })
map({ "o", "x" }, "ih", gs.select_hunk, { desc = "Inside hunk" })
map("n", "<leader>gb", function() gs.blame_line({ full = true }) end, { desc = "Blame line" })
map("n", "<leader>gB", gs.blame, { desc = "Blame buffer" })
map("n", "<leader>gt", gs.toggle_current_line_blame, { desc = "Toggle inline blame" })

-- GitHub PRs
map("n", "<leader>gp", "<cmd>Octo pr list<cr>", { desc = "PR list" })
map("n", "<leader>gr", "<cmd>Octo review<cr>", { desc = "PR review start/resume" })
map("n", "<leader>go", "<cmd>Octo actions<cr>", { desc = "Octo actions" })

-- Claude Code
map("n", "<leader>ac", "<cmd>ClaudeCode<cr>", { desc = "Claude toggle" })
map("n", "<leader>af", "<cmd>ClaudeCodeFocus<cr>", { desc = "Claude focus" })
map("n", "<leader>ar", "<cmd>ClaudeCode --resume<cr>", { desc = "Claude resume" })
map("n", "<leader>aC", "<cmd>ClaudeCode --continue<cr>", { desc = "Claude continue" })
map("n", "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", { desc = "Claude add buffer" })
map("x", "<leader>as", "<cmd>ClaudeCodeSend<cr>", { desc = "Claude send selection" })
map("n", "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", { desc = "Claude accept diff" })
map("n", "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", { desc = "Claude deny diff" })
