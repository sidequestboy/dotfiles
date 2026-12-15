-- [[ Highlight on yank ]]
-- See `:help vim.hl.on_yank()`
local highlight_group = vim.api.nvim_create_augroup('YankHighlight', { clear = true })
vim.api.nvim_create_autocmd('TextYankPost', {
  callback = function()
    vim.hl.on_yank()
  end,
  group = highlight_group,
  pattern = '*',
})

-- quit with 'q' in help pages, quickfix, fugitive
local quit_group = vim.api.nvim_create_augroup('EasyQuit', { clear = true })
vim.api.nvim_create_autocmd('FileType', {
  callback = function(args)
    vim.keymap.set({ 'n', 'v' }, 'q', function()
      vim.api.nvim_buf_delete(0, {})
    end, { buffer = args.buf })
  end,
  pattern = { 'help', 'qf', 'fugitive' },
  group = quit_group,
})

local session_group = vim.api.nvim_create_augroup('Session', { clear = true })
vim.api.nvim_create_autocmd({ 'VimEnter' }, {
  callback = function()
    if vim.fn.argc() == 0 then
      local ok, persistence = pcall(require, 'persistence')
      if ok then
        persistence.load()
      end
    end
  end,
  nested = true,
  group = session_group,
})

local auto_normal_group = vim.api.nvim_create_augroup('NormalGroup', { clear = true })
vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWinEnter' }, {
  callback = function()
    if vim.bo.filetype == 'help' or vim.bo.filetype == 'fugitive' then
      vim.cmd 'stopinsert'
    end
  end,
  group = auto_normal_group,
})

-- enter insert mode by default for terminals and gitcommit
local insert_group = vim.api.nvim_create_augroup('AutoInsert', { clear = true })
vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWinEnter' }, {
  callback = function()
    if vim.bo.filetype == 'toggleterm' and vim.api.nvim_get_mode().mode == 'nt' or vim.bo.filetype == 'gitcommit' then
      vim.cmd 'startinsert'
    end
  end,
  group = insert_group,
})

local save_normalmode_group = vim.api.nvim_create_augroup('SaveNormalMode', { clear = true })
vim.api.nvim_create_autocmd({ 'InsertLeave', 'TextChanged' }, {
  callback = function()
    vim.cmd 'write'
  end,
  pattern = { '*.md', '*.markdown' },
  group = save_normalmode_group,
})

local classname_group = vim.api.nvim_create_augroup('ClassNameGroup', { clear = true })
vim.api.nvim_create_autocmd('FileType', {
  callback = function(args)
    vim.keymap.set({ 'n' }, '<leader>C', 'vi"A ', {
      buffer = args.buf,
      desc = 'append to [C]lass list',
    })
    vim.keymap.set({ 'n' }, '<leader>`', '<leader>zr"`va`<leader>za}', {
      buffer = args.buf,
      remap = true,
      desc = 'replace "" with {``}',
    })
  end,
  pattern = { 'html', 'javascript', 'javascriptreact', 'typescript', 'typescriptreact' },
  group = classname_group,
})

local kitty_group = vim.api.nvim_create_augroup('KittyUserVars', { clear = true })
vim.api.nvim_create_autocmd({ 'VimEnter', 'VimResume' }, {
  group = kitty_group,
  callback = function()
    io.stdout:write '\x1b]1337;SetUserVar=in_nvim=MQ==\x07' -- MQ== is base64 for "1"
  end,
})
vim.api.nvim_create_autocmd({ 'VimLeave', 'VimSuspend' }, {
  group = kitty_group,
  callback = function()
    io.stdout:write '\x1b]1337;SetUserVar=in_nvim=\x07'
  end,
})
