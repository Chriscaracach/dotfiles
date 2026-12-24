local o = vim.opt

-- UI
o.number = true
o.cursorline = true
o.signcolumn = "yes"
o.laststatus = 3
o.showtabline = 2
o.showmode = false
o.winborder = "rounded"
o.pumheight = 10
o.fillchars = { eob = " ", diff = "╱" }
o.shortmess:append("sI")
o.scrolloff = 8
o.sidescrolloff = 8

-- Editing
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.softtabstop = 2
o.smartindent = true
o.ignorecase = true
o.smartcase = true
o.clipboard = "unnamedplus"
o.confirm = true
o.splitright = true
o.splitbelow = true

-- Files
o.undofile = true
o.swapfile = false
o.updatetime = 250
o.timeoutlen = 400

-- Folding (treesitter takes over per buffer, see plugins/editor.lua)
o.foldmethod = "indent"
o.foldlevel = 99
o.foldlevelstart = 99
o.foldtext = ""

-- Diffs: better hunk alignment for review
o.diffopt:append({ "algorithm:histogram", "linematch:60" })

-- Completion: built-in autocomplete fed by LSP (omnifunc) + buffer words
o.autocomplete = true
o.complete = "o,.^5,w^5,b^5"
o.completeopt = "menuone,noselect,popup,fuzzy"

-- Command-line completion as you type
o.wildmode = "noselect:lastused,full"
o.wildoptions = "pum,fuzzy"
