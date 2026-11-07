# nvim

My personal Neovim config: a single `init.lua` that leans on built-in
features (`vim.pack`, `vim.lsp`, `vim.treesitter`, `ui2`) and keeps
plugins to a minimum.

## Requirements

- **Neovim nightly** (0.13-dev). The config uses `vim.pack`, `:restart`,
  `vim.hl.hl_op` and the experimental `vim._core.ui2` message UI, which are
  not in stable releases. I install it with
  [bob](https://github.com/MordechaiHadad/bob): `bob use nightly`.
- A [Nerd Font](https://www.nerdfonts.com/), for file icons
- Tree-sitter parsers and queries installed into
  `~/.local/share/nvim/site/{parser,queries}` (nvim-treesitter is not
  used)

### CLI tools

| Tool | Needed for |
| --- | --- |
| `git` | `vim.pack` cloning and updating plugins; gitsigns |
| `rg` ([ripgrep](https://github.com/BurntSushi/ripgrep)) | `<leader>f` file search and `<leader>sg` live grep |
| `node` + `npm` | Mason installing `pyright` and `typescript-language-server` |
| `curl` or `wget` | Mason downloading `lua-language-server`, `ruff` and `clangd` |
| `unzip`, `tar`, `gzip` | Mason extracting downloaded servers |

On macOS with Homebrew:

```sh
brew install bob ripgrep node wget
```

`git`, `curl`, `unzip`, `tar` and `gzip` already ship with macOS (`git`
through the Xcode Command Line Tools).

### Language servers

Install these from `:Mason`:

| Server | Mason package | Languages |
| --- | --- | --- |
| `lua_ls` | `lua-language-server` | Lua |
| `pyright` | `pyright` | Python |
| `ruff` | `ruff` | Python formatting and linting |
| `clangd` | `clangd` | C, C++ |
| `ts_ls` | `typescript-language-server` | JavaScript, TypeScript |

Or install them all in one go: `:MasonInstall lua-language-server pyright
ruff clangd typescript-language-server`.

## Installation

```sh
git clone <this repo> ~/.config/nvim
nvim
```

`vim.pack` installs the plugins on first launch. It writes
`nvim-pack-lock.json`, which is git-ignored. Language servers are
installed with `:Mason`.

## Plugins

| Plugin | Purpose |
| --- | --- |
| [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) | Server configs for `vim.lsp.enable` |
| [mason.nvim](https://github.com/mason-org/mason.nvim) | Installs language servers |
| [mini.pick](https://github.com/nvim-mini/mini.pick) | Fuzzy picker for files, grep, help and buffers |
| [mini.extra](https://github.com/nvim-mini/mini.extra) | Extra pickers: LSP, diagnostics, recent files, keymaps |
| [mini.icons](https://github.com/nvim-mini/mini.icons) | File icons in the picker |
| [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim) | Git change signs in the sign column |

## What's configured

- **Editing:** 4-space indentation with spaces, relative line numbers,
  no wrapping, cursorline, smart-case search, persistent undo, an
  always-visible sign column, 8 lines of scroll context, new splits to
  the right and below, rounded window borders.
- **Appearance:** transparent backgrounds for normal, float and sign
  column highlights, so the terminal background shows through.
- **Highlighting:** a `FileType` autocmd calls `vim.treesitter.start` for
  any filetype that has a parser installed.
- **LSP:** `lua_ls`, `pyright`, `ruff`, `clangd` and `ts_ls` are enabled.
  `ruff` formats and lints Python; `pyright` handles hover and types.
  `lua_ls` knows the Neovim runtime (`$VIMRUNTIME` only, so indexing
  stays fast). Diagnostics show inline as virtual text.
- **Completion:** built-in `vim.lsp.completion`, no plugin. It triggers
  on every keypress, and LSP snippets expand through `vim.snippet`.
- **Messages:** the built-in `ui2` shows messages in a floating window
  instead of the command line, and LSP progress (such as `lua_ls`
  indexing) appears there too.
- **Picker:** mini.pick opens as a full-width panel along the bottom
  40% of the screen. File search includes hidden files but skips `.git`.
  It also handles `vim.ui.select` prompts, such as code actions.
- **Yank highlight:** yanked text flashes briefly.

## Keymaps

The leader key is `<Space>`.

### General

| Key | Action |
| --- | --- |
| `<leader>r` | Source the current file |
| `<leader>R` | Restart Neovim |
| `<leader>up` | Update plugins (`vim.pack.update()`) |
| `<Esc>` | Clear search highlight |
| `<leader>y` / `<leader>yy` | Yank selection / line to the system clipboard |
| `<leader>x` / `<leader>xx` | Delete selection / line to the system clipboard |

### Files and buffers

| Key | Action |
| --- | --- |
| `<leader>f` | Find files |
| `<leader>sg` | Live grep |
| `<leader>sh` | Search help |
| `<leader>so` | Recent files |
| `<leader>sd` | Diagnostics |
| `<leader>ss` | Document symbols |
| `<leader>sk` | Keymaps |
| `<leader>bb` | List buffers |
| `<leader>bd` | Close all saved buffers except the current one |
| `<leader>e` | Open netrw (`:Explore`) |

### Windows

| Key | Action |
| --- | --- |
| `<leader>bh/bj/bk/bl` | Move to the left / below / above / right window |

### LSP and diagnostics

| Key | Action |
| --- | --- |
| `K` | Hover documentation |
| `<leader>gd` | Go to definition |
| `<leader>gr` | References in the picker |
| `<leader>ca` | Code action |
| `<leader>cr` | Rename symbol |
| `<leader>cf` | Format buffer |
| `<leader>dn` / `<leader>dp` | Next / previous diagnostic |
| `<leader>df` | Show diagnostic in a float |
| `<leader>dl` | Send diagnostics to the location list |

Completion uses Neovim's built-in insert-mode keys: `<C-n>` / `<C-p>`
select, `<C-y>` accepts, `<C-e>` closes, `<C-s>` shows signature help,
and `<Tab>` / `<S-Tab>` jump between snippet placeholders.
