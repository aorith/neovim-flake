-- vim-varnish sets no sync method, so the one from the included 'syntax/c.vim'
-- applies (`ccomment`, 50 lines back). Starting mid-file leaves parsing outside
-- any block, where VCL keywords/variables (`contained`) are not matched, and `/*`
-- inside `#` comments is taken as an open C comment.
vim.cmd('syntax sync fromstart')
