-- Telescope (fuzzy finder)
return {
  {
    "nvim-telescope/telescope.nvim",
    branch = "0.1.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      {
        "nvim-telescope/telescope-fzf-native.nvim",
        build = "make",
      },
    },
    cmd = "Telescope",
    config = function()
      local telescope = require("telescope")

      telescope.setup({
        defaults = {
          borderchars = { "─", "│", "─", "│", "┌", "┐", "┘", "└" },
          prompt_prefix = "  ",
          selection_caret = " ❯ ",
          file_ignore_patterns = {
            "node_modules",
            ".git/",
            "target/",        -- Rust build dir
            "vendor/",        -- Go vendor dir
          },
          layout_config = {
            horizontal = {
              preview_width = 0.55,
            },
          },
        },
        pickers = {
          find_files = {
            hidden = true,
          },
        },
      })

      -- Load fzf extension for better performance
      pcall(telescope.load_extension, "fzf")
    end,
  },
}
