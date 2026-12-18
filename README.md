# nvim

My Neovim config. Requires Neovim 0.13 or newer; [lazy.nvim](https://github.com/folke/lazy.nvim), Lua formatted by [StyLua](https://github.com/JohnnyMorganz/StyLua) with its defaults.

## Install

```sh
brew install neovim stylua ripgrep fd lazygit tree-sitter-cli
git clone https://github.com/mrlemoos/nvim ~/.config/nvim
nvim   # plugins and LSP servers install on first run
```

Shell shortcut (`~/.zshrc`):

```sh
v() { if [ $# -eq 0 ]; then nvim .; else nvim "$@"; fi }
```

`v` opens the current folder. `v src/` or `v init.lua` opens a folder or file.

## What's in it

| Area | Plugins |
| --- | --- |
| LSP | mason, mason-lspconfig, nvim-lspconfig, lazydev, blink.cmp |
| Format | conform (stylua, prettier) on save |
| Git | gitsigns, fugitive, lazygit through snacks |
| Syntax | nvim-treesitter (main), parsers compiled with the tree-sitter CLI |
| UI | tokyonight, lualine, which-key, snacks (picker, input, notifier) |

Tree-sitter highlighting: TypeScript, TSX, JavaScript, JSON, CSS, HTML, Svelte, Astro, Elixir (plus HEEx/EEx), Erlang, Python, Rust, Bash, YAML, TOML, Lua, Markdown, C and Vimscript. Add a parser name to `lua/plugins/treesitter.lua` to cover another language.

LSP servers: lua_ls, vtsls, eslint, jsonls, html, cssls, tailwindcss, svelte, astro, bashls, pyright, rust_analyzer, yamlls, marksman, expert (Elixir) and elp (Erlang). Expert and ELP need Elixir and Erlang on PATH (`brew install elixir`).

## Agents

`lua/agents/` drives the agent CLIs already installed on your machine: `claude`, `codex` and `grok`. They run as themselves, so they use your existing sign-ins and subscriptions. The config never touches credentials.

| Key | Command | Action |
| --- | --- | --- |
| `<leader>aa` | `:Agent` | Toggle the default agent in a side terminal |
| `<leader>ac` / `ax` / `ag` | `:Agent claude` … | Toggle Claude / Codex / Grok |
| `<leader>ap` | `:AgentPrompt [agent]` | Prompt the session with the current file as `@path`. In visual mode, sends the selection |
| `<leader>aP` | | Pick an agent, then prompt |
| `<leader>aq` | `:AgentAsk [agent]` | One-shot headless answer in a scratch split (`q` closes) |
| `<leader>as` | `:AgentDefault [agent]` | Change the default agent |

`:AgentPrompt codex explain this` sends a prompt without the input box. Add agents with `require("agents").setup({ agents = { name = { label, cmd, ask } } })`.

## Termi

Inside [Termi](https://github.com/mrlemoos/Termi) (`TERM_PROGRAM=Termi`):

- Reads `~/.config/termi/settings`. A transparent background follows glass mode, and Nerd Font icons appear only when the font has them.
- One-shot agent runs report `working` and `idle` to Termi's companion through `$TERMI_STATE_DIR/$TERMI_TAB`.
- Dragging files from Termi's tree (⌘B) pastes `@path`. In normal mode this opens the files.

From Termi's side, files clicked in its ⌘B tree open in this nvim when it runs in a pane on the screen, over nvim's default RPC socket; otherwise Termi starts nvim in a split. Markdown stays in Termi's reader. No config here is needed for that.

Interactive agents inside nvim inherit `TERMI_*`, so Claude Code hooks that write state still reach the companion.

## Other keys

`<space>` is leader. `<leader><space>` finds files, `<leader>fg` greps, `<leader>gg` opens lazygit. `gd`/`gr` go to the definition and references. `<leader>lr` renames, `<leader>la` runs code actions, `<leader>lf` formats. `]h`/`[h` move between hunks. `<C-\><C-\>` leaves terminal mode.
