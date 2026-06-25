return {
  {
    "stevearc/conform.nvim",
    -- event = 'BufWritePre', -- uncomment for format on save
    opts = require "configs.conform",
  },

  -- These are some examples, uncomment them if you want to see them work!
  {
    "neovim/nvim-lspconfig",
    config = function()
      require "configs.lspconfig"
    end,
  },

  -- test new blink
  -- { import = "nvchad.blink.lazyspec" },

  {
    "nvim-telescope/telescope.nvim",
    opts = {
      defaults = {
        file_ignore_patterns = { "node_modules" },
      },
    },
  },

  {
    "nvim-tree/nvim-tree.lua",
    opts = {
      filters = {
        dotfiles = false,
        git_ignored = false,
      },
    },
  },

  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    opts = {},
  },

  {
    "kdheepak/lazygit.nvim",
    cmd = { "LazyGit", "LazyGitCurrentFile" },
    dependencies = "nvim-lua/plenary.nvim",
  },

  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "lua", "luadoc", "printf", "vim", "vimdoc",
        "typescript", "tsx", "javascript",
        "json", "html", "css", "scss",
        "markdown", "markdown_inline", "yaml", "bash", "sql", "toml",
      },
    },
  },

  {
    "sphamba/smear-cursor.nvim",
    event = "VeryLazy",
    opts = {
      -- Color (smear + sparks): cyan normally, green in insert mode
      cursor_color = "#00e5ff",
      cursor_color_insert_mode = "#00ff66",

      -- Snappy & subtle trail physics
      stiffness = 0.8,
      trailing_stiffness = 0.6,
      damping = 0.9,
      max_length = 12,

      -- Smoother blending via legacy computing block symbols
      legacy_computing_symbols_support = true,

      -- Particle sparks (target hidden until animation ends, per plugin guidance)
      particles_enabled = true,
      never_draw_over_target = true,

      -- Also smear in terminal mode
      smear_terminal_mode = true,
    },
  },
}
