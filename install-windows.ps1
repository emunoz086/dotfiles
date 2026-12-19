# ============================================================
# Windows setup for this repo.
#
#   .\install-windows.ps1          core: Neovim + WezTerm (and their tools)
#   .\install-windows.ps1 -Rice    core + GlazeWM (tiling WM) + Zebar (bar)
#
#   1. Installs dependencies with winget (skips anything already installed)
#   2. Links configs into place with directory junctions (no admin needed):
#        %LOCALAPPDATA%\nvim  -> <this repo>\nvim
#        ~\.config\wezterm   -> <this repo>\wezterm
#        ~\.glzr\glazewm     -> <this repo>\glazewm   (-Rice only)
#        ~\.glzr\zebar       -> <this repo>\zebar     (-Rice only)
#
# Installing the rice doesn't start it. Turn it on/off with .\rice.ps1
#
# Run from PowerShell (not as admin):
#   Set-ExecutionPolicy -Scope Process Bypass; .\install-windows.ps1
# ============================================================
param(
  # Also install and link GlazeWM + Zebar.
  [switch]$Rice
)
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
  'DEVCOM.JetBrainsMonoNerdFont'      = 'Nerd Font for icons (Neovim, WezTerm, the Zebar bar)'
  'wez.wezterm'                       = 'WezTerm terminal'
}
if ($Rice) {
  $packages['glzr-io.glazewm'] = 'GlazeWM tiling window manager'
  $packages['glzr-io.zebar']   = 'Zebar status bar (GlazeWM starts it)'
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

Write-Host "`n== Installing dependencies$(if ($Rice) { ' (with rice)' }) ==" -ForegroundColor Cyan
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

Set-ConfigLink (Join-Path $PSScriptRoot 'nvim')    (Join-Path $env:LOCALAPPDATA 'nvim')
Set-ConfigLink (Join-Path $PSScriptRoot 'wezterm') (Join-Path $HOME '.config\wezterm')
if ($Rice) {
  $glzr = Join-Path $HOME '.glzr'
  Set-ConfigLink (Join-Path $PSScriptRoot 'glazewm') (Join-Path $glzr 'glazewm')
  Set-ConfigLink (Join-Path $PSScriptRoot 'zebar')   (Join-Path $glzr 'zebar')
}

Write-Host "`n== Check ==" -ForegroundColor Cyan
foreach ($exe in 'nvim', 'git', 'rg', 'fd', 'node', 'tree-sitter', 'gcc', 'make') {
  if (Get-Command $exe -ErrorAction SilentlyContinue) {
    Write-Host "  [ok] $exe" -ForegroundColor Green
  } else {
    Write-Host "  [missing] $exe  (open a new terminal; if still missing, install it manually)" -ForegroundColor Yellow
  }
}

$riceSteps = if ($Rice) {
@"
  3. Try the tiling setup (GlazeWM + Zebar bar):
       .\rice.ps1 on        start it      .\rice.ps1 off     stop it
       .\rice.ps1 autostart on            also start it when you log in
"@
} else {
@"
  3. Want the tiling setup (GlazeWM + Zebar bar) too? Run:
       .\install-windows.ps1 -Rice
"@
}

Write-Host @"

Done. Next steps:
  1. Open WezTerm (already set to 'JetBrainsMono Nerd Font').
  2. Run: nvim
     The first launch downloads all plugins; restart nvim once it finishes.
$riceSteps
  4. Switch colors for WezTerm, Neovim (and GlazeWM/Zebar) together:
     .\themes\set-theme.ps1 rose-pine     (no argument lists the themes)
"@
