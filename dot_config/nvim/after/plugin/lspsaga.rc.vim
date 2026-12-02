if !exists('g:lspsaga_version') | finish | endif

lua << EOF
require('lspsaga').setup({
  ui = {
    border = 'rounded',
  },
  lightbulb = {
    enable = false,
  },
})

-- diagnostic のサインアイコン (lspsaga 側の error_sign などは廃止された)
vim.diagnostic.config({
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = '',
      [vim.diagnostic.severity.WARN] = '',
      [vim.diagnostic.severity.HINT] = '',
      [vim.diagnostic.severity.INFO] = '',
    },
  },
})
EOF

nnoremap <silent> <C-j> <Cmd>Lspsaga diagnostic_jump_next<CR>
nnoremap <silent>K <Cmd>Lspsaga hover_doc<CR>
inoremap <silent> <C-k> <Cmd>lua vim.lsp.buf.signature_help()<CR>
nnoremap <silent> gd <Cmd>Lspsaga finder<CR>
nnoremap <silent> gp <Cmd>Lspsaga peek_definition<CR>
nnoremap <silent> grn <Cmd>Lspsaga rename<CR>
