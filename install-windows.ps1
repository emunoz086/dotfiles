# ============================================================
# Windows setup for the Neovim config in this repo.
#
#   1. Installs dependencies with winget (skips anything already installed)
#   2. Links %LOCALAPPDATA%\nvim -> <this repo>\neovim  (a directory junction, no admin needed)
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
  'DEVCOM.JetBrainsMonoNerdFont'      = 'Nerd Font for icons'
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

Write-Host "`n== Linking config ==" -ForegroundColor Cyan
$repoNvim = Join-Path $PSScriptRoot 'neovim'
$target   = Join-Path $env:LOCALAPPDATA 'nvim'

$existing = Get-Item $target -Force -ErrorAction SilentlyContinue
if ($existing -and $existing.LinkType -and ($existing.Target -contains $repoNvim)) {
  Write-Host "  [skip] $target already links to $repoNvim" -ForegroundColor DarkGray
} else {
  if ($existing) {
    $backup = "$target.bak-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
    Write-Host "  Moving existing $target -> $backup"
    Move-Item $target $backup
  }
  New-Item -ItemType Junction -Path $target -Target $repoNvim | Out-Null
  Write-Host "  Linked $target -> $repoNvim"
}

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
"@
