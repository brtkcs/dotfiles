-- Treesitter (syntax highlighting + textobjects)
return {
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = {
      "nvim-treesitter/nvim-treesitter-textobjects",
    },
    config = function()
      require("nvim-treesitter").setup({
        ensure_installed = {
          "lua",
          "bash",
          "dockerfile",
          "markdown",
          "markdown_inline",
          "yaml",
          "toml",
          "json",
          "html",
          "css",
          "go",
          "gomod",
          "gosum",
          "rust",
          "sql",
          "gitcommit",
          "gitignore",
        },
        highlight = { enable = true },
        indent = { enable = true },
      })
    end,
  },

  -- Textobjects (separate since treesitter API changed)
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      -- Textobject keymaps
      local map = vim.keymap.set
      local ts_repeat_move = nil
      pcall(function()
        ts_repeat_move = require("nvim-treesitter.textobjects.repeatable_move")
      end)

      -- Select textobjects
      map({ "x", "o" }, "af", function()
        require("nvim-treesitter.textobjects.select").select_textobject("@function.outer", "textobjects")
      end, { desc = "Select outer function" })
      map({ "x", "o" }, "if", function()
        require("nvim-treesitter.textobjects.select").select_textobject("@function.inner", "textobjects")
      end, { desc = "Select inner function" })
      map({ "x", "o" }, "ac", function()
        require("nvim-treesitter.textobjects.select").select_textobject("@class.outer", "textobjects")
      end, { desc = "Select outer class" })
      map({ "x", "o" }, "ic", function()
        require("nvim-treesitter.textobjects.select").select_textobject("@class.inner", "textobjects")
      end, { desc = "Select inner class" })
    end,
  },
}
