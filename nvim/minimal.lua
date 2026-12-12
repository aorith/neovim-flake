-- use as a pager, etc
-- load using --clean and -u, eg: nvim --clean -u ~/.config/nvim/minimal.lua
vim.cmd('syntax off')
vim.cmd('filetype off')
vim.o.loadplugins = false
vim.o.swapfile = false

-- Options
vim.o.number = false
vim.o.ruler = true
vim.o.rulerformat = '%30(%l,%c/%L %p%%%= [%b 0x%B] %)'
vim.o.scrolloff = 3
vim.o.sidescrolloff = 3
vim.o.cursorlineopt = 'number'
vim.o.wrap = true

vim.o.list = false
vim.o.listchars = table.concat({ 'extends:…', 'trail:·', 'nbsp: ', 'precedes:…', 'tab:> ' }, ',')

vim.o.hlsearch = true
vim.o.ignorecase = true
vim.o.incsearch = true
vim.o.smartcase = true

vim.o.shell = 'bash'
vim.o.modeline = false
vim.o.modelineexpr = false
vim.o.backup = false
vim.o.writebackup = false
vim.o.mouse = 'a'
vim.o.undofile = false

vim.cmd('set clipboard+=unnamedplus')

-- Keymaps
vim.keymap.set('', '<F1>', '<nop>')
vim.keymap.set('!', '<F1>', '<nop>')
vim.keymap.set('n', 'q', ':qa!<CR>')
-- Copy to primary selection on select
vim.keymap.set('v', '<LeftRelease>', '"*ygv')
vim.keymap.set({ 'i', 'n' }, '<Esc>', '<Cmd>noh<CR><Esc>') -- Replaces default <C-l> :nohlsearch

-- Commands
vim.api.nvim_create_user_command('W', 'w', { bang = true })
vim.api.nvim_create_user_command('Q', 'q', { bang = true })

-- Autocommands
-- Quit after any yank, except mouse selection copy to primary
vim.api.nvim_create_autocmd('TextYankPost', {
  group = vim.api.nvim_create_augroup('user_yank_quit', { clear = true }),
  callback = function()
    if vim.v.event.operator == 'y' and vim.v.event.regname ~= '*' then vim.schedule(function() vim.cmd('qa!') end) end
  end,
})

-- Highlight log keywords and HTTP error statuses (case-insensitive unless \C)
local http_status = [[\v\c(HTTP/[0-9.]+"?\s+|<status(_?code)?"?\s*[=:]\s*"?|<(be)?respstatus\s+)\zs]]
vim.fn.matchadd('DiagnosticError', [[\v\c<(error|panic|fatal|crit(ical)?|emerg|exception|traceback|segfault)>]], -1)
vim.fn.matchadd(
  'DiagnosticError',
  [[\v\c<(fail(ed|ure)?|alert|abort(ed)?|killed|denied|refused|unreachable|timeout|timed out)>]],
  -1
)
vim.fn.matchadd('DiagnosticError', [[\v\C<\w+(Error|Exception)>]], -1)
vim.fn.matchadd('DiagnosticError', http_status .. [[5\d\d>]], -1)
vim.fn.matchadd('DiagnosticWarn', [[\v\c<(warn(ing)?|deprecated|retry(ing)?|notice)>]], -1)
vim.fn.matchadd('DiagnosticWarn', http_status .. [[4\d\d>]], -1)
vim.fn.matchadd('DiagnosticInfo', [[\v\c<info>]], -1)
