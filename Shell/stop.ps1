# Stops the shell and puts the Windows taskbar back, from whatever folder it was started.
# The guard goes first, or it would take a waku that has to be killed for a crash.
Get-CimInstance Win32_Process -Filter "Name='win11-helper.exe'" -ErrorAction SilentlyContinue |
  Where-Object { $_.CommandLine -match '^"?[^"]*win11-helper\.exe"?\s+guard' } |
  ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }

foreach ($waku in @(Get-CimInstance Win32_Process -Filter "Name='waku.exe'" -ErrorAction SilentlyContinue)) {
  # A waku only listens to who names the folder it was started with.
  $from = if ($waku.CommandLine -match '--config-home\s+(?:"([^"]+)"|(\S+))') { '--config-home', "$($Matches[1])$($Matches[2])" } else { @() }
  & (Join-Path (Split-Path $waku.ExecutablePath) 'wakuc.exe') @from quit | Out-Null
  $process = Get-Process -Id $waku.ProcessId -ErrorAction SilentlyContinue
  if ($process -and -not $process.WaitForExit(10000)) {
    Write-Warning "waku (pid $($waku.ProcessId)) does not answer, so it is ended. If the Windows taskbar stays away: start.ps1 and stop.ps1 bring it back."
    Stop-Process -Id $waku.ProcessId -Force
  }
}
# The part that listens to the Windows key leaves by itself once waku is gone.
Get-Process win11-helper -ErrorAction SilentlyContinue | Wait-Process -Timeout 3 -ErrorAction SilentlyContinue
