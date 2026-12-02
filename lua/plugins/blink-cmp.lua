return {
  {
    'saghen/blink.cmp',
    version = '1.*', -- release tags ship the prebuilt Rust fuzzy matcher
    event = 'InsertEnter',
    dependencies = { 'L3MON4D3/LuaSnip' },
    opts = {
      -- Tab/S-Tab cycle the menu, then jump through snippet nodes; <CR> only
      -- accepts an item that was explicitly selected (nothing is preselected).
      keymap = {
        preset = 'none',
        ['<Tab>'] = { 'select_next', 'snippet_forward', 'fallback' },
        ['<S-Tab>'] = { 'select_prev', 'snippet_backward', 'fallback' },
        ['<C-Space>'] = { 'show', 'show_documentation', 'hide_documentation' },
        ['<C-d>'] = { 'scroll_documentation_down', 'fallback' },
        ['<C-u>'] = { 'scroll_documentation_up', 'fallback' },
        ['<C-e>'] = { 'hide', 'fallback' },
        ['<CR>'] = { 'accept', 'fallback' },
      },
      completion = {
        list = { selection = { preselect = false, auto_insert = true } },
        menu = {
          border = 'rounded',
          draw = { columns = { { 'kind_icon' }, { 'label', 'label_description', gap = 1 }, { 'source_name' } } },
        },
        documentation = { auto_show = true, window = { border = 'rounded' } },
      },
      snippets = { preset = 'luasnip' },
      sources = {
        default = { 'lazydev', 'lsp', 'path', 'snippets', 'buffer' },
        providers = {
          -- lazydev results replace lua_ls ones for require() paths
          lazydev = { name = 'LazyDev', module = 'lazydev.integrations.blink', score_offset = 100 },
          lsp = {
            -- drop plain-text words from servers; the buffer source covers those
            transform_items = function(_, items)
              local text = require('blink.cmp.types').CompletionItemKind.Text
              return vim.tbl_filter(function(item)
                return item.kind ~= text
              end, items)
            end,
          },
        },
      },
      -- keep the plain wildmenu; noice owns the cmdline UI
      cmdline = { enabled = false },
    },
  },
  {
    'windwp/nvim-autopairs',
    event = 'InsertEnter',
    opts = {
      fast_wrap = {},
      enable_check_bracket_line = true,
      disable_filetype = { 'TelescopePrompt', 'vim' },
    },
  },
}
