# GEMINI.md

This file provides guidance to Gemini when working with this Neovim configuration.

## Project Overview

This is a modern Neovim configuration that uses Lua for all settings and `lazy.nvim` for plugin management. The configuration is highly structured, with a focus on providing a productive development environment, including features for AI-assisted development, comprehensive LSP and debugging support, and an advanced window and terminal management system.

### Core Technologies & Architecture

*   **Plugin Manager**: `lazy.nvim` is used for all plugin management. The configuration for `lazy.nvim` is located in `init.lua`.
*   **Configuration Language**: The entire configuration is written in Lua.
*   **Main Entrypoint**: `init.lua` serves as the main entry point. It sets up global options, keymaps, and bootstraps `lazy.nvim`.
*   **Plugin Structure**: All plugin configurations are located in the `lua/plugins/` directory. Each `.lua` file in this directory is automatically loaded by `lazy.nvim`.
*   **Utility Modules**: Shared functions are located in `lua/utils/`, such as `lua/utils/ui.lua` for window and terminal management.
*   **AI Integration**: The configuration integrates AI tools through the `Sidekick.nvim` plugin and a multi-terminal setup for easy access to AI command-line tools.
*   **Window Management**: `edgy.nvim` is used for managing a sidebar with multiple terminals. Custom logic is in place to cycle through code windows while skipping auxiliary windows like sidebars and terminals.

## Building and Running

This is a Neovim configuration, so there is no traditional build process. To use or test the configuration, simply launch Neovim.

### Common Commands

*   **Launch Neovim**:
    ```bash
    nvim
    ```
*   **Plugin Management (via `lazy.nvim`):**
    *   Open the `lazy.nvim` interface: `:Lazy`
    *   Update all plugins: `:Lazy update`
    *   Install missing plugins: `:Lazy install`
    *   Clean up removed plugins: `:Lazy clean`
*   **LSP and Tooling Management (via `mason.nvim`):**
    *   Open the Mason interface to manage LSP servers, formatters, and debug adapters: `:Mason`
    *   Check the status of LSP servers for the current buffer: `:LspInfo`
*   **Treesitter Management:**
    *   Update Treesitter parsers: `:TSUpdate`

## Development Conventions

### Adding a New Plugin

1.  Create a new `.lua` file in the `lua/plugins/` directory.
2.  In the new file, return a table containing the plugin's specification according to the `lazy.nvim` format.
3.  `lazy.nvim` will automatically detect and load the new plugin on the next startup.

**Example (`lua/plugins/new-plugin.lua`):**
```lua
return {
  {
    "author/plugin-name",
    event = "VeryLazy", -- Or other events like `cmd`, `keys`, `ft`
    opts = {
      -- Plugin options go here
    },
  },
}
```

### Modifying LSP Configuration

LSP servers are configured in `lua/plugins/lsp.lua`. To add a new LSP server:

1.  Add the server to the `ensure_installed` list within the `mason-lspconfig` setup.
2.  Add the server's configuration to the `lspconfig` setup section.

### Window and Terminal Management

*   The configuration uses a sophisticated system to manage windows and terminals. The `utils.ui.is_aux_win()` function is used to identify auxiliary windows (like sidebars, floating windows, and terminals) so they can be skipped when cycling through windows with `<C-w>w`.
*   A multi-terminal system is implemented using `ToggleTerm`, with dedicated terminals for AI, shell, build, test, and logs. These are managed in the `edgy.nvim` sidebar. Keymaps for accessing these terminals are defined in `init.lua`.

### File Organization

*   Plugin configurations are kept modular, either one plugin per file or grouped by category within the `lua/plugins/` directory.
*   Shared functionality is placed in the `lua/utils/` directory to be reused across different parts of the configuration.
