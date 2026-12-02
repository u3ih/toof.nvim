# hieuchan/nvim

Personal Neovim configuration built on [kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim), extended into a full multi-file setup.

## Structure

```
~/.config/nvim/
├── init.lua                          # Entry point — loads config modules
├── lua/
│   ├── config/
│   │   ├── options.lua               # Vim options (tabs, numbers, clipboard, etc.)
│   │   ├── keymaps.lua               # Global keymaps
│   │   ├── autocmd.lua               # Autocommands
│   │   ├── lazy.lua                  # lazy.nvim bootstrap
│   │   ├── colors.lua                # Color overrides
│   │   └── which-key/
│   │       ├── defaults.lua          # Leader key groups
│   │       └── non_leader.lua        # Non-leader key groups
│   ├── plugins/                      # One file per plugin
│   │   ├── lsp.lua                   # LSP (mason + mason-lspconfig + vim.lsp.config)
│   │   ├── blink-cmp.lua             # Completion (blink.cmp + autopairs)
│   │   ├── nvim-treesitter.lua       # Syntax / highlighting
│   │   ├── telescope.lua             # Fuzzy finder
│   │   ├── neo-tree.lua              # File explorer
│   │   ├── oil-nvim.lua              # File manager (buffer-style)
│   │   ├── bufferline.lua            # Buffer tabs
│   │   ├── lualine.lua               # Status line
│   │   ├── noice.lua                 # UI overhaul (cmdline, messages)
│   │   ├── dropbar.lua               # Breadcrumb bar
│   │   ├── gitsigns.lua              # Git hunk signs
│   │   ├── lazygit.lua               # LazyGit integration
│   │   ├── git-diffview.lua          # Diff / merge tool
│   │   ├── conform.lua               # Formatting (prettier, eslint_d --fix)
│   │   ├── nvim-lint.lua             # ESLint diagnostics via eslint_d
│   │   ├── nvim-dap.lua              # Debugger
│   │   ├── trouble.lua               # Diagnostics list
│   │   ├── telescope.lua             # Fuzzy finder
│   │   ├── nvim-spectre.lua          # Project-wide search/replace
│   │   ├── refactoring.lua           # Refactoring tools
│   │   ├── react-extract.lua         # React component extraction
│   │   ├── claude-code.lua           # Claude Code IDE integration (claudecode.nvim)
│   │   ├── colorschemes.lua          # Theme plugins
│   │   ├── transparent.lua           # Transparency support
│   │   ├── indent-blankline.lua      # Indent guides
│   │   ├── nvim-surround.lua         # Surround motions
│   │   ├── comments.lua              # Comment toggling
│   │   ├── which-key.lua             # Keymap hints
│   │   ├── nvim-alpha.lua            # Dashboard / start screen
│   │   ├── persistence.lua           # Session persistence
│   │   ├── undotree.lua              # Undo history tree
│   │   ├── luasnip.lua               # Snippets (LuaSnip)
│   │   ├── nvim-tmux-navigation.lua  # Tmux pane navigation
│   │   ├── render-markdown.lua       # Markdown rendering
│   │   ├── codesnap.lua              # Code screenshot
│   │   ├── precognition.lua          # Motion hints
│   │   ├── smear-cursor.lua          # Animated cursor trail
│   │   ├── pets.lua                  # Desktop pets (u3ih/pets.nvim)
│   │   ├── bigfile.lua               # Big-file performance guard
│   │   ├── lazydev.lua               # Lua LSP types for Neovim config (replaces neodev)
│   │   ├── nvim-leetcode.lua         # LeetCode in Neovim
│   │   ├── exercism.lua              # Exercism integration
│   │   └── ...
│   └── utils/
│       ├── init.lua                  # Shared utilities
│       ├── icons.lua                 # Icon sets
│       ├── lsp-utils.lua             # LSP helpers (Go test toggle, etc.)
│       ├── eslint.lua                # eslint_d root / cmd / fixed env (lint + fix)
│       └── snippets.lua              # Snippet definitions
└── lazy-lock.json                    # Plugin lockfile
```

## LSP

