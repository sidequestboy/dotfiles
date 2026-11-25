return {
  { 'lewis6991/satellite.nvim' },
  {
    'ixru/nvim-markdown',
    config = function()
      vim.cmd 'map <Plug> <Plug>Markdown_Fold'
    end,
  },
  {
    'iamcco/markdown-preview.nvim',
    ft = 'markdown',
    build = 'cd app && npm install',
    init = function()
      vim.g.mkdp_filetypes = { 'markdown' }
    end,
  },
  -- Git related plugins
  {
    'tpope/vim-fugitive',
    config = function()
      vim.keymap.set({ 'n' }, '<leader>G', '<cmd>Git | only<cr>', { silent = true, desc = 'fu[G]itive' })
    end,
  },

  -- Detect tabstop and shiftwidth automatically
  'tpope/vim-sleuth',

  -- Useful plugin to show you pending keybinds.
  { 'folke/which-key.nvim', opts = {} },
  {
    -- Adds git related signs to the gutter, as well as utilities for managing changes
    'lewis6991/gitsigns.nvim',
    opts = {
      -- See `:help gitsigns.txt`
      signs = {
        add = { text = '+' },
        change = { text = '~' },
        delete = { text = '_' },
        topdelete = { text = '‾' },
        changedelete = { text = '~' },
        untracked = { text = '│' },
      },
      on_attach = function(bufnr)
        local gitsigns = require 'gitsigns'
        vim.keymap.set('n', '[h', function()
          gitsigns.nav_hunk 'prev'
        end, { buffer = bufnr, desc = 'Go to previous hunk' })
        vim.keymap.set('n', ']h', function()
          gitsigns.nav_hunk 'next'
        end, { buffer = bufnr, desc = 'Go to next hunk' })
        vim.keymap.set('n', '<leader>gh', gitsigns.preview_hunk, { buffer = bufnr, desc = 'Preview [G]it [H]unk' })
      end,
    },
  },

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
