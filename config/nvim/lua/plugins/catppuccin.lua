return {
  'catppuccin/nvim',
  name = 'catppuccin',
  priority = 1000,
  lazy = false,
  opts = {
    lsp_styles = {
      underlines = {
        errors = { 'undercurl' },
        hints = { 'undercurl' },
        warnings = { 'undercurl' },
        information = { 'undercurl' },
      },
    },
    transparent_background = true,
    auto_integrations = true,
  },
  config = function(_, opts)
    require('catppuccin').setup(opts)
    vim.cmd.colorscheme 'catppuccin-mocha'
    vim.api.nvim_set_hl(0, 'DiagnosticVirtualTextWarn', { italic = true, fg = '#f9e2af' })
    vim.api.nvim_set_hl(0, 'DiagnosticVirtualTextError', { italic = true, fg = '#f38ba8' })
    vim.api.nvim_set_hl(0, 'DiagnosticVirtualTextHint', { italic = true, fg = '#94e2d5' })
    vim.api.nvim_set_hl(0, 'DiagnosticVirtualTextInfo', { italic = true, fg = '#89dceb' })

    if vim.g.neovide then
      vim.api.nvim_set_hl(0, 'Normal', { bg = '#1e1e2e' })
    end
  end,
}
