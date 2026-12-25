# Talks to Wallpaper Engine.
#   engine.ps1                              prints what is installed as JSON; reads only
#   engine.ps1 -Open <file>                 shows that wallpaper on every screen, starting Wallpaper
#                                           Engine first when it is not running
#   engine.ps1 -Playlist <name>             the same with a playlist
#   -Monitors <n>                           how many screens there are, as far as waku knows
# The commands are documented at https://help.wallpaperengine.io/en/functionality/cli.html
param([string]$Open, [string]$Playlist, [int]$Monitors = 1, [string]$Steam)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$AppId = '431960'

# Windows PowerShell's own ConvertFrom-Json is slow and stops at keys that differ only in case, which
# some wallpapers have. PowerShell 7 does not have the other parser, but its own is fine.
$parser = $null
try {
  Add-Type -AssemblyName System.Web.Extensions
  $parser = New-Object System.Web.Script.Serialization.JavaScriptSerializer
  $parser.MaxJsonLength = [int]::MaxValue
} catch { }
function Read-Json([string]$file) {
  try {
    $text = [IO.File]::ReadAllText($file)
    if ($parser) { return $parser.DeserializeObject($text) }
    return ConvertFrom-Json $text -AsHashtable
  } catch { return $null }       # one broken file should not hide the others
}

# Every Steam library: the main one, and those on other drives.
function Get-Libraries {
  $main = $Steam
  if (-not $main) { $main = (Get-ItemProperty 'HKCU:\Software\Valve\Steam' -ErrorAction SilentlyContinue).SteamPath }
  if (-not $main) { return }
  $main
  $list = Join-Path $main 'steamapps/libraryfolders.vdf'
  if (Test-Path -LiteralPath $list) {
    foreach ($m in [regex]::Matches([IO.File]::ReadAllText($list), '"path"\s+"([^"]+)"')) { $m.Groups[1].Value.Replace('\\', '\') }
  }
}
function Get-Running { Get-Process wallpaper64, wallpaper32 -ErrorAction SilentlyContinue | Select-Object -First 1 }

$libraries = @(Get-Libraries | ForEach-Object { $_.Replace('\', '/').TrimEnd('/') } | Select-Object -Unique | Where-Object { Test-Path -LiteralPath $_ })
$root = $libraries | ForEach-Object { "$_/steamapps/common/wallpaper_engine" } | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
$running = Get-Running
$exe = ''
if ($root) {
  $names = @('wallpaper64.exe', 'wallpaper32.exe')
  if ($running) { $names = @("$($running.ProcessName).exe") + $names }   # commands go to the one that runs
  $exe = $names | ForEach-Object { "$root/$_" } | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
}

# Gives a command, waits until it has been taken, and returns what it says.
function Send-Command([string]$command) {
  $start = New-Object Diagnostics.ProcessStartInfo $exe, "-control $command"
  $start.UseShellExecute = $false
  $start.CreateNoWindow = $true
  $start.RedirectStandardOutput = $true
  $process = [Diagnostics.Process]::Start($start)
  $said = $process.StandardOutput.ReadToEndAsync()
  if (-not $process.WaitForExit(5000)) { return '' }
  if ($said.Wait(1000)) { return $said.Result.Trim() }
  return ''
}
# The folder of a file: a wallpaper is asked for by its project and reported by its scene.
function Get-Folder([string]$file) { return ($file.Trim('"').Replace('\', '/') -replace '/[^/]*$', '').ToLower() }

if ($Open -or $Playlist) {
  if (-not $exe) { throw 'Wallpaper Engine was not found.' }
  if (-not $running) {
    # What Steam's own Play button runs: no browser window
    & "$root/launcher.exe" -run (Split-Path $exe -Leaf) -nobrowse
    for ($i = 0; $i -lt 40 -and -not (Get-Running); ++$i) { Start-Sleep -Milliseconds 250 }
    Start-Sleep -Seconds 3
  }
  try {
    Add-Type -AssemblyName System.Windows.Forms
    $Monitors = [Math]::Max($Monitors, [Windows.Forms.Screen]::AllScreens.Count)
  } catch { }
  # One screen after the other: given all at once, some of the commands get lost.
  for ($screen = 0; $screen -lt $Monitors; ++$screen) {
    if ($Playlist) {
      [void](Send-Command "openPlaylist -playlist `"$Playlist`" -monitor $screen")
      Start-Sleep -Milliseconds 400
      continue
    }
    for ($try = 0; $try -lt 3; ++$try) {
      [void](Send-Command "openWallpaper -file `"$Open`" -monitor $screen")
      $there = ''
      for ($wait = 0; $wait -lt 8; ++$wait) {
        Start-Sleep -Milliseconds 250
        $there = Send-Command "getWallpaper -monitor $screen"
        if (-not $there -or (Get-Folder $there) -eq (Get-Folder $Open)) { break }
      }
      # Nothing said: a version that cannot tell. The pause has to be enough then.
      if (-not $there -or (Get-Folder $there) -eq (Get-Folder $Open)) { break }
    }
  }
  'done'
  exit
}

# Looks through nested settings for every value under a name.
function Find-Key($node, [string]$name) {
  if ($node -is [Collections.IDictionary]) {
    foreach ($key in @($node.Keys)) { if ($key -eq $name) { , $node[$key] } else { Find-Key $node[$key] $name } }
  }
}

$items = New-Object Collections.ArrayList
$folders = @($libraries | ForEach-Object { "$_/steamapps/workshop/content/$AppId" })
if ($root) { $folders += "$root/projects/myprojects", "$root/projects/defaultprojects" }
foreach ($folder in $folders) {
  if (-not (Test-Path -LiteralPath $folder)) { continue }
  foreach ($project in [IO.Directory]::GetDirectories($folder)) {
    $file = "$project/project.json"
    if (-not [IO.File]::Exists($file)) { continue }
    $data = Read-Json $file
    # Assets and presets of other wallpapers have no type of their own, and cannot be opened alone.
    if (-not $data -or "$($data['type'])".ToLower() -notin 'scene', 'video', 'web', 'application') { continue }
    $preview = if ($data['preview']) { "$project/$($data['preview'])" } else { '' }
    [void]$items.Add([ordered]@{
      path = $file.Replace('\', '/')
      name = if ($data['title']) { "$($data['title'])" } else { Split-Path $project -Leaf }
      type = "$($data['type'])".ToLower()
      preview = if ($preview -and [IO.File]::Exists($preview)) { $preview.Replace('\', '/') } else { '' }
      time = [IO.File]::GetLastWriteTimeUtc($file).Ticks
    })
  }
}
$now = @(); $playlists = @()
if ($root) {
  $config = Read-Json "$root/config.json"
  $now = @(Find-Key $config 'selectedwallpapers' | Where-Object { $_ -is [Collections.IDictionary] } | ForEach-Object { $_.Values } |
    Where-Object { $_ -is [Collections.IDictionary] -and $_['file'] } | ForEach-Object { "$($_['file'])".Replace('\', '/') } | Select-Object -Unique)
  $playlists = @(Find-Key $config 'playlists' | ForEach-Object { $_ } | Where-Object { $_ -is [Collections.IDictionary] -and $_['name'] } |
    ForEach-Object { "$($_['name'])" } | Select-Object -Unique)
}
ConvertTo-Json -Compress -Depth 4 -InputObject ([ordered]@{
  exe = "$exe"
  running = [bool]$running
  now = $now
  playlists = $playlists
  items = @($items | Sort-Object { $_.time } -Descending | ForEach-Object { $_.Remove('time'); $_ })
})
