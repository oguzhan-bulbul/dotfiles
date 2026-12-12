-- Set <space> as the leader key
-- See `:help mapleader`
--  NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Set to true if you have a Nerd Font installed and selected in the terminal
vim.g.have_nerd_font = true

-- [[ Setting options ]]
-- See `:help vim.o` and `:help option-list`

-- Line numbers: absolute for current line, relative for the rest
vim.o.number = true
vim.o.relativenumber = true

-- Enable mouse mode, can be useful for resizing splits for example!
vim.o.mouse = 'a'

-- Don't show the mode, since it's already in the status line
vim.o.showmode = false

-- Sync clipboard between OS and Neovim.
--  Scheduled after `UiEnter` because it can increase startup-time.
vim.schedule(function()
  vim.o.clipboard = 'unnamedplus'
end)

-- Enable break indent
vim.o.breakindent = true

-- Use 2-space indentation by default
vim.o.tabstop = 2
vim.o.softtabstop = 2
vim.o.shiftwidth = 2
vim.o.expandtab = true

-- Save undo history
vim.o.undofile = true

-- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
vim.o.ignorecase = true
vim.o.smartcase = true

-- Keep signcolumn on by default
vim.o.signcolumn = 'yes'

-- Decrease update time
vim.o.updatetime = 250

-- Decrease mapped sequence wait time
vim.o.timeoutlen = 300

-- Configure how new splits should be opened
vim.o.splitright = true
vim.o.splitbelow = true

-- Display certain whitespace characters (see `:help 'listchars'`)
vim.o.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

-- Preview substitutions live, as you type!
vim.o.inccommand = 'split'

-- Show which line your cursor is on
vim.o.cursorline = true

-- Minimal number of screen lines to keep above and below the cursor.
vim.o.scrolloff = 10

-- Raise a dialog instead of failing on unsaved changes (e.g. `:q`)
vim.o.confirm = true

-- [[ Basic Keymaps ]]

-- Clear highlights on search when pressing <Esc> in normal mode
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Diagnostic keymaps
vim.keymap.set('n', '<leader>xq', vim.diagnostic.setloclist, { desc = 'Open diagnostic quickfix list' })

-- Exit terminal mode with <Esc><Esc> (default is <C-\><C-n>)
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- Use CTRL+<hjkl> to switch between windows (see `:help wincmd`)
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

-- Delete/change go to the black hole register so they never clobber the
-- last yank (or the system clipboard via unnamedplus); <leader>d cuts
vim.keymap.set({ 'n', 'x' }, 'd', '"_d', { desc = 'Delete without yanking' })
vim.keymap.set({ 'n', 'x' }, 'D', '"_D', { desc = 'Delete to EOL without yanking' })
vim.keymap.set({ 'n', 'x' }, 'c', '"_c', { desc = 'Change without yanking' })
vim.keymap.set({ 'n', 'x' }, 'C', '"_C', { desc = 'Change to EOL without yanking' })
vim.keymap.set({ 'n', 'x' }, 'x', '"_x', { desc = 'Delete char without yanking' })
vim.keymap.set({ 'n', 'x' }, '<leader>d', 'd', { desc = 'Cut (delete into register)' })
vim.keymap.set({ 'n', 'x' }, '<leader>D', 'D', { desc = 'Cut to EOL' })
vim.keymap.set('x', 'p', 'P', { desc = 'Paste over selection without yanking it' })

-- [[ Basic Autocommands ]]

-- Highlight when yanking (copying) text
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    vim.hl.on_yank()
  end,
})

