local M = {}

function M.setup()
  require("mason").setup()
  require("mason-lspconfig").setup({
    ensure_installed = { "ts_ls", "html", "cssls", "jsonls", "lua_ls", "eslint", "ruby_lsp" },
  })

  local capabilities = require("cmp_nvim_lsp").default_capabilities()

  vim.lsp.config('*', { capabilities = capabilities })

  vim.lsp.config('eslint', {
    on_attach = function(_, bufnr)
      vim.api.nvim_create_autocmd("BufWritePre", {
        buffer = bufnr,
        command = "EslintFixAll",
      })
    end,
  })

  vim.lsp.config('ruby_lsp', {
    on_attach = function(_, bufnr)
      vim.api.nvim_create_autocmd("BufWritePre", {
        buffer = bufnr,
        callback = function()
          vim.lsp.buf.format({ bufnr = bufnr, timeout_ms = 5000 })
        end,
      })
    end,
  })

  vim.lsp.enable({ 'ts_ls', 'html', 'cssls', 'jsonls', 'lua_ls', 'eslint', 'ruby_lsp' })

  vim.keymap.set('n', '[d', function() vim.diagnostic.jump({ count = -1 }) end, { silent = true })
  vim.keymap.set('n', ']d', function() vim.diagnostic.jump({ count = 1 }) end, { silent = true })
end

return M
