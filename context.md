# Context map

Read this map, then relevant domain context only. Follow ancestor AGENTS.md instructions. Do not recursively load every link.

| Scope | Context | Language | Decisions |
|---|---|---|---|
| Repository | This file | [Domain language](docs/Language.md) | [ADRs](docs/adr/README.md) |

Add one row per business domain when needed, pointing to its local context.md. Domain files own purpose, boundaries, contracts, test commands and links to active specs. Technical packages link to owning domain; they do not duplicate its definitions. Shared contracts have one owner.

Small repo: describe purpose, boundaries and validation here. Split only when independent domains need separate loading.

Explicit bootstrap request: `Bootstrap project context using .galicia/context-workflow.md`. Setup never infers project history. Capture settled consequential rationale in ADRs; skip implementation facts recoverable from code.

## Active changes

Link relevant [specs](docs/specs/README.md). Completed changes retain durable rationale through ADRs. No automatic deletion.

## Purpose

Personal Neovim config (public). Minimum Neovim 0.13: `init.lua` stops with an error on older versions, so 0.13 APIs can be used freely. lazy.nvim.

- `init.lua` loads `lua/config/*`, `lua/termi.lua`, `lua/agents/` and `lua/plugins/*`.
- `lua/agents/` runs the installed `claude`, `codex` and `grok` CLIs. It must never read, store or forward credentials.
- `lua/termi.lua` reads `~/.config/termi/settings` and writes agent state to `$TERMI_STATE_DIR/$TERMI_TAB`.
- Public repo: no secrets, tokens, emails or machine paths.

Validation: `stylua --check .` (defaults, no config file) and `nvim --headless +qa` with no errors.
