return {
  -- <Tab> accepts the completion.
  { "saghen/blink.cmp", opts = { keymap = { preset = "super-tab" } } },

  -- Multi-cursor; <C-n> selects the word under the cursor, again adds the next occurrence.
  { "mg979/vim-visual-multi", branch = "master" },

  -- Take the indentation from the file.
  { "NMAC427/guess-indent.nvim", opts = {} },

  -- saiw) adds, sd' deletes, sr)' replaces surroundings.
  { "nvim-mini/mini.surround", event = "VeryLazy", opts = {} },

  { "neovim/nvim-lspconfig", opts = { servers = { marksman = {} } } },

  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "dart",
        "git_config",
        "gitattributes",
        "gitcommit",
        "gitignore",
        "kotlin",
        "ruby",
        "sql",
      },
    },
  },
}
