# Neovim

Personal Neovim config for macOS, based on Kickstart. The default `rex`
colourscheme uses Neon Arcade for dark backgrounds and Merino Light for light
backgrounds. Use `:colorscheme kanagawa-dragon` for the alternate theme and
`:colorscheme rex` to switch back.

## Setup

This config requires Neovim 0.13 or later.

This config is a submodule of the dotfiles repo. On a new Mac, clone the dotfiles
with submodules and follow the Homebrew, Stow and mise steps in the
[dotfiles install guide](https://github.com/wiigg/dotfiles#install).
Stow links this directory to `~/.config/nvim`.

Start `nvim` and let the plugins, tools and Tree-sitter parsers install.
The Zsh parser provides highlighting for files such as `.zshrc`. Use `:Lazy` to
inspect plugins, `:Mason` for language servers and tools, and `:checkhealth` to
diagnose setup problems.

## Keymaps

Space is the leader. Press it to see the available mappings. File search and
grep include dotfiles, respect ignore files and skip `.git`.

| Keys | Action |
| --- | --- |
| `<leader>sf` / `<leader>sg` | Find files / search file contents. |
| `<leader>s/` | Search the saved contents of open files on disk. |
| `<leader>/` | Search the current buffer, including unsaved edits. |
| `<leader>sn` / `<leader><leader>` | Find config files / switch buffers. |
| `<leader>e` | Reveal the current file, or open its parent for a new file. |
| `]c` / `[c` | Jump to the next / previous Git hunk or diff change. |
| `<leader>hp` | Preview the Git hunk under the cursor. |
| `grd` / `grr` | Go to a definition / find references. |
| `<leader>th` | Toggle inlay hints in this buffer when supported. |
| `<leader>f` | Format the current buffer. |

The explorer opens the working directory for unnamed buffers or missing parents.
Use `Ctrl+w` then `h`, `j`, `k` or `l` for Neovim splits. In Rex, use
`Ctrl+h/j/k/l` for terminal panes.

## Formatting

On save, Conform runs StyLua for Lua, Ruff import sorting and formatting for
Python, and `gofumpt` followed by `goimports` for Go. An attached language server
can format when no configured formatter is available. C and C++ use manual
formatting.

JavaScript and TypeScript files (including JSX and TSX) get automatic import
sorting and formatting only when Conform finds a Biome config. Without one,
saving leaves the file as written. Press `<leader>f` to run Biome manually.
Use `:ConformInfo` to see which tools are available for the current buffer.

## Markdown linting

When you open a Markdown file, leave insert mode or save, `markdownlint-cli2`
checks the current editable buffer using the nearest config in its directory
or a parent. Neovim ignores project file globs to keep other files untouched.
