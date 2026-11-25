return {
  {
    -- Highlight, edit, and navigate code
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    dependencies = {
      { 'nvim-treesitter/nvim-treesitter-textobjects', branch = 'main' },
    },
    priority = 999,
    build = ':TSUpdate',
    config = function()
      require('nvim-treesitter').install {
        'astro',
        'c',
        'cpp',
        'css',
        'go',
        'graphql',
        'html',
        'javascript',
        'kdl',
        'lua',
        'nix',
        'php',
        'python',
        'rust',
        'scss',
        'svelte',
        'tsx',
        'typescript',
        'vim',
        'vimdoc',
        'vue',
      }

      -- Highlight every filetype that has a parser installed
      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('treesitter-highlight', { clear = true }),
        callback = function(args)
          local lang = vim.treesitter.language.get_lang(args.match)
          if lang and vim.treesitter.language.add(lang) then
            vim.treesitter.start(args.buf, lang)
          end
        end,
      })

      -- Node selection, built into neovim as `an` / `in`
      vim.keymap.set('n', '<c-space>', 'van', { remap = true, desc = 'Select node' })
      vim.keymap.set('x', '<c-space>', 'an', { remap = true, desc = 'Expand selection to parent node' })
      vim.keymap.set('x', '<M-space>', 'in', { remap = true, desc = 'Shrink selection to child node' })

      require('nvim-treesitter-textobjects').setup {
        select = {
          lookahead = true, -- Automatically jump forward to textobj, similar to targets.vim
        },
        move = {
          set_jumps = true, -- whether to set jumps in the jumplist
        },
      }

      local select = require 'nvim-treesitter-textobjects.select'
      local move = require 'nvim-treesitter-textobjects.move'
      local swap = require 'nvim-treesitter-textobjects.swap'

      -- You can use the capture groups defined in textobjects.scm
      for keys, capture in pairs {
        ['aa'] = '@parameter.outer',
        ['ia'] = '@parameter.inner',
        ['af'] = '@function.outer',
        ['if'] = '@function.inner',
        ['ac'] = '@class.outer',
        ['ic'] = '@class.inner',
      } do
        vim.keymap.set({ 'x', 'o' }, keys, function()
          select.select_textobject(capture, 'textobjects')
        end, { desc = 'Select ' .. capture })
      end

      for method, maps in pairs {
        goto_next_start = {
          [']m'] = '@function.outer',
          [']]'] = '@class.outer',
        },
        goto_next_end = {
          [']M'] = '@function.outer',
          [']['] = '@class.outer',
        },
        goto_previous_start = {
          ['[m'] = '@function.outer',
          ['[['] = '@class.outer',
        },
        goto_previous_end = {
          ['[M'] = '@function.outer',
          ['[]'] = '@class.outer',
        },
      } do
        for keys, capture in pairs(maps) do
          vim.keymap.set({ 'n', 'x', 'o' }, keys, function()
            move[method](capture, 'textobjects')
          end, { desc = method .. ' ' .. capture })
        end
      end

      vim.keymap.set('n', '<leader>a', function()
        swap.swap_next '@parameter.inner'
      end, { desc = 'Swap with next parameter' })
      vim.keymap.set('n', '<leader>A', function()
        swap.swap_previous '@parameter.inner'
      end, { desc = 'Swap with previous parameter' })
    end,
  },
  { 'windwp/nvim-ts-autotag', opts = {} },
}
