# Says how waku's taskbar will know an app from Start once it runs, so that a pin and its window become
# one button. Prints JSON: { id, shortcut }. Reads only.
#   app-identity.ps1 -Entry "Visual Studio Code/Visual Studio Code"
param([Parameter(Mandatory)][string]$Entry)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$ErrorActionPreference = 'Stop'

# An entry is a shortcut, by its place in the Start menu.
$link = $env:APPDATA, $env:ProgramData |
  ForEach-Object { Join-Path $_ "Microsoft\Windows\Start Menu\Programs\$($Entry -replace '/', '\').lnk" } |
  Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if (-not $link) { throw "There is no shortcut for $Entry" }

# Many apps name themselves, and their windows carry the same name.
$folder = (New-Object -ComObject Shell.Application).NameSpace((Split-Path $link))
$name = $folder.ParseName((Split-Path $link -Leaf)).ExtendedProperty('System.AppUserModel.ID')
if ($name) {
  $id = "aumid:$name"
} else {
  # The others go by their program. waku leaves the version out of paths that change with every update.
  $program = [Environment]::ExpandEnvironmentVariables((New-Object -ComObject WScript.Shell).CreateShortcut($link).TargetPath)
  $parent = Split-Path $program
  if ((Split-Path $parent -Leaf) -like 'app-*' -or ($program -like '*\scoop\apps\*' -and (Split-Path $parent -Leaf) -match '^\d+[\d.]*$')) {
    $program = (Join-Path (Split-Path $parent) (Split-Path $program -Leaf)).ToLower()
  }
  $id = "path:$program"
}
ConvertTo-Json -Compress ([ordered]@{ id = $id; shortcut = $link })
