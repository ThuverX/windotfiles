# Loads the code in this folder into the waku that is running, without closing it.
#   .\reload.ps1                         after changing files here
#   .\reload.ps1 -Zip <path to a zip>    puts a new version in this folder first; your logs and
#                                        your settings stay
# It starts the shell again instead when a reload would not be enough: when waku runs another folder,
# or when the helper changed.
param([string]$Zip)
$ErrorActionPreference = 'Stop'
$folder = $PSScriptRoot

if ($Zip) {
  $fresh = Join-Path ([IO.Path]::GetTempPath()) "win11-$([Guid]::NewGuid().ToString('N'))"
  Expand-Archive -LiteralPath $Zip -DestinationPath $fresh
  try {
    # The folder in it is called win11, or Shell in a dotfiles repository.
    $new = 'win11', 'Shell' | ForEach-Object { Join-Path $fresh $_ } | Where-Object { Test-Path (Join-Path $_ 'shell.qml') } | Select-Object -First 1
    if (-not $new) { throw "There is no win11 shell in $Zip" }
    # Never put someone else's settings over yours
    Remove-Item -LiteralPath (Join-Path $new 'settings') -Recurse -Force -ErrorAction SilentlyContinue
    Copy-Item (Join-Path $new '*') $folder -Recurse -Force
  } finally {
    Remove-Item -LiteralPath $fresh -Recurse -Force
  }
}
# Files from a download are marked, and Windows may refuse to run marked scripts.
Get-ChildItem $folder -Recurse -File -Include *.ps1 | Unblock-File -ErrorAction SilentlyContinue

$waku = Get-CimInstance Win32_Process -Filter "Name='waku.exe'" | Select-Object -First 1
if (-not $waku) {
  Write-Host 'waku is not running. Use .\start.ps1, or .\start.ps1 -Trial'
  exit 1
}
$here = $waku.CommandLine -match '--config-home\s+(?:"([^"]+)"|(\S+))' -and
  ("$($Matches[1])$($Matches[2])".TrimEnd('\', '/') -eq $folder.TrimEnd('\', '/'))
$oldHelper = & (Join-Path $folder 'tools\helper\build.ps1') -Check

if (-not $here -or $oldHelper) {
  Write-Host $(if ($here) { 'The helper changed, so the shell starts again.' } else { 'waku runs from another folder, so it starts again from this one.' })
  $env:WAKU_EXE = $waku.ExecutablePath
  & (Join-Path $folder 'start.ps1') -Trial:($waku.CommandLine -match '--keep-taskbar')
  exit
}
# After files changed, the first try can fail with "Cannot install element ... into protected module"; the
# old shell stays, and the next try works.
foreach ($try in 1..3) {
  & (Join-Path (Split-Path $waku.ExecutablePath) 'wakuc.exe') --config-home $folder reload
  if ($LASTEXITCODE -eq 0) { break }
  Start-Sleep -Seconds 1
}
if ($LASTEXITCODE -ne 0) {
  Write-Warning "The new code does not load. The log says why: $folder\logs\waku.log"
  exit 1
}
Write-Host 'Reloaded.'
