-- ESLint diagnostics through eslint_d: a single daemon shared by every nvim
-- instance, instead of an eslint-lsp process (~300 MB) per nvim.
-- Fixes (`:EslintFixAll`, fix-on-save) go through conform's eslint_d formatter.
local eslint_fts = { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact' }

return {
  'mfussenegger/nvim-lint',
  event = { 'BufReadPost', 'BufNewFile', 'BufWritePost' },
  config = function()
    local lint = require 'lint'
    local eslint = require 'utils.eslint'

    local eslint_d = lint.linters.eslint_d
    eslint_d.env = eslint.env() -- replaces the env; see utils/eslint.lua

    -- Project tooling can print warnings while the daemon loads the eslint config
    -- (e.g. baseline-browser-mapping's "data is over two months old"), and they
    -- land in front of the JSON. Drop anything before the report.
    local parse = eslint_d.parser
    eslint_d.parser = function(output, ...)
      local start = output:find('[{"filePath"', 1, true)
      if start then
        output = output:sub(start)
      elseif output:match '%[%]%s*$' then
        output = '[]'
      end
      return parse(output, ...)
    end

    lint.linters_by_ft = {}
    for _, ft in ipairs(eslint_fts) do
      lint.linters_by_ft[ft] = { 'eslint_d' }
    end

    vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufWritePost', 'InsertLeave' }, {
      group = vim.api.nvim_create_augroup('nvim_lint', { clear = true }),
      callback = function(args)
        if vim.bo[args.buf].buftype ~= '' or vim.b[args.buf].bigfile_detected == 1 then
          return
        end
        -- eslint_d errors out without a config; skip projects that don't use eslint
        local root = eslint.root(args.buf)
        if root then
          eslint_d.cmd = eslint.cmd(root)
          lint.try_lint(nil, { cwd = root })
        end
      end,
    })
  end,
}
