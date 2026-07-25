-- Highlight, edit, and navigate code
return {
  'nvim-treesitter/nvim-treesitter',
  branch = 'main', -- master is frozen and breaks on nvim 0.12 (markdown injections)
  build = ':TSUpdate',
  lazy = false,
  config = function()
    local ts = require 'nvim-treesitter'

    ts.install {
      'bash',
      'c',
      'css',
      'dart',
      'diff',
      'git_config',
      'gitattributes',
      'gitcommit',
      'gitignore',
      'html',
      'java',
      'javascript',
      'json',
      'kotlin',
      'lua',
      'luadoc',
      'markdown',
      'markdown_inline',
      'python',
      'query',
      'requirements',
      'ruby',
      'sql',
      'tsx',
      'typescript',
      'vim',
      'vimdoc',
      'xml',
      'yaml',
    }

    local function start(buf, lang)
      vim.treesitter.start(buf, lang)
      -- Ruby depends on vim's regex highlighting system for indent rules
      if lang ~= 'ruby' then
        vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end
    end

    vim.api.nvim_create_autocmd('FileType', {
      group = vim.api.nvim_create_augroup('treesitter-start', { clear = true }),
      callback = function(args)
        local lang = vim.treesitter.language.get_lang(vim.bo[args.buf].filetype)
        if not lang then
          return
        end
        if not pcall(start, args.buf, lang) then
          -- Parser not installed yet: install it, then attach. Skip languages
          -- nvim-treesitter doesn't support (e.g. plugin UI filetypes), or the
          -- install warning forces a hit-enter prompt on every such buffer.
          if not vim.tbl_contains(ts.get_available(), lang) then
            return
          end
          ts.install(lang):await(function(err)
            if not err and vim.api.nvim_buf_is_valid(args.buf) then
              pcall(start, args.buf, lang)
            end
          end)
        end
      end,
    })
  end,
}
