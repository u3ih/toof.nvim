return {
  'folke/sidekick.nvim',
  opts = {
    -- Next Edit Suggestions need the `copilot` LSP, which this config doesn't run.
    nes = { enabled = false },
    cli = {
      mux = {
        backend = 'tmux',
        enabled = true,
      },
    },
  },
  keys = {
    {
      '<c-.>',
      function()
        require('sidekick.cli').focus()
      end,
      desc = 'Sidekick Focus',
      mode = { 'n', 't', 'i', 'x' },
    },
    {
      '<leader>ca',
      function()
        require('sidekick.cli').toggle()
      end,
      desc = 'Sidekick Toggle CLI',
    },
    {
      '<leader>cs',
      function()
        require('sidekick.cli').select()
      end,
      -- Or to select only installed tools:
      -- require("sidekick.cli").select({ filter = { installed = true } })
      desc = 'Select CLI',
    },
    {
      '<leader>cd',
      function()
        require('sidekick.cli').close()
      end,
      desc = 'Detach a CLI Session',
    },
    {
      '<leader>ct',
      function()
        require('sidekick.cli').send { msg = '{this}' }
      end,
      mode = { 'x', 'n' },
      desc = 'Send This',
    },
    {
      -- <leader>cf would shadow <leader>cfn / <leader>cfp (copy file name/path)
      '<leader>cF',
      function()
        require('sidekick.cli').send { msg = '{file}' }
      end,
      desc = 'Send File',
    },
    {
      '<leader>cv',
      function()
        require('sidekick.cli').send { msg = '{selection}' }
      end,
      mode = { 'x' },
      desc = 'Send Visual Selection',
    },
    {
      '<leader>cp',
      function()
        require('sidekick.cli').prompt()
      end,
      mode = { 'n', 'x' },
      desc = 'Sidekick Select Prompt',
    },
    -- Example of a keybinding to open Claude directly
    -- {
    -- 	"<leader>cc",
    -- 	function() require("sidekick.cli").toggle({ name = "claude", focus = true }) end,
    -- 	desc = "Sidekick Toggle Claude",
    -- },
    {
      '<leader>cg',
      function()
        require('sidekick.cli').toggle { name = 'gemini', focus = true }
      end,
      desc = 'Sidekick Toggle Gemini',
    },
  },
}
