# Finds the wallpaper of the phone that Phone Link knows, and prints where the copy of it is as JSON:
# { wallpaper, why }. Without one `wallpaper` is empty and `why` says what went wrong. Of Phone Link's files
# it reads the list of devices, the database that only holds the wallpaper, and else loose pictures. Nothing is changed.
param(
  [string]$PhoneLink = (Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.YourPhone_8wekyb3d8bbwe'),
  [string]$Out = (Join-Path $env:LOCALAPPDATA 'waku'),
  [string]$Sqlite = 'winsqlite3'         # comes with Windows
)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$answer = [ordered]@{ wallpaper = ''; why = '' }
$cache = Join-Path $PhoneLink 'LocalCache'

# ---- the phone you used last; the list has this PC in it too
$phone = ''
try {
  $list = Get-Content -LiteralPath (Join-Path $cache 'DeviceMetadataStorage.json') -Raw -Encoding UTF8 -ErrorAction Stop | ConvertFrom-Json
  $phone = $list.DeviceMetadatas.PSObject.Properties | ForEach-Object { $_.Value } |
    Where-Object { $_.IsLinked -ne $false -and $_.Metadata.Metadata.OsName -ne 'Windows' } |
    Sort-Object { [string]$_.Metadata.LastSeenTime } -Descending | Select-Object -First 1 |
    ForEach-Object { ([string]$_.Metadata.Id).Trim('{}') }
} catch { }

# ---- the databases: that of this phone first, then the newest
$databases = @(Get-ChildItem (Join-Path $cache 'Indexed') -Recurse -File -Filter 'deviceData.db' -ErrorAction SilentlyContinue |
  Sort-Object @{ Expression = { [bool]($phone -and $_.FullName.IndexOf($phone, [StringComparison]::OrdinalIgnoreCase) -ge 0) }; Descending = $true },
              @{ Expression = 'LastWriteTime'; Descending = $true })
if (-not $databases) { $answer.why = "there is no deviceData.db in $cache" }

$code = @"
using System; using System.Runtime.InteropServices;
public static class PhoneDatabase {
  const string Lib = "$Sqlite";
  [DllImport(Lib)] static extern int sqlite3_open_v2(byte[] file, out IntPtr db, int flags, IntPtr vfs);
  [DllImport(Lib)] static extern int sqlite3_prepare_v2(IntPtr db, byte[] sql, int bytes, out IntPtr query, IntPtr tail);
  [DllImport(Lib)] static extern int sqlite3_step(IntPtr query);
  [DllImport(Lib)] static extern IntPtr sqlite3_column_blob(IntPtr query, int column);
  [DllImport(Lib)] static extern int sqlite3_column_bytes(IntPtr query, int column);
  [DllImport(Lib)] static extern int sqlite3_finalize(IntPtr query);
  [DllImport(Lib)] static extern int sqlite3_close(IntPtr db);
  static byte[] Utf8(string text) { return System.Text.Encoding.UTF8.GetBytes(text + "\0"); }
  // The first value of the first row, or null
  public static byte[] First(string file, string sql) {
    IntPtr db, query = IntPtr.Zero;
    int said = sqlite3_open_v2(Utf8(file), out db, 2, IntPtr.Zero);
    try {
      if (said == 0) said = sqlite3_prepare_v2(db, Utf8(sql), -1, out query, IntPtr.Zero);
      if (said != 0) throw new Exception("SQLite says " + said);
      if (sqlite3_step(query) != 100) return null;
      byte[] value = new byte[sqlite3_column_bytes(query, 0)];
      if (value.Length > 0) Marshal.Copy(sqlite3_column_blob(query, 0), value, 0, value.Length);
      return value;
    } finally { sqlite3_finalize(query); sqlite3_close(db); }
  }
}
"@

# A picture Qt can read; Phone Link may keep it in another format.
function Convert-Picture([byte[]]$bytes) {
  $start = [BitConverter]::ToString($bytes, 0, 4)
  if ($start -like 'FF-D8-FF*' -or $start -eq '89-50-4E-47') { return , $bytes }
  Add-Type -AssemblyName PresentationCore
  $frame = [Windows.Media.Imaging.BitmapFrame]::Create([IO.MemoryStream]::new($bytes))
  $encoder = [Windows.Media.Imaging.JpegBitmapEncoder]::new()
  $encoder.Frames.Add($frame)
  $stream = [IO.MemoryStream]::new()
  $encoder.Save($stream)
  return , $stream.ToArray()
}

foreach ($database in $databases) {
  # A copy, so Phone Link is never kept waiting. The newest changes are in the file ending in -wal.
  $copy = Join-Path ([IO.Path]::GetTempPath()) "win11-phone-$PID.db"
  try {
    Copy-Item -LiteralPath $database.FullName $copy -ErrorAction Stop
    if (Test-Path -LiteralPath "$($database.FullName)-wal") { Copy-Item -LiteralPath "$($database.FullName)-wal" "$copy-wal" -ErrorAction Stop }
    if (-not ('PhoneDatabase' -as [type])) { Add-Type -TypeDefinition $code }
    $picture = [PhoneDatabase]::First($copy, 'SELECT blob FROM wallpaper WHERE length(blob) > 100 ORDER BY wallpaper_type LIMIT 1')
    if (-not $picture) { $answer.why = "there is no picture in $($database.FullName)"; continue }
    # The name changes with the picture, so the shell sees that it is another one.
    $mark = [BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash($picture), 0, 6).Replace('-', '').ToLower()
    $file = Join-Path $Out "win11_phone_$mark.jpg"
    if (-not (Test-Path -LiteralPath $file)) {
      [IO.File]::WriteAllBytes($file, (Convert-Picture $picture))
      Get-ChildItem $Out -Filter 'win11_phone_*.jpg' | Where-Object { $_.FullName -ne $file } | Remove-Item -ErrorAction SilentlyContinue
    }
    $answer.wallpaper = $file
    $answer.why = ''
    break
  } catch {
    $answer.why = "$($database.FullName): $_"
  } finally {
    Remove-Item -LiteralPath $copy, "$copy-wal", "$copy-shm" -ErrorAction SilentlyContinue
  }
}
# ---- newer versions of Phone Link lock that database. Is there a loose picture shaped like a phone's screen?
if (-not $answer.wallpaper) {
  try {
    Add-Type -AssemblyName System.Drawing -ErrorAction Stop
    $places = (Join-Path $PhoneLink 'LocalState'), $cache, (Join-Path $PhoneLink 'TempState')
    $loose = Get-ChildItem $places -Recurse -File -ErrorAction SilentlyContinue |
      Where-Object { $_.Length -gt 20KB -and $_.Length -lt 20MB -and $_.Extension -match '^(\.(jpe?g|png|bmp|tmp|bin))?$' -and $_.FullName -notlike '*\User\*' } |
      Sort-Object @{ Expression = { $_.Name -match 'wall|background' }; Descending = $true }, @{ Expression = 'LastWriteTime'; Descending = $true } | Select-Object -First 80
    foreach ($file in $loose) {
      try { $image = [Drawing.Image]::FromFile($file.FullName) } catch { continue }
      $tall = $image.Height -ge 400 -and $image.Height / $image.Width -ge 1.6
      $image.Dispose()
      if ($tall) { $answer.wallpaper = $file.FullName; $answer.why = ''; break }
    }
  } catch { }
}
ConvertTo-Json -Compress $answer
