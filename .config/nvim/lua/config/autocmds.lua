-- LazyVim defaults: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua

-- Format on save only where the project has a Prettier config, and never for Java: reformatting
-- upstream files would bury real changes in the diff. `<leader>cf` still formats on demand.
local prettier_files = {
  ".prettierrc",
  ".prettierrc.json",
  ".prettierrc.json5",
  ".prettierrc.yaml",
  ".prettierrc.yml",
  ".prettierrc.toml",
  ".prettierrc.js",
  ".prettierrc.cjs",
  ".prettierrc.mjs",
  ".prettierrc.ts",
  "prettier.config.js",
  "prettier.config.cjs",
  "prettier.config.mjs",
  "prettier.config.ts",
}

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user_autoformat", { clear = true }),
  callback = function(ev)
    if vim.bo[ev.buf].buftype ~= "" or ev.match == "lua" then
      return
    end
    if ev.match == "java" or not vim.fs.root(ev.buf, prettier_files) then
      vim.b[ev.buf].autoformat = false
    end
  end,
})
