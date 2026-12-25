# Finds out what keeps panels from moving smoothly on this PC. The shell opens and closes Start by itself for
# half a minute, each time with something else left out. Do not touch anything meanwhile. Nothing is changed.
$ErrorActionPreference = 'Stop'
$folder = Split-Path $PSScriptRoot
$waku = Get-CimInstance Win32_Process -Filter "Name='waku.exe'" | Select-Object -First 1
if (-not $waku) { throw 'waku is not running. Start the shell first.' }
$wakuc = Join-Path (Split-Path $waku.ExecutablePath) 'wakuc.exe'
& $wakuc --config-home $folder call frames test | Out-Null
Write-Host 'Measuring, about half a minute...'
$text = ''
foreach ($second in 1..60) {
  Start-Sleep -Seconds 1
  $text = (& $wakuc --config-home $folder call frames result) -join ''
  if ($text.Contains('[')) { break }
}
if (-not $text.Contains('[')) { throw "The test did not finish. It said: $text" }
$found = $text.Substring($text.IndexOf('[')) | ConvertFrom-Json
$table = ($found | ForEach-Object { [pscustomobject]@{ Test = $_.way; 'Moves per second' = $_.moves; 'Pictures per second' = $_.pictures; 'Longest gap ms' = $_.longest } } | Format-Table -AutoSize | Out-String).Trim()
$table
$table | Set-Clipboard
Write-Host "`nThis is on your clipboard now." -ForegroundColor Green
