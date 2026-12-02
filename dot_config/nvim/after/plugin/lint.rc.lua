local status, lint = pcall(require, "lint")
if (not status) then return end

-- ESLint の診断のみ (整形はしない)。eslint_d は mason で導入する (mason.rc.lua)
lint.linters_by_ft = {
  javascript = { "eslint_d" },
  javascriptreact = { "eslint_d" },
  typescript = { "eslint_d" },
  typescriptreact = { "eslint_d" },
}

vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost", "InsertLeave" }, {
  group = vim.api.nvim_create_augroup("UserLint", { clear = true }),
  callback = function()
    lint.try_lint()
  end,
})
