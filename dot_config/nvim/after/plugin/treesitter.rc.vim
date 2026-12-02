if !exists('g:loaded_nvim_treesitter')
  echom "Not loaded treesitter"
  finish
endif

lua <<EOF
require('nvim-treesitter').install {
  "tsx",
  "toml",
  "fish",
  "php",
  "json",
  "yaml",
  "swift",
  "html",
  "scss",
}

vim.treesitter.language.register("tsx", { "javascript", "typescript.tsx", "typescriptreact" })

local ts_filetypes = {
  "toml",
  "fish",
  "php",
  "json",
  "yaml",
  "swift",
  "html",
  "scss",
  "javascript",
  "typescript.tsx",
  "typescriptreact",
}

vim.api.nvim_create_autocmd("FileType", {
  pattern = ts_filetypes,
  callback = function()
    vim.treesitter.start()
    vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end,
})
EOF
