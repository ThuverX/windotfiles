# Prints where your own folders are, as JSON. Windows remembers when you move one (right-click the
# folder, Properties, Location). Reads only.
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$known = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders' -ErrorAction SilentlyContinue
$names = [ordered]@{
  Desktop = 'Desktop'
  Downloads = '{374DE290-123F-4565-9164-39C4925E467B}'
  Documents = 'Personal'
  Pictures = 'My Pictures'
  Videos = 'My Video'
  Music = 'My Music'
}
$found = [ordered]@{}
foreach ($name in $names.Keys) {
  $path = $known.($names[$name])
  $found[$name] = if ($path) { $path } else { Join-Path $env:USERPROFILE $name }
}
# Is something there? Network folders are not asked, because one that is offline can take a minute.
# The arguments are the folders you chose yourself.
$missing = @(@($found.Values) + $args | Where-Object { $_ -and -not $_.StartsWith('\\') -and -not (Test-Path -LiteralPath $_ -PathType Container) })
ConvertTo-Json -Compress ([ordered]@{ folders = $found; missing = $missing })
