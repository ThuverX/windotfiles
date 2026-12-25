# Puts the shell on a new device, from this folder: gets waku, starts the shell and has it start with Windows.
# Your settings and pins come from the settings folder, so there is nothing else to do.
#   powershell -ExecutionPolicy Bypass -File .\setup.ps1
#   -Yes    does not ask before installing waku
# Running it again does no harm.
param([switch]$Yes)
$ErrorActionPreference = 'Stop'
$folder = $PSScriptRoot
if ([Environment]::OSVersion.Version.Build -lt 22000) { throw 'This shell is made for Windows 11.' }
Get-ChildItem $folder -Recurse -File -Include *.ps1 | Unblock-File -ErrorAction SilentlyContinue

function Test-Waku { [bool]($env:WAKU_EXE -or (Get-Command waku.exe -ErrorAction SilentlyContinue) -or (Get-Process waku -ErrorAction SilentlyContinue)) }
if (-not (Test-Waku)) {
  # See https://github.com/JanDeDobbeleer/waku, Install. This way Windows also keeps it up to date.
  $kind = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'arm64' } else { 'x64' }
  $from = "https://github.com/JanDeDobbeleer/waku/releases/latest/download/waku-$kind.appinstaller"
  Write-Host "waku is not here yet. It comes from $from"
  if (-not $Yes -and (Read-Host 'Install it? (y/n)') -notmatch '^[yj]') { Write-Host 'Nothing was changed.'; return }
  Add-AppxPackage -AppInstallerFile $from
  if (-not (Test-Waku)) { throw 'waku was installed, but this window does not know it yet. Open a new one and run this again.' }
}
& (Join-Path $folder 'start.ps1')
if ((& (Join-Path $folder 'start.ps1') -Autostart on) -ne 'on') { Write-Warning 'It could not be set to start with Windows. Try Settings, System in the shell.' }
Write-Host "Done. Settings that are only for this device: right-click the taskbar, Taskbar settings, System."
