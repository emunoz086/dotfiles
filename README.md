# dotfiles

My configs, shared between Windows and Ubuntu (dual boot).

```
dotfiles/
├── neovim/               Neovim config (linked into place by the install scripts)
├── install-windows.ps1   Windows: installs dependencies + links the config
└── install-ubuntu.sh     Ubuntu:  installs dependencies + links the config
```

## Setup on a new machine

### Windows

```powershell
git clone https://github.com/emunoz086/dotfiles.git $HOME\dotfiles
cd $HOME\dotfiles
Set-ExecutionPolicy -Scope Process Bypass; .\install-windows.ps1
```

Links `%LOCALAPPDATA%\nvim` → `~\dotfiles\neovim` (a directory junction, no admin needed).

### Ubuntu

```bash
git clone https://github.com/emunoz086/dotfiles.git ~/dotfiles
cd ~/dotfiles && ./install-ubuntu.sh
```

Links `~/.config/nvim` → `~/dotfiles/neovim`.

Both scripts back up an existing config folder before linking, skip anything already installed, and can be re-run safely.
Afterwards set your terminal font to **JetBrainsMono Nerd Font** and run `nvim`; the first launch downloads the plugins.

### What gets installed

| Tool | Why |
|---|---|
| Neovim 0.12+ | needed for the built-in `vim.pack` plugin manager |
| git | downloads plugins |
| ripgrep, fd | Telescope grep / file search |
| gcc, make | compile treesitter parsers and telescope-fzf-native |
| tree-sitter CLI | nvim-treesitter (main branch) uses it to build parsers |
| Node.js / npm | some Mason language servers need it |
| JetBrainsMono Nerd Font | icons |
| xclip / wl-clipboard (Ubuntu) | system clipboard |

## Neovim

Based on kickstart.nvim, split into modules:

```
neovim/
├── init.lua              theme line + loads everything below
├── nvim-pack-lock.json   pinned plugin versions (same on both machines)
└── lua/
    ├── config/           options, keymaps, plugin build hooks, transparency toggle
    └── plugins/          theme, ui, search, lsp, format, completion, treesitter, cursor
```

### Changing the colorscheme

Edit the one line at the top of `neovim/init.lua`:

```lua
vim.g.theme = 'tokyonight-night'
```

Installed: `tokyonight-{night,storm,moon,day}`, `rose-pine{,-main,-moon,-dawn}`,
`catppuccin-{mocha,macchiato,frappe,latte}`, `kanagawa-{wave,dragon,lotus}`.

### Custom keymaps

| Key | Action |
|---|---|
| `<leader>tt` | toggle transparent background (remembered per machine) |
| `<leader>tc` | toggle smear cursor |
| `<leader>e` | toggle Neo-tree file explorer |

Leader is `<Space>`. Press it and wait to see every keymap (which-key).

### Updating plugins

`:lua vim.pack.update()`. Then commit `neovim/nvim-pack-lock.json` so the other machine gets the same versions.
