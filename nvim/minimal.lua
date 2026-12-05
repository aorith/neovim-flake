-- use as a pager, etc
-- load using --clean and -u, eg: nvim --clean -u ~/.config/nvim/minimal.lua
vim.cmd('syntax off')

vim.g.mapleader = ' '

vim.o.number = false
vim.o.ruler = true
vim.o.scrolloff = 3
vim.o.sidescrolloff = 3
vim.o.cursorlineopt = 'number'
vim.o.wrap = true
vim.o.lazyredraw = true

vim.o.list = true
vim.o.listchars = table.concat({ 'extends:…', 'trail:·', 'nbsp: ', 'precedes:…', 'tab:> ' }, ',')

vim.o.hlsearch = true
vim.o.ignorecase = true
vim.o.incsearch = true
vim.o.smartcase = true

vim.o.shell = 'bash'
vim.o.modelineexpr = false
vim.o.backup = false
vim.o.writebackup = false
vim.o.mouse = 'a'
vim.o.undofile = false

vim.cmd('set clipboard+=unnamedplus')

vim.keymap.set('', '<F1>', '<nop>')
vim.keymap.set('!', '<F1>', '<nop>')
vim.keymap.set('n', 'q', ':qa!<CR>')
-- Copy to primary selection on select
vim.keymap.set('v', '<LeftRelease>', '"*ygv')

vim.keymap.set('v', 'y', '"+y<cmd>qa<cr>')
vim.keymap.set('n', 'y', '"+y<cmd>qa<cr>')

-- Visual mode: copy selection and quit
vim.keymap.set('v', '<leader>y', '"+y<cmd>qa<cr>', { desc = 'Copy selection and quit Neovim' })
-- Normal mode: copy current line and quit
vim.keymap.set('n', '<leader>y', '"+yy<cmd>qa<cr>', { desc = 'Copy line and quit Neovim' })

vim.api.nvim_create_user_command('W', 'w', { bang = true })
vim.api.nvim_create_user_command('Q', 'q', { bang = true })

vim.o.rulerformat = '%30(%l,%c/%L %p%%%= [%b 0x%B] %)'

local function augroup(name) return vim.api.nvim_create_augroup('user_' .. name, { clear = true }) end

vim.api.nvim_create_autocmd('TextYankPost', {
  group = augroup('highlight_yank'),
  callback = function() (vim.hl or vim.highlight).on_yank() end,
})
