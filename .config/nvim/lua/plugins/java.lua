-- A jdtls installed by hand wins over Mason's. Needed on Linux since December 2026: the build that
-- Mason's registry names is gone from the Eclipse server, so the official milestone sits in
-- ~/.local/opt/jdtls-<version>, linked as ~/.local/bin/jdtls. Delete the link to go back to Mason.
local own_jdtls = vim.uv.fs_realpath(vim.fn.expand("~/.local/bin/jdtls"))

return {
  { "neovim/nvim-lspconfig", opts = { servers = { jdtls = { mason = own_jdtls == nil }, lemminx = {} } } },

  {
    "mfussenegger/nvim-jdtls",
    opts = function(_, opts)
      if own_jdtls then
        local home = vim.fs.dirname(vim.fs.dirname(own_jdtls))
        opts.cmd = { own_jdtls, "--jvm-arg=-javaagent:" .. home .. "/lombok.jar" }
      end

      -- A reactor of thousands of files does not fit in the default heap.
      vim.list_extend(opts.cmd, { "--jvm-arg=-Xmx4g", "--jvm-arg=-XX:+UseStringDeduplication" })

      -- The default is the directory name alone; two worktrees must not share an index.
      opts.project_name = function(root)
        return root and (vim.fs.basename(root) .. "-" .. vim.fn.sha256(root):sub(1, 8))
      end

      -- The scan for main classes is slow in a large project. `<leader>dc` finds them on demand.
      opts.dap_main = false

      opts.settings = vim.tbl_deep_extend("force", opts.settings or {}, {
        java = {
          configuration = {
            updateBuildConfiguration = "interactive",
            maven = { lifecycleMappings = vim.fn.stdpath("config") .. "/java/lifecycle-mapping.xml" },
          },
          settings = { url = vim.fn.stdpath("config") .. "/java/jdt.prefs" },
          eclipse = { downloadSources = true },
          maven = { downloadSources = true },
          inlayHints = { parameterNames = { enabled = "literals" } },
          signatureHelp = { enabled = true },
          -- Never collapse imports into a wildcard.
          sources = { organizeImports = { starThreshold = 9999, staticStarThreshold = 9999 } },
        },
      })

      -- Same keys as .ideavimrc.
      opts.on_attach = function(args)
        local jdtls = require("jdtls")
        local function map(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = args.buf, desc = desc })
        end
        -- These would delay `<leader>cg`; `gs` and `<leader>gt` replace them.
        for _, lhs in ipairs({ "<leader>cgs", "<leader>cgS" }) do
          pcall(vim.keymap.del, "n", lhs, { buffer = args.buf })
        end
        map("n", "gs", jdtls.super_implementation, "Goto Super")
        map("n", "<leader>gt", function()
          require("jdtls.tests").goto_subjects()
        end, "Goto Test / Subject")
        map("n", "<leader>ro", jdtls.organize_imports, "Organize Imports")
        map("n", "<leader>rv", jdtls.extract_variable_all, "Extract Variable")
        map("x", "<leader>rv", "<Esc><Cmd>lua require('jdtls').extract_variable_all(true)<CR>", "Extract Variable")
        map("x", "<leader>rm", "<Esc><Cmd>lua require('jdtls').extract_method(true)<CR>", "Extract Method")
      end
    end,
  },

  -- `<leader>cf` runs google-java-format, but only on files indented by 2. Its style is fixed, and
  -- a project with 4 spaces (.editorconfig) is formatted by jdtls instead.
  { "mason-org/mason.nvim", opts = { ensure_installed = { "google-java-format" } } },
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = { java = { "google-java-format" } },
      formatters = {
        ["google-java-format"] = {
          condition = function(_, ctx)
            return vim.bo[ctx.buf].shiftwidth == 2
          end,
        },
      },
    },
  },
}
