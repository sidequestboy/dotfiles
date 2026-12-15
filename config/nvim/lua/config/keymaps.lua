-- General keymaps (keep plugin-specific ones in plugins/)
vim.keymap.set({ 'n', 'v' }, '<Space>', '<Nop>', { silent = true })

-- Remap for dealing with word wrap
vim.keymap.set('n', 'k', "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
vim.keymap.set('n', 'j', "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })

-- make a{",',`} work as expected
vim.keymap.set({ 'v', 'o', 'x' }, 'a"', '2i"')
vim.keymap.set({ 'v', 'o', 'x' }, "a'", "2i'")
vim.keymap.set({ 'v', 'o', 'x' }, 'a`', '2i`')

-- Diagnostic keymaps
vim.keymap.set('n', '<leader>dp', function()
  vim.diagnostic.jump { count = -1, float = true }
end, { desc = 'Go to previous diagnostic message' })
vim.keymap.set('n', '<leader>dn', function()
  vim.diagnostic.jump { count = 1, float = true }
end, { desc = 'Go to next diagnostic message' })
vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, { desc = 'Open floating diagnostic message' })
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostics list' })
vim.keymap.set({ 'n' }, '<leader>x', function()
  vim.cmd 'bd!'
end, { desc = '[X] delete buffer' })
vim.keymap.set({ 'n' }, '<M-s>', function()
  vim.cmd 'w'
end)

-- mapping for kitty Command+S save
vim.keymap.set({ 'i', 'x', 'n', 's' }, '<C-s>', '<cmd>w<cr><esc>', { desc = 'Save File' })
