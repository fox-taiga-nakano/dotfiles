if !exists('g:lspconfig')
  finish
endif

lua << EOF
--vim.lsp.set_log_level("debug")
EOF

lua << EOF
-- Use an on_attach function to only map the following keys
-- after the language server attaches to the current buffer
local on_attach = function(client, bufnr)
  local function buf_set_keymap(...) vim.api.nvim_buf_set_keymap(bufnr, ...) end
  local function buf_set_option(...) vim.api.nvim_buf_set_option(bufnr, ...) end

  --Enable completion triggered by <c-x><c-o>
  buf_set_option('omnifunc', 'v:lua.vim.lsp.omnifunc')

  -- Mappings.
  local opts = { noremap=true, silent=true }

  -- See `:help vim.lsp.*` for documentation on any of the below functions
  buf_set_keymap('n', 'gD', '<Cmd>lua vim.lsp.buf.declaration()<CR>', opts)
  --buf_set_keymap('n', 'gd', '<Cmd>lua vim.lsp.buf.definition()<CR>', opts)
  buf_set_keymap('n', 'gi', '<cmd>lua vim.lsp.buf.implementation()<CR>', opts)
  --buf_set_keymap('n', 'K', '<Cmd>lua vim.lsp.buf.hover()<CR>', opts)

  -- formatting
  if client.server_capabilities.documentFormattingProvider then
    vim.api.nvim_command [[augroup Format]]
    vim.api.nvim_command [[autocmd! * <buffer>]]
    vim.api.nvim_command [[autocmd BufWritePre <buffer> lua vim.lsp.buf.format({ async = false })]]
    vim.api.nvim_command [[augroup END]]
  end

end


-- Set up completion using nvim_cmp with LSP source
-- local capabilities = require('cmp_nvim_lsp').update_capabilities(
local capabilities = require('cmp_nvim_lsp').default_capabilities(
  vim.lsp.protocol.make_client_capabilities()
)

vim.lsp.config('flow', {
  on_attach = on_attach,
  capabilities = capabilities
})

local ts_root = vim.lsp.config.ts_ls.root_dir
local tsc_root = vim.lsp.config.tsc.root_dir
local ts_filetypes = { 'typescript', 'typescriptreact', 'typescript.tsx' }

local function use_native_typescript(root)
  local binary = vim.fs.joinpath(root, 'node_modules', '.bin', 'tsc')
  if vim.fn.executable(binary) ~= 1 then return false end
  local result = vim.system({ binary, '--version' }, { text = true, timeout = 3000 }):wait()
  if result.code ~= 0 then return false end
  local version = vim.version.parse(result.stdout or '')
  return version ~= nil and version.major >= 7
end

local function typescript_root(native)
  return function(bufnr, on_dir)
    ts_root(bufnr, function(root)
      if use_native_typescript(root) ~= native then return end
      if native then
        tsc_root(bufnr, on_dir)
      else
        on_dir(root)
      end
    end)
  end
end

vim.lsp.config('ts_ls', {
  on_attach = on_attach,
  filetypes = ts_filetypes,
  root_dir = typescript_root(false),
  capabilities = capabilities
})

vim.lsp.config('tsc', {
  on_attach = on_attach,
  filetypes = ts_filetypes,
  root_dir = typescript_root(true),
  cmd = function(dispatchers, config)
    local binary = vim.fs.joinpath(config.root_dir, 'node_modules', '.bin', 'tsc')
    return vim.lsp.rpc.start({ binary, '--lsp', '--stdio' }, dispatchers)
  end,
  capabilities = capabilities
})

vim.lsp.config('diagnosticls', {
  on_attach = on_attach,
  filetypes = { 'javascript', 'javascriptreact', 'json', 'typescript', 'typescriptreact', 'css', 'less', 'scss', 'pandoc' },
  init_options = {
    linters = {
      eslint = {
        command = 'eslint_d',
        rootPatterns = { '.git' },
        debounce = 100,
        args = { '--stdin', '--stdin-filename', '%filepath', '--format', 'json' },
        sourceName = 'eslint_d',
        parseJson = {
          errorsRoot = '[0].messages',
          line = 'line',
          column = 'column',
          endLine = 'endLine',
          endColumn = 'endColumn',
          message = '[eslint] ${message} [${ruleId}]',
          security = 'severity'
        },
        securities = {
          [2] = 'error',
          [1] = 'warning'
        }
      },
    },
    filetypes = {
      javascript = 'eslint',
      javascriptreact = 'eslint',
      typescript = 'eslint',
      typescriptreact = 'eslint',
    },
    formatters = {
      eslint_d = {
        command = 'eslint_d',
        rootPatterns = { '.git' },
        args = { '--stdin', '--stdin-filename', '%filename', '--fix-to-stdout' },
        rootPatterns = { '.git' },
      },
      prettier = {
        command = 'prettier_d_slim',
        rootPatterns = { '.git' },
        -- requiredFiles: { 'prettier.config.js' },
        args = { '--stdin', '--stdin-filepath', '%filename' }
      }
    },
    formatFiletypes = {
      css = 'prettier',
      javascript = 'prettier',
      javascriptreact = 'prettier',
      json = 'prettier',
      scss = 'prettier',
      less = 'prettier',
      typescript = 'prettier',
      typescriptreact = 'prettier',
      json = 'prettier',
    }
  }
})

vim.lsp.enable({ 'flow', 'ts_ls', 'tsc', 'diagnosticls' })

-- icon
vim.diagnostic.config({
  underline = true,
  -- This sets the spacing and the prefix, obviously.
  virtual_text = {
    spacing = 4,
    prefix = ''
  }
})

EOF
