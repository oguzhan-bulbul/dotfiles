-- The keys of .ideavimrc and of the VS Code block in init.lua, for plugins that LazyVim maps
-- itself. They have to be changed here: lazy.nvim sets a plugin's keys again when it loads.
--
-- LazyVim groups that gave way: debug `<leader>d` -> `<leader>i` (`<leader>d` cuts), sessions
-- `<leader>q` -> `<leader>Q` (`<leader>q` closes the buffer), flash `s` -> `<leader>j` (`s` surrounds).

---@param from string
---@param to string
local function move(from, to)
  return function(_, keys)
    return vim.tbl_map(function(key)
      key = vim.deepcopy(key)
      if key[1]:sub(1, #from) == from then
        key[1] = to .. key[1]:sub(#from + 1)
      end
      return key
    end, keys)
  end
end

local function classes()
  Snacks.picker.lsp_workspace_symbols({ filter = { default = { "Class", "Interface", "Enum", "Struct" } } })
end

return {
  { "mfussenegger/nvim-dap", keys = move("<leader>d", "<leader>i") },
  { "rcarriga/nvim-dap-ui", keys = move("<leader>d", "<leader>i") },
  { "folke/persistence.nvim", keys = move("<leader>q", "<leader>Q") },

  {
    "folke/flash.nvim",
    keys = {
      { "s", mode = { "n", "x", "o" }, false },
      -- stylua: ignore
      { "<leader>j", mode = { "n", "x" }, function() require("flash").jump() end, desc = "Jump (Flash)" },
    },
  },

  -- `<leader>cs` stops the debugger.
  { "folke/trouble.nvim", keys = { { "<leader>cs", false } } },

  {
    "folke/snacks.nvim",
    -- stylua: ignore
    keys = {
      { "<leader>dps", false },
      { "<leader>/", function() Snacks.picker.lines() end, desc = "Search in Buffer" },
      { "<leader>fa", function() Snacks.picker.commands() end, desc = "Find Actions (Commands)" },
      { "<leader>fc", classes, desc = "Find Classes" },
      { "<leader>fg", LazyVim.pick("grep"), desc = "Grep (Root Dir)" },
      { "<leader>fs", function() Snacks.picker.lsp_workspace_symbols() end, desc = "Find Symbols" },
      { "<leader>fw", LazyVim.pick("grep_word"), desc = "Grep Word", mode = { "n", "x" } },
    },
    opts = { picker = { sources = { files = { hidden = true } } } },
  },

  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        ["*"] = {
          -- stylua: ignore
          keys = {
            { "<leader>cr", false }, -- runs the test at the cursor
            { "<leader>cR", false }, -- runs the tests of the file
            { "gi", function() Snacks.picker.lsp_implementations() end, desc = "Goto Implementation", has = "implementation" },
            { "<leader>rn", vim.lsp.buf.rename, desc = "Rename", has = "rename" },
            { "<leader>rN", function() Snacks.rename.rename_file() end, desc = "Rename File" },
            { "<leader>ro", LazyVim.lsp.action["source.organizeImports"], desc = "Organize Imports", has = "codeAction" },
            { "<leader>rr", function() vim.lsp.buf.code_action({ context = { only = { "refactor" }, diagnostics = {} } }) end, desc = "Refactor", mode = { "n", "x" }, has = "codeAction" },
            { "<leader>cg", LazyVim.lsp.action.source, desc = "Source Action (Generate)", has = "codeAction" },
          },
        },
      },
    },
  },

  {
    "lewis6991/gitsigns.nvim",
    opts = function(_, opts)
      local attach = opts.on_attach
      opts.on_attach = function(buf)
        if attach then
          attach(buf)
        end
        local gs = require("gitsigns")
        local function map(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
        end
        map({ "n", "x" }, "<leader>hs", ":Gitsigns stage_hunk<CR>", "Stage Hunk (toggle)")
        map({ "n", "x" }, "<leader>hr", ":Gitsigns reset_hunk<CR>", "Reset Hunk")
        map("n", "<leader>hS", gs.stage_buffer, "Stage Buffer")
        map("n", "<leader>hR", gs.reset_buffer, "Reset Buffer")
        map("n", "<leader>hp", gs.preview_hunk, "Preview Hunk")
        map("n", "<leader>hb", gs.blame_line, "Blame Line")
        map("n", "<leader>hd", gs.diffthis, "Diff against Index")
        map("n", "<leader>hD", function()
          gs.diffthis("@")
        end, "Diff against Last Commit")
        map("n", "<leader>tb", gs.toggle_current_line_blame, "Toggle Line Blame")
        map("n", "<leader>tD", gs.preview_hunk_inline, "Show Deleted Inline")
      end
    end,
  },

  {
    "folke/which-key.nvim",
    opts = {
      delay = 0,
      spec = {
        { "<leader>d", group = "", desc = "Cut (delete into register)" },
        { "<leader>h", group = "git hunk", mode = { "n", "x" } },
        { "<leader>i", group = "debug (inspect)", mode = { "n", "x" } },
        { "<leader>o", group = "open" },
        { "<leader>q", group = "", desc = "Close Buffer" },
        { "<leader>Q", group = "quit/session" },
        { "<leader>r", group = "refactor", mode = { "n", "x" } },
      },
    },
  },
}