-- ==========================================
-- VS Code Specific Integration
-- ==========================================
if vim.g.vscode then
  local vscode = require 'vscode'

  local function map(mode, key, command)
    vim.keymap.set(mode, key, function()
      vscode.action(command)
    end)
  end

  -- LSP-like navigation
  map('n', 'gd', 'editor.action.revealDefinition')
  map('n', 'gi', 'editor.action.goToImplementation')
  map('n', 'gr', 'editor.action.goToReferences')
  map('n', 'gy', 'editor.action.goToTypeDefinition')
  map('n', 'K', 'editor.action.showHover')
  map('n', ']d', 'editor.action.marker.next')
  map('n', '[d', 'editor.action.marker.prev')

  -- File navigation
  map('n', '<leader>ff', 'workbench.action.quickOpen')
  map('n', '<leader>fg', 'workbench.action.findInFiles')
  map('n', '<leader>fc', 'workbench.action.showAllSymbols')
  map('n', '<leader>fr', 'workbench.action.openRecent')
  map('n', '<leader>fs', 'workbench.action.gotoSymbol')
  map('n', '<leader>fa', 'workbench.action.showCommands')
  map('n', '<leader><leader>', 'workbench.action.quickOpen')
  map('n', '<leader>fy', 'copyRelativeFilePath')
  map('n', '<leader>fY', 'copyFilePath')
  map('n', '<leader>fo', 'revealFileInOS')
  map('n', '<leader>fb', 'workbench.action.showAllEditorsByMostRecentlyUsed')
  vim.keymap.set('n', '<leader>fw', function()
    vscode.action('workbench.action.findInFiles', { args = { query = vim.fn.expand '<cword>' } })
  end)

  -- Refactoring
  map('n', '<leader>rn', 'editor.action.rename')
  map('n', '<leader>rr', 'editor.action.refactor')
  map('n', '<leader>ro', 'editor.action.organizeImports')
  -- NOTE: <leader>rm, rv, rf, rs have no direct VS Code commands
  -- Use <leader>rr (refactor menu) to access extract method, variable, field, etc.

  -- Window management
  map('n', '<leader>wv', 'workbench.action.splitEditorRight')
  map('n', '<leader>ws', 'workbench.action.splitEditorDown')
  map('n', '<leader>wu', 'workbench.action.joinAllGroups')
  map('n', '<leader>wm', 'workbench.action.moveEditorToNextGroup')
  map('n', '<leader>q', 'workbench.action.closeActiveEditor')

  -- Actions / Code
  map('n', '<leader>ca', 'editor.action.quickFix')
  map('n', '<leader>cf', 'editor.action.formatDocument')
  map('n', '<leader>cg', 'editor.action.sourceAction')
  map('n', '<leader>cs', 'workbench.action.debug.stop')
  map('n', '<leader>cr', 'testing.runAtCursor')
  map('n', '<leader>cR', 'workbench.action.debug.run')
  map('n', '<leader>cd', 'testing.debugAtCursor')
  map('n', '<leader>cD', 'workbench.action.debug.start')

  -- General utility
  map('n', '<leader>e', 'workbench.view.explorer')
  vim.keymap.set('v', '<', '<gv')
  vim.keymap.set('v', '>', '>gv')
  vim.keymap.set('n', '<C-d>', '<C-d>zz')
  vim.keymap.set('n', '<C-u>', '<C-u>zz')
  map('n', '<leader>df', 'workbench.action.toggleFullScreen')
  map('n', '<C-n>', 'editor.action.addSelectionToNextFindMatch')
  map('v', '<C-n>', 'editor.action.addSelectionToNextFindMatch')

  -- Open tool windows
  map('n', '<leader>ot', 'workbench.action.terminal.toggleTerminal')
  map('n', '<leader>oc', 'workbench.action.chat.open')
  map('n', '<leader>od', 'workbench.view.debug')
  map('n', '<leader>og', 'workbench.view.scm')
  map('n', '<leader>ob', 'workbench.action.output.toggleOutput')
  map('n', '<leader>mp', 'markdown.showPreview')
  -- Hide panels
  map('n', '<leader>hp', 'workbench.action.closeSidebar') -- hide primary sidebar
  map('n', '<leader>hs', 'workbench.action.closeAuxiliaryBar') -- hide secondary sidebar
  map('n', '<leader>hb', 'workbench.action.closePanel') -- hide bottom panel
  vim.keymap.set('n', '<leader>ha', function() -- hide all
    vscode.action 'workbench.action.closeSidebar'
    vscode.action 'workbench.action.closeAuxiliaryBar'
    vscode.action 'workbench.action.closePanel'
  end)
  -- IMPORTANT: Stop executing the rest of the file.
  -- This prevents Lazy, Telescope, and Mason from loading inside VS Code.
  return
end

-- [[ Native-only keymaps: IdeaVim/VS Code parity ]]
-- (VS Code block above defines its own versions and returns early)

-- Window management, same as <leader>w* in .ideavimrc
vim.keymap.set('n', '<leader>wv', '<C-w>v', { desc = 'Split [W]indow [V]ertically' })
vim.keymap.set('n', '<leader>ws', '<C-w>s', { desc = 'Split [W]indow horizontally' })
vim.keymap.set('n', '<leader>wu', '<C-w>o', { desc = '[W]indow [U]nsplit (close others)' })
vim.keymap.set('n', '<leader>wm', '<C-w>x', { desc = '[W]indow [M]ove (swap with other split)' })

-- Close current buffer, same as CloseContent in the IDEs
vim.keymap.set('n', '<leader>q', '<cmd>bdelete<CR>', { desc = 'Close buffer' })

-- Toggle a bottom terminal split, same as <leader>ot in .ideavimrc
local term_buf = nil
vim.keymap.set('n', '<leader>ot', function()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.bo[vim.api.nvim_win_get_buf(win)].buftype == 'terminal' then
      vim.api.nvim_win_close(win, false)
      return
    end
  end
  vim.cmd 'botright 15split'
  if term_buf and vim.api.nvim_buf_is_valid(term_buf) then
    vim.api.nvim_win_set_buf(0, term_buf)
  else
    vim.cmd 'terminal'
    term_buf = vim.api.nvim_get_current_buf()
  end
  vim.cmd 'startinsert'
end, { desc = '[O]pen [T]erminal (toggle)' })

-- [[ Install `lazy.nvim` plugin manager ]]
--    See `:help lazy.nvim.txt` or https://github.com/folke/lazy.nvim for more info
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
  local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
  if vim.v.shell_error ~= 0 then
    error('Error cloning lazy.nvim:\n' .. out)
  end
end

---@type vim.Option
local rtp = vim.opt.rtp
rtp:prepend(lazypath)

-- [[ Configure and install plugins ]]
--  Check plugin status with :Lazy, update with :Lazy update
--  Every file in lua/plugins/ returns a plugin spec; lazy.nvim loads them all
require('lazy').setup {
  { import = 'plugins' },
}

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
