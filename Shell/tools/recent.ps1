# Prints the newest files of the Windows Recent folder as JSON. Reads only.
param([string]$Folder = (Join-Path $env:APPDATA 'Microsoft\Windows\Recent'))
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$shell = New-Object -ComObject WScript.Shell
$list = New-Object System.Collections.ArrayList
$links = Get-ChildItem $Folder -Filter *.lnk -File -ErrorAction SilentlyContinue |
  Sort-Object LastWriteTime -Descending | Select-Object -First 40

# The program that opens a kind of file, as "photoshop.exe"; empty for apps from the Store.
$programs = @{}
function Get-Program([string]$extension) {
  if (-not $extension) { return '' }
  if ($programs.ContainsKey($extension)) { return $programs[$extension] }
  $kind = (Get-ItemProperty "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts\$extension\UserChoice" -ErrorAction SilentlyContinue).ProgId
  if (-not $kind) { $kind = (Get-Item -LiteralPath "Registry::HKEY_CLASSES_ROOT\$extension" -ErrorAction SilentlyContinue).GetValue('') }
  $command = if ($kind) { (Get-Item -LiteralPath "Registry::HKEY_CLASSES_ROOT\$kind\shell\open\command" -ErrorAction SilentlyContinue).GetValue('') }
  $programs[$extension] = if ($command -match '^\s*(?:"([^"]+\.exe)"|(.+?\.exe)(?=\s|$))') { (($Matches[1] + $Matches[2]) -split '[\\/]')[-1].ToLower() } else { '' }
  return $programs[$extension]
}

foreach ($link in $links) {
  $target = $shell.CreateShortcut($link.FullName).TargetPath
  # Network paths are skipped: testing one that is offline can hang for a long time.
  if (-not $target -or $target.StartsWith('\\') -or -not (Test-Path -LiteralPath $target -PathType Leaf)) { continue }
  [void]$list.Add([ordered]@{
    name = [IO.Path]::GetFileName($target)
    path = $target
    app = Get-Program ([IO.Path]::GetExtension($target))
    time = [DateTimeOffset]::new($link.LastWriteTime).ToUnixTimeSeconds()
  })
  if ($list.Count -ge 18) { break }
}
ConvertTo-Json -InputObject @($list) -Compress
