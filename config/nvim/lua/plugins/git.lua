return {
  {
    'tpope/vim-fugitive',
    config = function()
      vim.keymap.set({ 'n' }, '<leader>G', '<cmd>Git | only<cr>', { silent = true, desc = 'fu[G]itive' })
    end,
  },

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
}
