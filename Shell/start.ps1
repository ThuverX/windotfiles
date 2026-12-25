# Starts this shell: stops any waku that is running, then starts waku on this folder.
#   .\start.ps1                  the real thing: the Windows taskbar is hidden while it runs, and the
#                                shell starts again by itself when it crashes
#   .\start.ps1 -Trial           leaves the Windows taskbar, the Windows key and the work area alone
#   .\start.ps1 -Autostart on    also at every sign-in; "off" takes that back, "status" says which it is
# To stop: .\stop.ps1. It puts the Windows taskbar back.
param([switch]$Trial, [ValidateSet('on', 'off', 'status')][string]$Autostart)
$ErrorActionPreference = 'Stop'
$folder = $PSScriptRoot
$helper = Join-Path $env:LOCALAPPDATA 'waku\win11-helper.exe'
$build = Join-Path $folder 'tools\helper\build.ps1'
$run = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
$name = 'win11 shell'

# waku and its arguments, as one line. Every path is in quotes.
function Get-Command-Line([switch]$Trial) {
  $waku = $env:WAKU_EXE
  if (-not $waku) { $waku = (Get-Command waku.exe -ErrorAction SilentlyContinue).Source }
  if (-not $waku) { $waku = (Get-Process waku -ErrorAction SilentlyContinue | Select-Object -First 1).Path }
  # Windows keeps waku in a folder named after its version, which is gone after an update. This name stays.
  $alias = Join-Path $env:LOCALAPPDATA 'Microsoft\WindowsApps\waku.exe'
  if ($waku -match '\\WindowsApps\\[^\\]+_[\d.]+_' -and (Test-Path $alias)) { $waku = $alias }
  if (-not $waku) { throw 'waku.exe was not found. Put it on PATH, or set WAKU_EXE to it.' }
  $line = "`"$waku`" --config-home `"$folder`" --import-path `"$folder\modules`" --font-engine=directwrite --log-file `"$folder\logs\waku.log`""
  if ($Trial) { $line += ' --no-app-bar --keep-taskbar --no-keys --no-tray' }
  return $line
}

function Set-Autostart { Set-ItemProperty $run $name "`"$helper`" guard $(Get-Command-Line)" }

if ($Autostart) {
  if ($Autostart -eq 'on') {
    & $build
    if (-not (Test-Path $run)) { New-Item $run | Out-Null }
    Set-Autostart
  } elseif ($Autostart -eq 'off') {
    Remove-ItemProperty $run $name -ErrorAction SilentlyContinue
  }
  if ((Get-ItemProperty $run -ErrorAction SilentlyContinue).$name) { 'on' } else { 'off' }
  return
}

$command = Get-Command-Line -Trial:$Trial
# When this folder has moved, signing in has to start the shell from here too.
if (-not $Trial -and (Get-ItemProperty $run -ErrorAction SilentlyContinue).$name) { Set-Autostart }
& (Join-Path $folder 'stop.ps1')
& $build
New-Item -ItemType Directory -Force (Join-Path $folder 'logs') | Out-Null
$env:WIN11_TRIAL = if ($Trial) { '1' } else { '' }
if (Test-Path $helper) {
  Start-Process $helper -ArgumentList "guard $command"
} else {
  $program, $arguments = $command.Substring(1) -split '" ', 2
  Start-Process $program -ArgumentList $arguments -WorkingDirectory (Split-Path $program)
}
Write-Host "Started. If something looks wrong, the log is $folder\logs\waku.log"
