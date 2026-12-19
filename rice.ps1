# ============================================================
# Turn the tiling setup (GlazeWM + Zebar bar) on or off.
#
#   .\rice.ps1 on              start GlazeWM (it starts the Zebar bar)
#   .\rice.ps1 off             stop both; your windows go back to normal
#   .\rice.ps1 status          show what's running and whether it autostarts
#   .\rice.ps1 autostart on    also start GlazeWM when you log in
#   .\rice.ps1 autostart off   stop starting it at login
#
# Needs GlazeWM installed and linked: .\install-windows.ps1 -Rice
# ============================================================
param(
  [Parameter(Position = 0)][ValidateSet('on', 'off', 'status', 'autostart')][string]$Action = 'status',
  [Parameter(Position = 1)][ValidateSet('on', 'off')][string]$Value
)
$ErrorActionPreference = 'Stop'

$glazeExe = Join-Path $env:ProgramFiles 'glzr.io\GlazeWM\glazewm.exe'
$glazeCli = Join-Path $env:ProgramFiles 'glzr.io\GlazeWM\cli\glazewm.exe'
$runKey   = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
$runName  = 'GlazeWM'

function Test-Running([string]$name) { [bool](Get-Process $name -ErrorAction SilentlyContinue) }
function Test-Autostart { [bool](Get-ItemProperty $runKey -Name $runName -ErrorAction SilentlyContinue) }

function Assert-Installed {
  if (-not (Test-Path $glazeExe)) {
    throw "GlazeWM isn't installed. Run: .\install-windows.ps1 -Rice"
  }
  if (-not (Test-Path (Join-Path $HOME '.glzr\glazewm'))) {
    Write-Warning "~\.glzr\glazewm isn't linked to this repo, so GlazeWM will use its default config. Run: .\install-windows.ps1 -Rice"
  }
}

function Show-Status {
  $on = { param($b) if ($b) { 'on' } else { 'off' } }
  Write-Host "  GlazeWM:   $(& $on (Test-Running 'glazewm'))"
  Write-Host "  Zebar bar: $(& $on (Test-Running 'zebar'))"
  Write-Host "  Autostart: $(& $on (Test-Autostart))"
}

switch ($Action) {
  'on' {
    Assert-Installed
    if (Test-Running 'glazewm') {
      Write-Host 'GlazeWM is already running.' -ForegroundColor DarkGray
    } else {
      Start-Process $glazeExe
      Start-Sleep -Seconds 3 # give GlazeWM time to launch Zebar before the status below
      Write-Host 'GlazeWM started (it launches the Zebar bar). Alt+Shift+E or .\rice.ps1 off to stop.' -ForegroundColor Green
    }
  }
  'off' {
    if (Test-Running 'glazewm') {
      # Clean exit: GlazeWM shows every window again and its shutdown command closes Zebar.
      if (Test-Path $glazeCli) { & $glazeCli command wm-exit | Out-Null }
      Start-Sleep -Seconds 2
      if (Test-Running 'glazewm') { Stop-Process -Name glazewm -Force }
    }
    if (Test-Running 'zebar') { Stop-Process -Name zebar -Force }
    Write-Host 'GlazeWM and Zebar are off.' -ForegroundColor Green
    if (Test-Autostart) { Write-Host '  (Autostart is still on; .\rice.ps1 autostart off to stop it starting at login.)' }
  }
  'autostart' {
    if (-not $Value) { throw 'Use: .\rice.ps1 autostart on   or   .\rice.ps1 autostart off' }
    if ($Value -eq 'on') {
      Assert-Installed
      Set-ItemProperty $runKey -Name $runName -Value "`"$glazeExe`""
      Write-Host 'GlazeWM will start when you log in.' -ForegroundColor Green
    } else {
      Remove-ItemProperty $runKey -Name $runName -ErrorAction SilentlyContinue
      Write-Host "GlazeWM won't start at login anymore." -ForegroundColor Green
    }
  }
}

Show-Status
