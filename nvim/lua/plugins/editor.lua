-- Treesitter: parsers + highlight/fold/indent per buffer
require("nvim-treesitter").install({
  "bash", "css", "diff", "git_config", "git_rebase", "gitcommit", "html",
  "javascript", "jsdoc", "json", "lua", "luadoc", "markdown", "markdown_inline",
  "python", "query", "regex", "scss", "sql", "toml", "tsx", "typescript",
  "vim", "vimdoc", "yaml",
})

vim.api.nvim_create_autocmd("FileType", {
  callback = function(ev)
    if not pcall(vim.treesitter.start, ev.buf) then return end
    vim.wo.foldmethod = "expr"
    vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
    vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end,
})

local prettier = { "prettier" }
require("conform").setup({
  formatters_by_ft = {
    lua = { "stylua" },
    python = { "ruff_organize_imports", "ruff_format" },
    javascript = prettier,
    javascriptreact = prettier,
    typescript = prettier,
    typescriptreact = prettier,
    json = prettier,
    jsonc = prettier,
    css = prettier,
    scss = prettier,
    html = prettier,
    markdown = prettier,
    yaml = prettier,
  },
  format_on_save = { timeout_ms = 3000, lsp_format = "fallback" },
})

require("fzf-lua").setup({
  files = { cwd_prompt = false },
  grep = { hidden = true },
})
require("fzf-lua").register_ui_select()

require("nvim-tree").setup({
  view = { width = 32 },
  renderer = { group_empty = true },
  update_focused_file = { enable = true },
  filters = { dotfiles = false, git_ignored = false },
})

require("nvim-autopairs").setup()

require("smear_cursor").setup({
  cursor_color = "#00e5ff",
  cursor_color_insert_mode = "#00ff66",
  stiffness = 0.8,
  trailing_stiffness = 0.6,
  damping = 0.9,
  max_length = 12,
  legacy_computing_symbols_support = true,
  particles_enabled = true,
  never_draw_over_target = true,
  smear_terminal_mode = true,
})
