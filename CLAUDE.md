# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This is a modern Neovim configuration using lazy.nvim for plugin management and Lua for all configuration. The setup emphasizes AI-assisted development through Sidekick.nvim (Copilot LSP + CLI) and includes comprehensive LSP, debugging, and UI management capabilities.

## Architecture

### Core Structure

```
init.lua              # Entry point: leader keys, core options, lazy.nvim bootstrap
lua/
  ├── utils/
  │   └── ui.lua     # Window management utilities and AI terminal control
  └── plugins/       # Lazy.nvim auto-loads all *.lua files here
      ├── ai.lua        # Sidekick.nvim (Copilot NES + AI CLI)
      ├── lsp.lua       # LSP configuration with Mason
      ├── layout.lua    # Edgy.nvim (sidebar/window management)
      ├── term_tasks.lua # ToggleTerm + AI CLI shortcuts
      ├── files.lua     # Neo-tree, Telescope, Trouble
      ├── dap.lua       # Debugging (DAP + Python support)
      ├── cmp.lua       # Completion engine
      ├── ui.lua        # Theme, statusline, notifications
      ├── editing.lua   # Treesitter, Comment, Surround
      ├── format.lua    # Conform.nvim formatting
      ├── git.lua       # Git integration
      ├── cmake.lua     # CMake support
      └── smart-splits.lua # Window navigation
```

### Key Design Patterns

**Plugin Loading**: All files in `lua/plugins/` are automatically imported by lazy.nvim (line 96 in init.lua: `spec = { { import = "plugins" } }`).