Managed via `mason` + `mason-lspconfig` (`automatic_enable`) and Neovim's native `vim.lsp.config`.

| Language | Server |
| :-- | :-- |
| TypeScript / JavaScript | `ts_ls`; TypeScript 7 native `tsc` selectable via `ts_server` in `lsp.lua` |
| Lua | `lua_ls` |
| Rust | `rust_analyzer` (clippy checks) |
| CSS | `cssls` |
| JSON | `jsonls` + schemastore |
| Tailwind | `tailwindcss` |
| Python | `pylsp` |

ESLint runs through the `eslint_d` daemon (one process shared by every nvim) instead of
`eslint-lsp`: diagnostics via `nvim-lint`, `--fix` on save and `:EslintFixAll` via `conform.nvim`.

Formatter: `prettier` via `conform.nvim`.

LSP servers (except `lua_ls`) are stopped after nvim has been unfocused for 10 minutes and
restarted on focus (`lua/config/autocmd.lua`). Inside tmux this needs `set -g focus-events on`.

> **Node requirement:** `ts_ls` and `eslint_d` use Node v24.2.0 via nvm. Install with:
> ```sh
> nvm install 24.2.0
> ```

## Key Bindings

`<Space>` is leader.

| Key | Action |
| :-- | :-- |
| `<S-l>` / `<S-h>` | Next / prev buffer |
| `<C-s>` | Save file |
| `<C-z>` | Undo |
| `<C-d>` / `<C-u>` | Scroll down/up (centered) |
| `J` / `K` (visual) | Move block up/down |
| `<` / `>` (visual) | Indent (stay in visual) |
| `p` / `P` (visual) | Paste without yanking selection |
| `d` / `D` (visual) | Delete without yanking |
| `X` | Split line at cursor |
| `+` / `_` | Resize vertical split |
| `=` / `-` | Resize horizontal split |
| `<leader>v` | VSplit + go to definition |
| `<leader>qf` | Code action |
| `<leader>cfn` / `<leader>cfp` | Copy filename / filepath |
| `<leader>cF` | Sidekick: send file to CLI |
| `<C-,>` | Toggle Claude Code terminal |
| `<leader>cC` / `<leader>cV` / `<leader>cr` | Claude Code: continue / verbose / resume |
| `<leader>cb` | Claude: add current buffer to context |
| `<leader>cc` | Claude: send selection (visual) / add file (neo-tree, oil) |
| `<leader>cy` / `<leader>cn` | Claude: accept / deny proposed diff |
| `<leader>gD` | Diffview: working tree vs HEAD |
| `<leader>P` | Pets: `n` new, `c` pick, `l` list, `k` release, `K` release all, `p` pause, `h` hide, `s` sleep |
| `gnn` | Start treesitter incremental selection |
| `+` / `_` (visual) | Grow / shrink treesitter selection |
| `aa` / `ia` | Around / inside parameter (text object) |
| `]C` / `[C` | Next / prev class |
| `]c` / `[c` | Next / prev git hunk |
| `gd` / `gD` | Go to definition / declaration |
| `gr` | References (Telescope) |
| `gi` | Implementations (Telescope) |
| `K` | Hover docs |
| `<F2>` | Rename symbol |
| `<F3>` | Format buffer |
| `<F4>` | Code action |
| `[d` / `]d` | Prev / next diagnostic |

## Requirements

- Neovim stable or nightly
- `ripgrep` — Telescope live grep
- `fd` — Telescope file finder
- `node` v24.2.0 via nvm — `ts_ls`, `eslint_d`
- tmux `set -g focus-events on` — idle LSP shutdown
- `git` — gitsigns, lazygit, diffview
- `stylua` — Lua formatting, checked by the pre-commit hook (`git config core.hooksPath .githooks`)
- A [Nerd Font](https://www.nerdfonts.com/) for icons

## Installation

```sh
# Back up existing config
mv ~/.config/nvim ~/.config/nvim.bak

# Clone
git clone <your-repo-url> ~/.config/nvim

# Start Neovim — lazy.nvim installs plugins automatically
nvim
```
