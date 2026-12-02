return {
  'stevearc/conform.nvim',
  event = { 'BufWritePre' },
  cmd = { 'ConformInfo' },
  keys = {
    {
      -- Customize or remove this keymap to your liking
      '<leader>fb',
      function()
        require('conform').format { async = true, lsp_format = 'fallback' }
      end,
      mode = '',
      desc = 'Format buffer',
    },
  },
  opts = {
    formatters_by_ft = {
      -- eslint --fix on save (replaces eslint-lsp formatting); falls back to ts_ls
      -- formatting via lsp_format = "fallback" when the project has no eslint config
      ['javascript'] = { 'eslint_d' },
      ['javascriptreact'] = { 'eslint_d' },
      ['typescript'] = { 'eslint_d' },
      ['typescriptreact'] = { 'eslint_d' },
      ['css'] = { 'prettier', stop_after_first = true },
      ['scss'] = { 'prettier', stop_after_first = true },
      ['less'] = { 'prettier', stop_after_first = true },
      ['html'] = { 'prettier', stop_after_first = true },
      ['json'] = { 'prettier', stop_after_first = true },
      ['jsonc'] = { 'prettier', stop_after_first = true },
      ['markdown'] = { 'prettier', stop_after_first = true },
      ['mdx'] = { 'prettier', stop_after_first = true },
      ['yaml'] = { 'prettier', stop_after_first = true },
      -- ["lua"] = { "lua_ls" },
    },
    formatters = {
      eslint_d = {
        condition = function(_, ctx)
          return require('utils.eslint').root(ctx.buf) ~= nil
        end,
        -- conform merges `env` into nvim's, so wrap with `env -i` to get the same
        -- fixed environment nvim-lint uses (see utils/eslint.lua)
        command = 'env',
        args = function(_, ctx)
          local eslint = require 'utils.eslint'
          local argv = eslint.env_argv()
          vim.list_extend(argv, { eslint.cmd(eslint.root(ctx.buf) or ctx.dirname), '--fix-to-stdout', '--stdin', '--stdin-filename', ctx.filename })
          return argv
        end,
        cwd = function(_, ctx)
          return require('utils.eslint').root(ctx.buf)
        end,
      },
      prettier = {
        -- `root_has_file` was renamed to `root_file`. It returns a (self, ctx)
        -- function, so forward both args. The require has to stay inside the
        -- closure -- conform is not on the rtp while this spec is evaluated.
        condition = function(self, ctx)
          return require('conform.util').root_file {
            '.prettierrc',
            '.prettierrc.json',
            '.prettierrc.js',
            '.prettierrc.cjs',
            '.prettierrc.mjs',
            '.prettierrc.yaml',
            '.prettierrc.yml',
            '.prettierrc.toml',
            'prettier.config.js',
            'prettier.config.cjs',
            'prettier.config.mjs',
          }(self, ctx)
        end,
      },
    },
    -- format_on_save = {
    -- 	timeout_ms = 500,
    -- 	lsp_format = 'first',
    -- 	filter = function(client)
    -- 		return client.name == 'eslint'
    -- 	end,
    -- },
    format_after_save = {
      lsp_format = 'fallback',
    },
  },

  init = function()
    -- If you want the formatexpr, here is the place to set it
    vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"

    -- was provided by eslint-lsp; kept for <leader>fe
    vim.api.nvim_create_user_command('EslintFixAll', function()
      require('conform').format { formatters = { 'eslint_d' }, async = true }
    end, { desc = 'Fix all eslint errors' })
  end,
}
