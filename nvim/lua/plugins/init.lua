-- Plugins are managed by the built-in vim.pack (:h vim.pack)
-- Update: :lua vim.pack.update()    Lockfile: nvim-pack-lock.json

vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == "nvim-treesitter" and kind == "update" then
      if not ev.data.active then vim.cmd.packadd("nvim-treesitter") end
      vim.cmd("TSUpdate")
    end
  end,
})

local gh = function(repo) return "https://github.com/" .. repo end

vim.pack.add({
  gh("nvim-tree/nvim-web-devicons"),
  gh("nvim-lua/plenary.nvim"),
  { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
  gh("stevearc/conform.nvim"),
  gh("ibhagwan/fzf-lua"),
  gh("nvim-tree/nvim-tree.lua"),
  gh("windwp/nvim-autopairs"),
  gh("sphamba/smear-cursor.nvim"),
  gh("lewis6991/gitsigns.nvim"),
  gh("sindrets/diffview.nvim"),
  gh("pwntester/octo.nvim"),
  gh("coder/claudecode.nvim"),
  gh("neovim/nvim-lspconfig"),
  gh("mason-org/mason.nvim"),
}, { confirm = false })

require("plugins.editor")
require("plugins.git")
require("plugins.claude")
