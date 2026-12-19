# dotfiles

My configs, shared between Windows and Ubuntu (dual boot).

```
dotfiles/
├── nvim/                 Neovim config (linked into place by the install scripts)
├── wezterm/              WezTerm terminal config (Windows + Ubuntu)
├── glazewm/              Windows: GlazeWM tiling window manager config
├── zebar/                Windows: Zebar top bar (widget pack `rice`)
├── themes/               shared theme + font, set-theme.ps1 / set-font.ps1 apply them everywhere
├── install-windows.ps1   Windows: installs dependencies + links the configs (-Rice adds GlazeWM/Zebar)
├── rice.ps1              Windows: turn GlazeWM + Zebar on/off, autostart at login
└── install-ubuntu.sh     Ubuntu:  installs dependencies + links the config
```

## Setup on a new machine

### Windows

```powershell
git clone https://github.com/emunoz086/dotfiles.git $HOME\dotfiles
cd $HOME\dotfiles
Set-ExecutionPolicy -Scope Process Bypass; .\install-windows.ps1          # Neovim + WezTerm
Set-ExecutionPolicy -Scope Process Bypass; .\install-windows.ps1 -Rice    # also GlazeWM + Zebar
```

Links (directory junctions, no admin needed):
`%LOCALAPPDATA%\nvim` → `~\dotfiles\nvim`, `~\.config\wezterm` → `~\dotfiles\wezterm`,
and with `-Rice` also `~\.glzr\glazewm` → `~\dotfiles\glazewm`, `~\.glzr\zebar` → `~\dotfiles\zebar`.

### Ubuntu

```bash
git clone https://github.com/emunoz086/dotfiles.git ~/dotfiles
cd ~/dotfiles && ./install-ubuntu.sh
```

Links `~/.config/nvim` → `~/dotfiles/nvim` and `~/.config/wezterm` → `~/dotfiles/wezterm` (install WezTerm yourself on Ubuntu).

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
nvim/
├── init.lua              theme line + loads everything below
├── nvim-pack-lock.json   pinned plugin versions (same on both machines)
└── lua/
    ├── config/           options, keymaps, plugin build hooks, transparency toggle
    └── plugins/          theme, ui, search, lsp, format, completion, treesitter, cursor
```

### Changing the colorscheme

Edit the one line at the top of `nvim/init.lua`:

```lua
vim.g.theme = 'tokyonight-night'
```

Installed: `tokyonight-{night,storm,moon,day}`, `rose-pine{,-main,-moon,-dawn}`,
`catppuccin-{mocha,macchiato,frappe,latte}`, `kanagawa-{wave,dragon,lotus}`.

### Custom keymaps

| Key | Action |
|---|---|
| `<leader>tt` | toggle transparent background (remembered per machine; in WezTerm it also makes the terminal see-through) |
| `<leader>tc` | toggle smear cursor |
| `<leader>e` | toggle Neo-tree file explorer |

Leader is `<Space>`. Press it and wait to see every keymap (which-key).

### Updating plugins

`:lua vim.pack.update()`. Then commit `nvim/nvim-pack-lock.json` so the other machine gets the same versions.

## WezTerm

`wezterm/wezterm.lua`, shared by both systems. WezTerm reloads it on save.

- **Colors** follow `themes/current`, so `set-theme.ps1` recolors open terminals too.
- **Transparency** follows Neovim's `<leader>tt`: the terminal goes see-through (with blur on Windows 11) when it's on, and solid when it's off. The setting is remembered.
- **Shell** on Windows is PowerShell with `-NoLogo` (PowerShell 7 if installed), so there's no "Microsoft Windows [Version ...]" banner.
- No title bar (GlazeWM tiles it), and the tab bar only shows with 2+ tabs.

## Windows rice (GlazeWM + Zebar)

Optional: install it with `.\install-windows.ps1 -Rice`. Installing doesn't start it; use `rice.ps1`:

```powershell
.\rice.ps1 on              # start GlazeWM (it launches the Zebar bar)
.\rice.ps1 off             # stop both; windows go back to normal
.\rice.ps1 status          # what's running, and whether it autostarts
.\rice.ps1 autostart on    # also start at login (autostart off to undo)
```

Don't like it? `.\rice.ps1 autostart off`, `.\rice.ps1 off`, then uninstall with
`winget uninstall glzr-io.glazewm` and `winget uninstall glzr-io.zebar`.

### Switching themes

One command recolors GlazeWM window borders, the Zebar bar and Neovim's `vim.g.theme`:

```powershell
.\themes\set-theme.ps1                # list themes, show the current one
.\themes\set-theme.ps1 rose-pine      # switch
```

Themes: `tokyonight-{night,storm,moon}`, `rose-pine`, `rose-pine-moon`, `catppuccin-mocha`, `catppuccin-macchiato`, `kanagawa-wave`.
Add one by copying an entry in `themes/palettes.json` (name it after a Neovim colorscheme).

### Switching fonts

One command sets the font for WezTerm and the Zebar bar (Neovim uses WezTerm's font):

```powershell
.\themes\set-font.ps1                                  # current font + installed Nerd Fonts
.\themes\set-font.ps1 "FiraCode Nerd Font"             # switch family
.\themes\set-font.ps1 "FiraCode Nerd Font" -Size 12    # family + terminal size
.\themes\set-font.ps1 -Size 12                         # only the terminal size
```

The choice is saved in `themes/font.json`. WezTerm updates on its own, and Zebar is restarted.
If the other PC doesn't have that font, WezTerm falls back to JetBrainsMono Nerd Font.

### GlazeWM keys (mod = Alt)

| Key | Action |
|---|---|
| `Alt+H/J/K/L` (or arrows) | focus window left/down/up/right |
| `Alt+Shift+H/J/K/L` | move window |
| `Alt+1..9` / `Alt+Shift+1..9` | go to workspace / send window there |
| `Alt+S` / `Alt+A` / `Alt+D` | next / previous / last workspace |
| `Alt+R` | resize mode (HJKL, Esc to leave) |
| `Alt+V` | toggle tiling direction |
| `Alt+F` / `Alt+Shift+Space` / `Alt+T` | fullscreen / float / tile |
| `Alt+Enter` | Windows Terminal |
| `Alt+Shift+Q` | close window |
| `Alt+Shift+P` | pause GlazeWM |
| `Alt+B` | hide/show the bar; windows grow into its space while hidden (`glazewm/toggle-bar.ps1`) |
| `Alt+Shift+R` / `Alt+Shift+E` | reload config / quit GlazeWM |

### Bar

`zebar/rice/bar.html` (layout and modules), `styles.css` (look), `theme.css` (colors, generated by `set-theme.ps1`).
Shows workspaces, the focused window's title, clock, tiling direction, network, CPU, memory and battery.
