-- Claude Code IDE integration: runs the same WebSocket/MCP server as the VS Code
-- extension, so Claude sees the current selection, open file and diagnostics, and
-- proposes edits as native diffs. A `claude` started in another tmux pane can
-- attach with `/ide`, which is why the server starts at VeryLazy instead of on
-- first keypress.
return {
  'coder/claudecode.nvim',
  event = 'VeryLazy',
  opts = {
    git_repo_cwd = true,
    terminal = {
      provider = 'native',
      split_side = 'right',
      split_width_percentage = 0.3,
    },
    diff_opts = { layout = 'vertical' },
  },
  config = function(_, opts)
    require('claudecode').setup(opts)

    -- Window navigation out of the Claude terminal. Only <C-h>/<C-l>: Claude's
    -- prompt uses <C-j> for newline.
    vim.api.nvim_create_autocmd('FileType', {
      group = vim.api.nvim_create_augroup('ClaudeCodeTerminal', { clear = true }),
      pattern = 'claudecode',
      callback = function(args)
        local nav = require 'nvim-tmux-navigation'
        vim.keymap.set('t', '<C-h>', nav.NvimTmuxNavigateLeft, { buffer = args.buf, desc = 'Tmux/window left' })
        vim.keymap.set('t', '<C-l>', nav.NvimTmuxNavigateRight, { buffer = args.buf, desc = 'Tmux/window right' })
      end,
    })
  end,
  keys = {
    { '<C-,>', '<cmd>ClaudeCode<cr>', mode = { 'n', 't' }, desc = 'Claude Code' },
    { '<leader>cC', '<cmd>ClaudeCode --continue<cr>', desc = 'Claude Code (continue)' },
    { '<leader>cV', '<cmd>ClaudeCode --verbose<cr>', desc = 'Claude Code (verbose)' },
    { '<leader>cr', '<cmd>ClaudeCode --resume<cr>', desc = 'Claude Code (resume)' },
    { '<leader>cb', '<cmd>ClaudeCodeAdd %<cr>', desc = 'Claude: add buffer' },
    { '<leader>cc', '<cmd>ClaudeCodeSend<cr>', mode = 'x', desc = 'Claude: send selection' },
    { '<leader>cc', '<cmd>ClaudeCodeTreeAdd<cr>', ft = { 'neo-tree', 'oil' }, desc = 'Claude: add file' },
    { '<leader>cy', '<cmd>ClaudeCodeDiffAccept<cr>', desc = 'Claude: accept diff' },
    { '<leader>cn', '<cmd>ClaudeCodeDiffDeny<cr>', desc = 'Claude: deny diff' },
  },
}
