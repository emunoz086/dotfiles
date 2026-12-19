# ============================================================
# Windows setup for this repo: Neovim, WezTerm, GlazeWM (tiling WM) and Zebar (bar).
#
#   1. Installs dependencies with winget (skips anything already installed)
#   2. Links configs into place with directory junctions (no admin needed):
#        %LOCALAPPDATA%\nvim  -> <this repo>\nvim
#        ~\.config\wezterm   -> <this repo>\wezterm
#        ~\.glzr\glazewm     -> <this repo>\glazewm
#        ~\.glzr\zebar       -> <this repo>\zebar
#
# Run from PowerShell (not as admin):
#   Set-ExecutionPolicy -Scope Process Bypass; .\install-windows.ps1
# ============================================================
$ErrorActionPreference = 'Stop'

# winget id               why the config needs it
$packages = [ordered]@{
  'Neovim.Neovim'                     = 'Neovim itself (0.12+ for vim.pack)'
  'Git.Git'                           = 'vim.pack downloads plugins with git'
  'BurntSushi.ripgrep.MSVC'           = 'Telescope live grep (<leader>sg)'
  'sharkdp.fd'                        = 'Telescope fast file search (<leader>sf)'
  'OpenJS.NodeJS.LTS'                 = 'Mason needs npm for some language servers'
  'tree-sitter.tree-sitter-cli'       = 'nvim-treesitter (main branch) builds parsers with it'
  'BrechtSanders.WinLibs.POSIX.UCRT'  = 'gcc: compiles treesitter parsers'
  'ezwinports.make'                   = 'make: builds telescope-fzf-native'
  'DEVCOM.JetBrainsMonoNerdFont'      = 'Nerd Font for icons (Neovim and the Zebar bar)'
  'wez.wezterm'                       = 'WezTerm terminal'
  'glzr-io.glazewm'                   = 'GlazeWM tiling window manager'
  'glzr-io.zebar'                     = 'Zebar status bar (GlazeWM starts it)'
}

# If the program is already on PATH (installed some other way), don't install a second copy
$commands = @{
  'Neovim.Neovim' = 'nvim'; 'Git.Git' = 'git'; 'BurntSushi.ripgrep.MSVC' = 'rg'; 'sharkdp.fd' = 'fd'
  'OpenJS.NodeJS.LTS' = 'node'; 'tree-sitter.tree-sitter-cli' = 'tree-sitter'
  'BrechtSanders.WinLibs.POSIX.UCRT' = 'gcc'; 'ezwinports.make' = 'make'
}

function Test-WingetInstalled([string]$id) {
  if ($commands.Contains($id) -and (Get-Command $commands[$id] -ErrorAction SilentlyContinue)) { return $true }
  $out = winget list --id $id -e --accept-source-agreements 2>$null | Out-String
  return $out -match [regex]::Escape($id)
}

Write-Host "`n== Installing dependencies ==" -ForegroundColor Cyan
foreach ($id in $packages.Keys) {
  if (Test-WingetInstalled $id) {
    Write-Host "  [skip] $id (already installed)" -ForegroundColor DarkGray
    continue
  }
  Write-Host "  [install] $id  -- $($packages[$id])"
  winget install --id $id -e --silent --accept-package-agreements --accept-source-agreements
  if ($LASTEXITCODE -ne 0) { Write-Warning "winget failed for $id (exit $LASTEXITCODE); continuing" }
}

# Many of these add themselves to PATH; refresh this session so the checks below see them.
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
            [Environment]::GetEnvironmentVariable('Path', 'User')

Write-Host "`n== Linking configs ==" -ForegroundColor Cyan

# Point $target at $source with a junction. Anything already at $target that
# isn't that link gets moved aside to <target>.bak-<timestamp>.
function Set-ConfigLink([string]$source, [string]$target) {
  if (-not (Test-Path $source)) {
    Write-Warning "$source doesn't exist; leaving $target alone"
    return
  }
  $existing = Get-Item $target -Force -ErrorAction SilentlyContinue
  if ($existing -and $existing.LinkType -and ($existing.Target -contains $source)) {
    Write-Host "  [skip] $target already links to $source" -ForegroundColor DarkGray
    return
  }
  if ($existing) {
    $backup = "$target.bak-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
    Write-Host "  Moving existing $target -> $backup"
    Move-Item $target $backup
  }
  New-Item -ItemType Directory -Force (Split-Path $target -Parent) | Out-Null
  New-Item -ItemType Junction -Path $target -Target $source | Out-Null
  Write-Host "  Linked $target -> $source"
}

$glzr = Join-Path $HOME '.glzr'
Set-ConfigLink (Join-Path $PSScriptRoot 'nvim')    (Join-Path $env:LOCALAPPDATA 'nvim')
Set-ConfigLink (Join-Path $PSScriptRoot 'wezterm') (Join-Path $HOME '.config\wezterm')
Set-ConfigLink (Join-Path $PSScriptRoot 'glazewm') (Join-Path $glzr 'glazewm')
Set-ConfigLink (Join-Path $PSScriptRoot 'zebar')   (Join-Path $glzr 'zebar')

Write-Host "`n== Check ==" -ForegroundColor Cyan
foreach ($exe in 'nvim', 'git', 'rg', 'fd', 'node', 'tree-sitter', 'gcc', 'make') {
  if (Get-Command $exe -ErrorAction SilentlyContinue) {
    Write-Host "  [ok] $exe" -ForegroundColor Green
  } else {
    Write-Host "  [missing] $exe  (open a new terminal; if still missing, install it manually)" -ForegroundColor Yellow
  }
}

Write-Host @"

Done. Next steps:
  1. Set your terminal font to 'JetBrainsMono Nerd Font'
     (Windows Terminal: Settings > your profile > Appearance > Font face).
  2. Open a NEW terminal and run: nvim
     The first launch downloads all plugins; restart nvim once it finishes.
  3. Start GlazeWM from the Start menu (it launches the Zebar bar).
     Alt+Shift+E quits it, Alt+Shift+R reloads the config.
  4. Switch colors for GlazeWM, Zebar and Neovim together:
     .\themes\set-theme.ps1 rose-pine     (no argument lists the themes)
"@
