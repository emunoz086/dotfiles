# ============================================================
# Show/hide the Zebar bar and move windows to make room for it.
# Bound to Alt+B in config.yaml; GlazeWM also runs `toggle-bar.ps1 on` at startup.
#
#   toggle-bar.ps1           toggle
#   toggle-bar.ps1 on        bar shown, windows start below it
#   toggle-bar.ps1 off       bar hidden, windows go up to the screen edge
#
# How: GlazeWM can't change gaps while running, so this rewrites the
# `outer_gap.top` line tagged `# bar:top` in config.yaml and reloads GlazeWM.
# ============================================================
param([ValidateSet('toggle', 'on', 'off')][string]$Mode = 'toggle')

# Top gap with the bar shown: Zebar widget height (30px, zebar/rice/zpack.json) + 4px.
$topWithBar    = '34px'
# Top gap with the bar hidden: same as the other outer gaps.
$topWithoutBar = '4px'

$configPath = Join-Path $PSScriptRoot 'config.yaml'
$glazeCli   = Join-Path $env:ProgramFiles 'glzr.io\GlazeWM\cli\glazewm.exe'
$zebarExe   = Join-Path $env:ProgramFiles 'glzr.io\Zebar\zebar.exe'

$barRunning = [bool](Get-Process zebar -ErrorAction SilentlyContinue)
$show = switch ($Mode) { 'on' { $true } 'off' { $false } default { -not $barRunning } }

function Set-TopGap([string]$value) {
  $text = [IO.File]::ReadAllText($configPath)
  $new  = [regex]::Replace($text, "(?m)^(\s*top:\s*)'[^']*'(\s*# bar:top)", "`${1}'$value'`${2}")
  if ($new -ne $text) {
    [IO.File]::WriteAllText($configPath, $new, (New-Object System.Text.UTF8Encoding $false))
  }
  if (Test-Path $glazeCli) { & $glazeCli command wm-reload-config | Out-Null }
}

if ($show) {
  Set-TopGap $topWithBar
  if (-not $barRunning) { Start-Process $zebarExe }
} else {
  if ($barRunning) { Stop-Process -Name zebar -Force }
  Set-TopGap $topWithoutBar
}
