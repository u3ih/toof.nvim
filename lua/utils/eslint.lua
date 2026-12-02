-- Shared by nvim-lint (diagnostics) and conform (fixes); both talk to the same
-- eslint_d daemon.
local M = {}

local config_files = {
  'eslint.config.js',
  'eslint.config.mjs',
  'eslint.config.cjs',
  'eslint.config.ts',
  'eslint.config.mts',
  'eslint.config.cts',
  '.eslintrc',
  '.eslintrc.js',
  '.eslintrc.cjs',
  '.eslintrc.json',
  '.eslintrc.yml',
  '.eslintrc.yaml',
}

---Nearest directory holding an ESLint config, or nil if the buffer's project has
---none (eslint_d fails without one).
---@param bufnr integer
---@return string?
function M.root(bufnr)
  return vim.fs.root(bufnr, config_files)
end

---Absolute path of the eslint_d to run: the project's own, else mason's.
---@param root string
---@return string
function M.cmd(root)
  local bin = vim.fs.joinpath(root, 'node_modules/.bin/eslint_d')
  return vim.uv.fs_stat(bin) and bin or vim.fn.exepath 'eslint_d'
end

---eslint_d hashes the client's whole environment and restarts its daemon when the
---hash changes. Every nvim (and tmux pane) has a different env (NVIM, TMUX_PANE,
---...), so a raw spawn would restart the daemon whenever you switch instances.
---Run it with this fixed env instead.
---@return table<string, string>
function M.env()
  local node_dir = vim.fn.expand '$HOME/.nvm/versions/node/v24.2.0/bin'
  if vim.fn.isdirectory(node_dir) == 0 then
    node_dir = vim.fs.dirname(vim.fn.exepath 'node')
  end
  return {
    HOME = vim.env.HOME,
    USER = vim.env.USER,
    TMPDIR = vim.env.TMPDIR or '/tmp',
    LANG = 'en_US.UTF-8',
    PATH = table.concat({ node_dir, '/opt/homebrew/bin', '/usr/local/bin', '/usr/bin', '/bin' }, ':'),
  }
end

---`env -i K=V ...` prefix, for spawners that merge env instead of replacing it.
---@return string[]
function M.env_argv()
  local argv = { '-i' }
  for k, v in vim.spairs(M.env()) do
    argv[#argv + 1] = k .. '=' .. v
  end
  return argv
end

return M
