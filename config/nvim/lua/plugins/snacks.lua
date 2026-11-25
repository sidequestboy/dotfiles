return {
  'folke/snacks.nvim',
  priority = 1000,
  lazy = false,
  opts = {
    bigfile = { enabled = true },
    quickfile = { enabled = true },
    explorer = { enabled = true },
    input = { enabled = true },
    notifier = { enabled = true },
    indent = {
      indent = { char = '┊' },
      scope = { char = '┊' },
      animate = { enabled = false },
    },
    picker = {
      sources = {
        explorer = {
          -- <C-f> is the explorer toggle, so it closes it instead of scrolling the preview
          win = {
            input = { keys = { ['<C-f>'] = { 'close', mode = { 'n', 'i' } } } },
            list = { keys = { ['<C-f>'] = 'close' } },
          },
        },
      },
      win = {
        input = {
          keys = {
            ['<C-c>'] = { 'cancel', mode = { 'n', 'i' } },
            -- keep the default insert-mode <C-u> (clear the prompt)
            ['<c-u>'] = false,
            ['<c-d>'] = false,
          },
        },
      },
    },
  },
  keys = {
    {
      '<C-f>',
      function()
        local explorer = Snacks.picker.get({ source = 'explorer' })[1]
        if explorer then
          explorer:close()
        else
          Snacks.explorer()
        end
      end,
      mode = { 'n', 'i', 'v' },
      desc = 'File explorer',
    },
    {
      '<leader>?',
      function()
        Snacks.picker.recent()
      end,
      desc = '[?] Find recently opened files',
    },
    {
      '<leader><space>',
      function()
        Snacks.picker.buffers()
      end,
      desc = '[ ] Find existing buffers',
    },
    {
      '<leader>/',
      function()
        Snacks.picker.lines()
      end,
      desc = '[/] Fuzzily search in current buffer',
    },
    {
      '<leader>gf',
      function()
        Snacks.picker.git_files()
      end,
      desc = 'Search [G]it [F]iles',
    },
    {
      '<leader>sf',
      function()
        Snacks.picker.files()
      end,
      desc = '[S]earch [F]iles',
    },
    {
      '<leader>sh',
      function()
        Snacks.picker.help()
      end,
      desc = '[S]earch [H]elp',
    },
    {
      '<leader>sw',
      function()
        Snacks.picker.grep_word()
      end,
      desc = '[S]earch current [W]ord',
    },
    {
      '<leader>sg',
      function()
        Snacks.picker.grep()
      end,
      desc = '[S]earch by [G]rep',
    },
    {
      '<leader>sd',
      function()
        Snacks.picker.diagnostics()
      end,
      desc = '[S]earch [D]iagnostics',
    },
  },
}
