return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        -- Both run the project's own binary from node_modules, so mason must not install them.
        tsc = { mason = false },
        oxlint = {
          mason = false,
          -- Attach only in projects that configure oxlint.
          root_dir = function(bufnr, on_dir)
            local root = vim.fs.root(bufnr, { ".oxlintrc.json", ".oxlintrc.jsonc", "oxlint.config.ts" })
            if root then
              on_dir(root)
            end
          end,
        },
        cssls = {},
        -- Attaches only in projects with an ESLint config.
        eslint = {},
      },
    },
  },

  { "nvim-treesitter/nvim-treesitter", opts = { ensure_installed = { "css" } } },

  -- stylelint, from the project's node_modules and only where it is configured.
  {
    "mfussenegger/nvim-lint",
    opts = {
      linters_by_ft = { css = { "stylelint" } },
      linters = {
        stylelint = {
          condition = function(ctx)
            local root = vim.fs.root(ctx.filename, {
              "stylelint.config.mjs",
              "stylelint.config.js",
              "stylelint.config.cjs",
              ".stylelintrc.json",
              ".stylelintrc",
            })
            local bin = root and root .. "/node_modules/.bin/stylelint"
            if not bin or vim.fn.executable(bin) == 0 then
              return false
            end
            local linter = require("lint").linters.stylelint
            linter.cmd, linter.cwd = bin, root
            return true
          end,
        },
      },
    },
  },

  {
    "nvim-neotest/neotest",
    dependencies = { "marilari88/neotest-vitest" },
    opts = {
      adapters = {
        ["neotest-vitest"] = {
          -- *.spec.ts files under e2e/ belong to Playwright.
          is_test_file = function(path)
            return path:match("%.test%.[jt]sx?$") ~= nil
          end,
          filter_dir = function(name)
            return not vim.list_contains({ "node_modules", "dist", "dist-e2e", "e2e" }, name)
          end,
        },
      },
    },
  },

  -- LazyVim's "Launch file" needs tsx or ts-node; Node runs TypeScript by itself.
  {
    "mfussenegger/nvim-dap",
    opts = function()
      local dap = require("dap")
      local skip = { "<node_internals>/**", "**/node_modules/**" }
      for _, ft in ipairs({ "typescript", "javascript", "typescriptreact", "javascriptreact" }) do
        dap.configurations[ft] = {
          {
            type = "pwa-node",
            request = "launch",
            name = "Node: current file",
            program = "${file}",
            cwd = "${workspaceFolder}",
            skipFiles = skip,
          },
          {
            type = "pwa-node",
            request = "attach",
            name = "Node: attach to process",
            processId = require("dap.utils").pick_process,
            cwd = "${workspaceFolder}",
            skipFiles = skip,
          },
          {
            -- Start Chrome with --remote-debugging-port=9222 and open the Vite page in it.
            type = "pwa-chrome",
            request = "attach",
            name = "Chrome: attach to Vite (port 9222)",
            port = 9222,
            urlFilter = "http://localhost:5173/*",
            webRoot = "${workspaceFolder}",
            skipFiles = skip,
          },
        }
      end
    end,
  },
}
