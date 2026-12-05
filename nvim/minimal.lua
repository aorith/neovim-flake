-- use as a pager, etc
-- load using --clean and -u, eg: nvim --clean -u ~/.config/nvim/minimal.lua
vim.cmd('syntax off')
vim.cmd('filetype off')
vim.o.loadplugins = false
vim.o.swapfile = false

vim.o.number = false
vim.o.ruler = true
vim.o.scrolloff = 3
vim.o.sidescrolloff = 3
vim.o.cursorlineopt = 'number'
vim.o.wrap = true
vim.o.cmdheight = 0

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

vim.api.nvim_create_user_command('W', 'w', { bang = true })
vim.api.nvim_create_user_command('Q', 'q', { bang = true })

vim.o.rulerformat = '%30(%l,%c/%L %p%%%= [%b 0x%B] %)'

local function augroup(name) return vim.api.nvim_create_augroup('user_' .. name, { clear = true }) end

-- Quit after any yank, except mouse selection copy to primary
vim.api.nvim_create_autocmd('TextYankPost', {
  group = augroup('yank_quit'),
  callback = function()
    if vim.v.event.operator == 'y' and vim.v.event.regname ~= '*' then vim.schedule(function() vim.cmd('qa!') end) end
  end,
})
