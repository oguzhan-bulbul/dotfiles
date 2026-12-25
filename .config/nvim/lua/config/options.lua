-- Loaded before lazy.nvim starts. LazyVim defaults:
-- https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua

-- From init.lua; LazyVim's defaults (4 and "nosplit") would replace them.
vim.o.scrolloff = 10
vim.o.inccommand = "split"

-- TypeScript 7 has its own language server (`tsc --lsp`). vtsls needs tsserver.js, which TS 7 lacks.
vim.g.lazyvim_ts_lsp = "tsc"

-- Run Prettier only in projects that have a Prettier config.
vim.g.lazyvim_prettier_needs_config = true

-- Without a display, copy through the terminal (OSC 52). Many terminals refuse clipboard reads,
-- so `p` gives back the last copy made in this Neovim; paste from outside with the terminal's own
-- paste shortcut.
if vim.fn.has("linux") == 1 and not vim.env.DISPLAY and not vim.env.WAYLAND_DISPLAY then
  local osc52 = require("vim.ui.clipboard.osc52")
  local last = { {}, "v" }
  local function copy(reg)
    local send = osc52.copy(reg)
    return function(lines, regtype)
      last = { lines, regtype }
      send(lines, regtype)
    end
  end
  local function paste()
    return last
  end
  vim.g.clipboard = {
    name = "OSC 52 (copy only)",
    copy = { ["+"] = copy("+"), ["*"] = copy("*") },
    paste = { ["+"] = paste, ["*"] = paste },
  }
end
