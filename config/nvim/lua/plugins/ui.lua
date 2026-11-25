return {
  { 'lewis6991/satellite.nvim' },

  -- Useful plugin to show you pending keybinds.
  { 'folke/which-key.nvim', opts = {} },

  {
    -- Set lualine as statusline
    'nvim-lualine/lualine.nvim',
    priority = 999,
    -- See `:help lualine.txt`
    opts = {
      options = {
        icons_enabled = true,
        theme = 'catppuccin',
        component_separators = '|',
        section_separators = '',
      },
      extensions = {
        'fugitive',
        'nvim-tree',
        'quickfix',
        'toggleterm',
        'man',
        'lazy',
      },
      sections = {
        lualine_b = {
          'branch',
          'diff',
          { 'diagnostics', sources = { 'nvim_diagnostic' } },
        },
      },
    },
    config = function(_, opts)
      vim.opt.showmode = false
      require('lualine').setup(opts)
    end,
  },
}
