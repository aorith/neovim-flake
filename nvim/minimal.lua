-- use as a pager, etc
-- load using --clean and -u, eg: nvim --clean -u ~/.config/nvim/minimal.lua
vim.cmd('syntax off')
vim.cmd('filetype off')
vim.o.loadplugins = false
vim.o.swapfile = false

vim.g.mapleader = ' '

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

-- Quickfix and window navigation, same as main config; [q ]q [Q ]Q are Nvim defaults
vim.keymap.set('n', '<leader>j', '<Cmd>cnext<CR>', { desc = 'Next item in QuickFix' })
vim.keymap.set('n', '<leader>k', '<Cmd>cprevious<CR>', { desc = 'Previous item in QuickFix' })
vim.keymap.set(
  'n',
  '<leader>xq',
  function() vim.cmd(vim.fn.getqflist({ winid = 0 }).winid ~= 0 and 'cclose' or 'copen 5') end,
  { desc = 'Quickfix List' }
)
vim.keymap.set('n', '<C-h>', '<C-w>h', { desc = 'Go to left window' })
vim.keymap.set('n', '<C-j>', '<C-w>j', { desc = 'Go to lower window' })
vim.keymap.set('n', '<C-k>', '<C-w>k', { desc = 'Go to upper window' })
vim.keymap.set('n', '<C-l>', '<C-w>l', { desc = 'Go to right window' })

-- Commands
vim.api.nvim_create_user_command('W', 'w', { bang = true })
vim.api.nvim_create_user_command('Q', 'q', { bang = true })

-- Autocommands
local function augroup(name) return vim.api.nvim_create_augroup('user_' .. name, { clear = true }) end

-- Quit after any yank, except mouse selection copy to primary
vim.api.nvim_create_autocmd('TextYankPost', {
  group = augroup('yank_quit'),
  callback = function()
    if vim.v.event.operator == 'y' and vim.v.event.regname ~= '*' then vim.schedule(function() vim.cmd('qa!') end) end
  end,
})

-- Quickfix window: no wrap, <q> closes it instead of quitting
vim.api.nvim_create_autocmd('FileType', {
  group = augroup('qf_setup'),
  pattern = 'qf',
  callback = function(ev)
    vim.wo[0][0].wrap = false
    vim.keymap.set('n', 'q', '<Cmd>close<CR>', { buffer = ev.buf, desc = 'Close' })
  end,
})

-- Highlight log keywords and HTTP error statuses (case-insensitive unless \C).
-- Lines matching a rule with `qf = true` are added to the quickfix list on startup.
local http_status = [[\v\c(HTTP/[0-9.]+"?\s+|<status(_?code)?"?\s*[=:]\s*"?|<(be)?respstatus\s+)\zs]]
local keyword_rules = {
  {
    vim.regex([[\v\c<(error|panic|fatal|crit(ical)?|emerg|exception|traceback|segfault)>]]),
    'DiagnosticError',
    qf = true,
  },
  { vim.regex([[\v\C<\w+(Error|Exception)>]]), 'DiagnosticError', qf = true },
  {
    vim.regex([[\v\c<(fail(ed|ure)?|alert|abort(ed)?|killed|denied|refused|unreachable|timeout|timed out)>]]),
    'DiagnosticError',
  },
  { vim.regex([[\v\c<(warn(ing)?|deprecated|retry(ing)?|notice)>]]), 'DiagnosticWarn' },
  { vim.regex([[\v\c<info>]]), 'DiagnosticInfo' },
  { vim.regex(http_status .. [[5\d\d>]]), 'DiagnosticError' },
  { vim.regex(http_status .. [[4\d\d>]]), 'DiagnosticWarn' },
}

local keyword_ns = vim.api.nvim_create_namespace('user_keywords')
vim.api.nvim_set_decoration_provider(keyword_ns, {
  -- Range is end-exclusive, (row, 0) as end excludes that row
  on_range = function(_, _, buf, start_row, _, end_row, end_col)
    for row = start_row, end_col > 0 and end_row or end_row - 1 do
      for _, r in ipairs(keyword_rules) do
        local col = 0
        while true do
          local s, e = r[1]:match_line(buf, row, col)
          if not s then break end
          vim.api.nvim_buf_set_extmark(
            buf,
            keyword_ns,
            row,
            col + s,
            { end_col = col + e, hl_group = r[2], ephemeral = true }
          )
          col = col + e
        end
      end
    end
  end,
})

vim.api.nvim_create_autocmd('VimEnter', {
  group = augroup('error_qf'),
  callback = function()
    -- Shorter file names in the quickfix list
    vim.fn.chdir(vim.fn.expand('%:p:h'))
    local buf = vim.api.nvim_get_current_buf()
    local items = {}
    for row, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
      local col ---@type integer?
      for _, r in ipairs(keyword_rules) do
        local s = r.qf and r[1]:match_str(line)
        if s and (not col or s < col) then col = s end
      end
      if col then items[#items + 1] = { bufnr = buf, lnum = row, col = col + 1, text = vim.trim(line) } end
    end
    if #items == 0 then return end
    vim.fn.setqflist({}, ' ', { title = 'Errors', items = items })
    vim.cmd('botright copen 5 | wincmd p')
  end,
})
