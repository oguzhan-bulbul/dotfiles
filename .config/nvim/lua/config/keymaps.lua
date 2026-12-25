-- Loaded after LazyVim's own keymaps:
-- https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- The keys here match .ideavimrc and the VS Code block in init.lua. Those of plugins are in
-- lua/plugins/keymaps.lua; the ones shared with VS Code (d, c, x, p) are in init.lua.
local map = vim.keymap.set

-- `<leader>d` cuts and `<leader>q` closes: nothing longer may start with them, or they would wait.
for _, lhs in ipairs({ "<leader>dpp", "<leader>dph", "<leader>qq" }) do
  pcall(vim.keymap.del, "n", lhs)
end

map("n", "<leader>q", function()
  Snacks.bufdelete()
end, { desc = "Close Buffer" })
map("n", "<leader>Qq", "<cmd>qa<cr>", { desc = "Quit All" })

-- Windows (`<leader>uZ` zooms)
map("n", "<leader>wv", "<C-w>v", { desc = "Split Vertically" })
map("n", "<leader>ws", "<C-w>s", { desc = "Split Horizontally" })
map("n", "<leader>wu", "<C-w>o", { desc = "Unsplit (close others)" })
map("n", "<leader>wm", "<C-w>x", { desc = "Swap with Other Split" })

map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")

-- Files
local function copy_path(modifier)
  return function()
    local path = vim.fn.expand(modifier)
    vim.fn.setreg("+", path)
    vim.notify("Copied " .. path)
  end
end
map("n", "<leader>fy", copy_path("%:p"), { desc = "Copy Full Path" })
map("n", "<leader>fY", copy_path("%:."), { desc = "Copy Relative Path" })
map("n", "<leader>fo", function()
  vim.ui.open(vim.fn.expand("%:p:h"))
end, { desc = "Open Folder in System" })

-- Run and debug. `<leader>t*` holds the test runner of the language: neotest, or jdtls for Java,
-- whose runner always goes through the debugger.
map("n", "<leader>cr", "<leader>tr", { remap = true, desc = "Run Test at Cursor" })
map("n", "<leader>cR", "<leader>tt", { remap = true, desc = "Run Tests of File" })
map("n", "<leader>cd", function()
  return vim.bo.filetype == "java" and "<leader>tr" or "<leader>td"
end, { remap = true, expr = true, desc = "Debug Test at Cursor" })
map("n", "<leader>cD", function()
  require("dap").continue()
end, { desc = "Debug / Continue" })
map("n", "<leader>cs", function()
  require("dap").terminate()
end, { desc = "Stop Debugger" })

-- Tool windows
map("n", "<leader>ot", function()
  Snacks.terminal.toggle(nil, { cwd = LazyVim.root() })
end, { desc = "Terminal" })
map("n", "<leader>od", function()
  require("dapui").toggle()
end, { desc = "Debug" })
map("n", "<leader>og", function()
  Snacks.lazygit({ cwd = LazyVim.root.git() })
end, { desc = "Git (lazygit)" })

Snacks.toggle.inlay_hints():map("<leader>th")
