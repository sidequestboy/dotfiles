return {
  dir = vim.fn.expand '~/my/code/nvim-plugins/css-runtime.nvim',
  dependencies = { 'brenoprata10/nvim-highlight-colors' },
  ft = { 'typescriptreact', 'javascriptreact' },
  cmd = { 'CssRuntimeImport', 'CssRuntimeInfo', 'CssRuntimeReset' },
  main = 'css-runtime',
  opts = {},
}
