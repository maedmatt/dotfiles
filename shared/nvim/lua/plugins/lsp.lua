return {
  { "mason-org/mason.nvim", lazy = false, config = true },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    lazy = false,
    opts = {
      -- Standalone Rust/Go binaries only (Python LSP uses global ty + ruff).
      ensure_installed = { "texlab", "stylua", "shfmt" },
    },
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

      vim.lsp.enable({ "ty", "ruff", "texlab" })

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
