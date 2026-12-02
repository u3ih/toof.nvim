local api = vim.api

local colors = {
  fg = '#76787d',
  bg = '#252829',
}

-- don't auto comment new line
api.nvim_create_autocmd('BufEnter', {
  group = api.nvim_create_augroup('NoAutoComment', { clear = true }),
  command = [[setlocal formatoptions-=cro]],
})

--- Remove all trailing whitespace on save
-- local TrimWhiteSpaceGrp = api.nvim_create_augroup("TrimWhiteSpaceGrp", { clear = true })
-- api.nvim_create_autocmd("BufWritePre", {
--   command = [[:%s/\s\+$//e]],
--   group = TrimWhiteSpaceGrp,
-- })

-- wrap words "softly" (no carriage return) in mail buffer
api.nvim_create_autocmd('Filetype', {
  pattern = 'mail',
  callback = function()
    vim.opt_local.textwidth = 0
    vim.opt_local.wrapmargin = 0
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.colorcolumn = '80'
  end,
})

-- Highlight on yank
api.nvim_create_autocmd('TextYankPost', {
  callback = function()
    vim.hl.on_yank()
  end,
})

-- go to last loc when opening a buffer
api.nvim_create_autocmd('BufReadPost', {
  desc = 'Open file at the last position it was edited earlier',
  callback = function()
    local mark = api.nvim_buf_get_mark(0, '"')
    local lcount = api.nvim_buf_line_count(0)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

api.nvim_create_autocmd('FileType', { pattern = 'man', command = [[nnoremap <buffer><silent> q :quit<CR>]] })

-- show cursor line only in active window
local cursorGrp = api.nvim_create_augroup('CursorLine', { clear = true })
api.nvim_create_autocmd({ 'InsertLeave', 'WinEnter' }, {
  pattern = '*',
  command = 'set cursorline',
  group = cursorGrp,
})
api.nvim_create_autocmd({ 'InsertEnter', 'WinLeave' }, { pattern = '*', command = 'set nocursorline', group = cursorGrp })

-- Use LspAttach autocommand to only map the following keys
-- after the language server attaches to the current buffer
api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client == nil then
      return
    end
    if client:supports_method 'textDocument/completion' then
      -- vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
    end
  end,
})

-- vim.diagnostic.config({ virtual_lines = { current_line = true } })

-- keep update diagnostic in insert mode
-- vim.lsp.handlers["textDocument/publishDiagnostics"] = vim.lsp.with(
--   vim.lsp.diagnostic.on_publish_diagnostics, {
--     -- delay update diagnostics
--     update_in_insert = true,
--   }
-- )

api.nvim_create_autocmd('ColorScheme', {
  callback = function()
    -- change the background color of floating windows and borders.
    vim.cmd 'highlight NormalFloat guibg=none guifg=none'
    vim.cmd('highlight FloatBorder guifg=' .. colors.fg .. ' guibg=none')
    vim.cmd 'highlight NormalNC guibg=none guifg=none'

    -- change neotree background colors
    -- Default: NeoTreeNormal  xxx ctermfg=223 ctermbg=232 guifg=#d4be98 guibg=#141617
    -- vim.cmd('highlight NeoTreeNormal guibg=#252e33 guifg=none')
    -- vim.cmd('highlight NeoTreeFloatNormal guifg=none guibg=none')
    -- vim.cmd('highlight NeoTreeFloatBorder gui=none guifg=' .. colors.fg .. ' guibg=none')
    -- vim.cmd('highlight NeoTreeEndOfBuffer guibg=#252e33') -- 1d2021
  end,
})

-- close some filetypes with <q>
api.nvim_create_autocmd('FileType', {
  group = api.nvim_create_augroup('close_with_q', { clear = true }),
  pattern = {
    'PlenaryTestPopup',
    'help',
    'lspinfo',
    'man',
    'notify',
    'qf',
    'spectre_panel',
    'startuptime',
    'tsplayground',
    'neotest-output',
    'checkhealth',
    'neotest-summary',
    'neotest-output-panel',
  },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.keymap.set('n', 'q', '<cmd>close<cr>', { buffer = event.buf, silent = true })
  end,
})

-- resize neovim split when terminal is resized
api.nvim_command 'autocmd VimResized * wincmd ='

--fix terraform and hcl comment string
api.nvim_create_autocmd('FileType', {
  group = api.nvim_create_augroup('FixTerraformCommentString', { clear = true }),
  callback = function(ev)
    vim.bo[ev.buf].commentstring = '# %s'
  end,
  pattern = { 'terraform', 'hcl' },
})

-- avoid untitled file when exit
-- api.nvim_create_autocmd('ExitPre', {
--   callback = function()
--     if eval('@%') == '' then
--       vim.cmd("q!")
--     else
--       vim.cmd("wq!")
--     end
--   end
-- })

-- Stop LSP servers once Neovim has been unfocused for a while, restart them on
-- focus. An idle nvim (e.g. a background tmux pane) otherwise keeps ~1.5 GB of
-- tsserver/eslint/tailwind memory alive. Needs `set -g focus-events on` in tmux.
local lsp_idle_ms = 10 * 60 * 1000
local lsp_idle_keep = { lua_ls = true } -- cheap, and lazydev re-attaching is noisy
local lsp_idle_timer = assert(vim.uv.new_timer())
local lsp_idle_stopped = false
local lsp_idle_group = api.nvim_create_augroup('LspIdleStop', { clear = true })

api.nvim_create_autocmd('FocusLost', {
  group = lsp_idle_group,
  callback = function()
    lsp_idle_timer:start(
      lsp_idle_ms,
      0,
      vim.schedule_wrap(function()
        for _, client in ipairs(vim.lsp.get_clients()) do
          if not lsp_idle_keep[client.name] then
            client:stop()
            lsp_idle_stopped = true
          end
        end
      end)
    )
  end,
})

api.nvim_create_autocmd('FocusGained', {
  group = lsp_idle_group,
  callback = function()
    lsp_idle_timer:stop()
    if lsp_idle_stopped then
      lsp_idle_stopped = false
      -- re-run vim.lsp.enable's FileType hook so every buffer re-attaches its servers
      pcall(vim.cmd.doautoall, 'nvim.lsp.enable FileType')
    end
  end,
})

-- Pick up edits made by AI agents (Claude Code in a terminal split or another tmux
-- pane). 'autoread' only reloads when something runs :checktime, and focus stays
-- inside nvim while Claude runs in its own split.
api.nvim_create_autocmd({ 'FocusGained', 'BufEnter', 'TermLeave', 'CursorHold' }, {
  group = api.nvim_create_augroup('AgentCheckTime', { clear = true }),
  callback = function()
    if vim.fn.mode() ~= 'c' and vim.fn.getcmdwintype() == '' then
      vim.cmd.checktime()
    end
  end,
})
