vim.pack.add({ "https://github.com/marko-cerovac/material.nvim" }, { confirm = false })
vim.o.background = "dark"
vim.g.material_style = "deep ocean"
-- material draws window dividers almost the same color as the background
require("material").setup({
  custom_highlights = { WinSeparator = { fg = "#464b5d" } },
})
vim.cmd.colorscheme("material")
