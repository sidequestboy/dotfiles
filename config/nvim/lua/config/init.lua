vim.diagnostic.config {
  virtual_text = {
    prefix = '●',
    -- current_line = true,
    severity = {
      min = vim.diagnostic.severity.INFO,
    },
  },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = '󰅚',
      [vim.diagnostic.severity.WARN] = '󰀪',
      [vim.diagnostic.severity.INFO] = '󰋽',
      [vim.diagnostic.severity.HINT] = '󰌶',
    },
  },
  severity_sort = true,
}