**Window Management**: Custom `utils.ui.next_real_window()` skips auxiliary windows (sidebars, floating, terminals #97-101) when cycling through code windows. Used throughout for `<C-w>w` mappings.

**Multi-Terminal System**: Five dedicated terminals (#97-101) for different tasks:
- #97 (AI): AI CLI tools (Claude, Gemini, LLM, aider)
- #98 (Shell): General shell commands
- #99 (Build): Build/compile tasks
- #100 (Test): Test execution
- #101 (Logs): Log monitoring

All terminals are managed through `utils.ui` module and integrated with Edgy.nvim right sidebar. Toggle individual terminals with `<leader>t1` through `<leader>t5`. Navigate between open terminals using `]a` / `[a` in the Edgy sidebar.

**WSL Support**: Detects WSL environment and configures win32yank clipboard bridge (init.lua:37-46, layout.lua:16-23).

**LSP Strategy**: Uses Neovim 0.11+ native `vim.lsp.config()` and `vim.lsp.enable()` API when available, falls back to traditional lspconfig setup for 0.10.x.

## Common Development Commands

### Running and Testing

This is a Neovim configuration, not a project with tests. To test changes:
```bash
# Launch Neovim to test configuration
nvim

# Check plugin status
:Lazy

# Update all plugins
:Lazy update

# Check LSP servers
:Mason

# Verify Treesitter parsers
:TSUpdate
```

### Plugin Management

```vim
" Open plugin manager
:Lazy

" Update all plugins (also regenerates lazy-lock.json)
:Lazy update

" Install missing plugins
:Lazy install

" Clean removed plugins
:Lazy clean
```

### LSP Management

```vim
" Open Mason (LSP/DAP/formatter installer)
:Mason

" Check LSP status for current buffer
:LspInfo

" Restart LSP client
:LspRestart
```

## Development Workflow

### Adding New Plugins

1. Create a new file in `lua/plugins/` or add to an existing one
2. Follow lazy.nvim spec format: return a table of plugin specs
3. Lazy.nvim will auto-detect and load the plugin on next startup
4. No need to modify init.lua

Example:
```lua
-- lua/plugins/mynewplugin.lua
return {
  {
    "author/plugin-name",
    event = "VeryLazy",  -- or cmd, keys, ft, etc.
    opts = {
      -- plugin options
    },
  },
}
```

### Modifying LSP Configuration

LSP servers are configured in `lua/plugins/lsp.lua` using dual API support:

- **Neovim 0.11+**: Uses `vim.lsp.config()` and `vim.lsp.enable()`
- **Neovim 0.10**: Falls back to traditional `lspconfig[server].setup()`

To add a new LSP server:
1. Add to `ensure_installed` list in mason-lspconfig setup (line 29-47)
2. Add configuration in both API branches (lines 73-149 for 0.11+, 150-175 for 0.10)

### AI Integration Points

**Sidekick.nvim** (requires Neovim 0.11.2+):
- NES (Next Edit Suggestion): `<Tab>` in Normal mode to jump/apply edits
- AI CLI: `<leader>aa` toggle, `<leader>ac` for Claude
- Requires Copilot LSP (auto-installed via Mason)

**Multi-Terminal System** (ToggleTerm #97-101):
- `<leader>t1`: AI Terminal (#97) - AI CLI tools
- `<leader>t2`: Shell Terminal (#98) - General shell
- `<leader>t3`: Build Terminal (#99) - Build/compile tasks
- `<leader>t4`: Test Terminal (#100) - Test execution
- `<leader>t5`: Logs Terminal (#101) - Log monitoring

**AI CLI Shortcuts** (send to AI Terminal):
- `<leader>aC`: Claude Code ACP (`npx @zed-industries/claude-code-acp`)
- `<leader>aG`: Gemini CLI with ACP
- `<leader>aL`: LLM CLI chat
- `<leader>aA`: aider

**Terminal Navigation**:
- `]a` / `[a`: Cycle through open terminals in Edgy sidebar
- All terminals managed in right sidebar, auto-open on screens >120 columns

### Window/Layout Management

**Edgy.nvim** manages the right sidebar with multiple terminals (#97-101):
- Auto-opens on screens >120 columns
- Auto-closes on screens <120 columns
- Size: 22% of screen width, minimum 32 columns

**Window Navigation**:
- `<C-w>w` / `<C-w><C-w>`: Cycle through code windows (skips sidebars/floats)
- Custom logic in `utils.ui.is_aux_win()` defines which windows to skip

### Buffer Management

**Buffer Navigation** (already configured):
- `<S-h>`: Previous buffer
- `<S-l>`: Next buffer
- `<leader>fb`: Telescope buffer picker (search/jump)

**Buffer Operations**:
- `<leader>bd`: Close current buffer (keep window)
- `<leader>bD`: Force close buffer (unsaved changes)
- `<leader>bo`: Close all other buffers (keep current)
- `<leader>bb`: Buffer picker (Telescope)

**Tab Management**:
- `gt`: Next tab
- `gT`: Previous tab
- `<leader>tn`: New tab
- `<leader>tc`: Close tab

**Window Navigation** (smart-splits.nvim):
- `<C-h>`: Move to left window
- `<C-j>`: Move to down window
- `<C-k>`: Move to up window
- `<C-l>`: Move to right window
- `<A-h/j/k/l>`: Resize windows

### Debugging Setup

**DAP configuration** (lua/plugins/dap.lua):
- Python: Auto-detects debugpy from venv/conda/Mason/uv
- C/C++: codelldb (via Mason)
- Go: delve (via Mason)

Key mappings:
- `<F5>`: Continue
- `<F9>`: Toggle breakpoint
- `<F10>`: Step over
- `<F11>`: Step into

### Clipboard Handling

**WSL environments**: Automatically uses win32yank bridge for clipboard integration (detected via `vim.fn.has("wsl")`). Regular environments use `clipboard=unnamedplus`.

## Important Conventions

### File Organization
- **One plugin per file or grouped by category**: Keeps plugin configs isolated and maintainable
- **Utils module**: Shared functionality goes in `lua/utils/` (currently only ui.lua)
- **No nested plugin directories**: Lazy.nvim imports flat from `lua/plugins/*.lua`

### Window Filtering
When adding new sidebar/auxiliary windows, update `utils.ui.is_aux_win()` to include their filetype so window cycling works correctly. Currently filters:
- Sidebars: neo-tree, Outline, help, qf, Trouble
- Terminals: ToggleTerm #97-101
- AI tools: Avante, codecompanion

### Multi-Terminal Management
The terminal system uses ToggleTerm instances #97-101. To add more terminals:
1. Add entry to `M.terminal_names` in `utils.ui.lua`
2. Update range check in `is_aux_win()` function
3. Add Edgy sidebar entry in `layout.lua`
4. Add keymap in `init.lua`

### Korean Comments
Many comments are in Korean (원문) - this is intentional for the original author's workflow. When modifying, maintain or translate appropriately.

### Performance Settings
- `splitkeep = "screen"`: Reduces text jumping during window splits (Edgy recommendation)
- `laststatus = 3`: Global statusline (Edgy recommendation)
- `winminwidth/height = 1`: Prevents E36 space errors on small screens
- Disabled builtin plugins: gzip, tarPlugin, zipPlugin, etc. (init.lua:100-110)

## Version Requirements

- **Neovim**: 0.10.0+ (0.11.2+ for Sidekick.nvim NES feature)
- **Lazy.nvim**: Stable branch
- **Git**: Required for plugin installation
- **Build tools**: make, gcc/clang (for telescope-fzf-native, Treesitter parsers)
- **External tools**: win32yank (WSL only), Mason-managed LSPs/formatters

## Key Dependencies

- **lazy.nvim**: Plugin manager
- **mason.nvim**: LSP/DAP/formatter installer
- **nvim-lspconfig**: LSP client configurations
- **nvim-treesitter**: Syntax highlighting and AST
- **telescope.nvim**: Fuzzy finder
- **nvim-cmp**: Completion engine
- **edgy.nvim**: Window layout management
- **sidekick.nvim**: AI integration (Copilot + CLI)
