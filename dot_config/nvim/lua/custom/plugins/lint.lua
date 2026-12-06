vim.pack.add { 'https://github.com/mfussenegger/nvim-lint' }

local lint = require 'lint'
lint.linters_by_ft = {
  markdown = { 'markdownlint-cli2' },
  sh = { 'shellcheck' },
}

vim.api.nvim_create_autocmd({ 'FileType', 'BufWritePost' }, {
  group = vim.api.nvim_create_augroup('custom-lint', { clear = true }),
  callback = function(event)
    local buf = event.buf
    local options = vim.bo[buf]
    if options.buftype ~= '' or not options.modifiable or vim.endswith(vim.api.nvim_buf_get_name(buf), '.tmpl') then return end

    -- Mason installs tools asynchronously; skip those that aren't ready yet.
    local linters = lint.linters_by_ft[options.filetype]
    if not linters then return end
    vim.api.nvim_buf_call(buf, function()
      lint.try_lint(linters, { filter = function(linter) return vim.fn.executable(linter.cmd) == 1 end })
    end)
  end,
})
