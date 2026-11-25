local prettier = { 'prettierd', 'prettier', stop_after_first = true }

return {
  'stevearc/conform.nvim',
  event = 'BufWritePre',
  cmd = { 'ConformInfo', 'AutoFormatEnable', 'AutoFormatDisable', 'AutoFormatToggle' },
  keys = {
    {
      '<leader>=',
      function()
        require('conform').format()
      end,
      desc = 'Format buffer',
    },
  },
  opts = {
    formatters_by_ft = {
      javascript = prettier,
      javascriptreact = prettier,
      typescript = prettier,
      typescriptreact = prettier,
      css = prettier,
      scss = prettier,
      html = prettier,
      json = prettier,
      lua = { 'stylua' },
    },
    -- Filetypes without a formatter above are formatted by their language server
    default_format_opts = { lsp_format = 'fallback' },
    format_on_save = function(bufnr)
      if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
        return
      end
      return { timeout_ms = 1000 }
    end,
  },
  config = function(_, opts)
    require('conform').setup(opts)

    vim.api.nvim_create_user_command('AutoFormatEnable', function()
      vim.g.disable_autoformat = false
      print 'Auto format enabled.'
    end, {})
    vim.api.nvim_create_user_command('AutoFormatDisable', function()
      vim.g.disable_autoformat = true
      print 'Auto format disabled.'
    end, {})
    vim.api.nvim_create_user_command('AutoFormatToggle', function()
      if vim.g.disable_autoformat then
        vim.cmd 'AutoFormatEnable'
      else
        vim.cmd 'AutoFormatDisable'
      end
    end, {})
  end,
}
