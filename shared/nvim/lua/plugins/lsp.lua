return {
  { "mason-org/mason.nvim", lazy = false, opts = { PATH = "append" } },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    lazy = false,
    opts = function()
      -- Standalone binaries and Node LSPs only (Python uses global uv ty + ruff).
      -- Skip tools already present on PATH (for example Arch/Homebrew clangd).
      local wanted = {
        "texlab",
        "stylua",
        "shfmt",
        "vtsls",
        "biome",
        "clangd",
        "clang-format",
        "lua-language-server",
        "bash-language-server",
      }
      local missing = vim.tbl_filter(function(tool)
        return vim.fn.executable(tool) == 0
      end, wanted)
      return { ensure_installed = missing }
    end,
  },

  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      -- Drop diagnostics for files that are not open in a buffer. texlab reports
      -- every file of the project, and Neovim 0.12 queues a BufRead autocmd per
      -- report for an unloaded buffer without removing the earlier ones, so
      -- opening such a file later ran thousands of callbacks. A file gets its
      -- diagnostics once it is opened.
      local publish = vim.lsp.handlers["textDocument/publishDiagnostics"]
      vim.lsp.handlers["textDocument/publishDiagnostics"] = function(err, result, ctx)
        if result and vim.fn.bufloaded(vim.uri_to_fname(result.uri)) == 0 then
          return
        end
        return publish(err, result, ctx)
      end

      vim.lsp.config("clangd", {
        cmd = { "clangd", "--background-index", "--clang-tidy" },
      })

      vim.lsp.enable({
        "ty",
        "ruff",
        "texlab",
        "vtsls",
        "biome",
        "clangd",
        "lua_ls",
        "bashls",
      })

      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
        callback = function(args)
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if client and client.name == "ruff" then
            -- Let ty own hover docs while ruff handles lint and code actions.
            client.server_capabilities.hoverProvider = false
          end

          local bufnr = args.buf
          local function map(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc, silent = true })
          end

          map("n", "K", vim.lsp.buf.hover, "Hover")
          map("n", "<C-k>", vim.lsp.buf.signature_help, "Signature Help")
          map("n", "gd", vim.lsp.buf.definition, "Definition")
          map("n", "gi", vim.lsp.buf.implementation, "Implementation")
          map("n", "gr", vim.lsp.buf.references, "References")
          map("n", "<leader>rn", vim.lsp.buf.rename, "Rename")
          map("n", "<leader>ca", vim.lsp.buf.code_action, "Code Action")
          map("n", "[d", function()
            vim.diagnostic.jump({ count = -1 })
            vim.cmd("normal! zz")
          end, "Prev Diagnostic")
          map("n", "]d", function()
            vim.diagnostic.jump({ count = 1 })
            vim.cmd("normal! zz")
          end, "Next Diagnostic")
        end,
      })

      -- virtual_text off: tiny-inline-diagnostic renders them instead
      vim.diagnostic.config({
        virtual_text = false,
        underline = true,
      })
    end,
  },
}
