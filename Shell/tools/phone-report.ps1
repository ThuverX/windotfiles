# Shows what Phone Link has on this PC for the panel beside Start, without what your messages say:
# only how its card is built, where its buttons lead, and which pictures there are. Reads only.
$home_ = Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.YourPhone_8wekyb3d8bbwe'
$state = Join-Path $home_ 'LocalState'
$out = New-Object System.Collections.ArrayList
function Say([string]$line) { [void]$out.Add($line) }
# An address without what comes after the question mark, and pictures inside the card cut short
function Short($url) { $text = ([string]$url -split '\?')[0]; if ($text.Length -gt 90) { $text.Substring(0, 90) + '...' } else { $text } }

function Walk($node, [string]$indent) {
  if ($node -is [array]) { foreach ($child in $node) { Walk $child $indent }; return }
  if ($node -isnot [psobject] -or $node -is [string] -or $node -is [ValueType]) { return }
  $facts = foreach ($name in 'id', 'isVisible', 'width', 'height') { if ($null -ne $node.$name) { "$name=$($node.$name)" } }
  if ($node.url) { $facts = @($facts) + "url=$(Short $node.url)" }
  if ($node.backgroundImage) { $facts = @($facts) + "background=$(Short $(if ($node.backgroundImage.url) { $node.backgroundImage.url } else { $node.backgroundImage }))" }
  if ($node.text) { $facts = @($facts) + "text of $($node.text.Length) letters" }
  Say "$indent$($node.type) $(@($facts) -join ' ')"
  foreach ($name in 'body', 'items', 'columns', 'actions', 'selectAction', 'card', 'images') { if ($node.$name) { Walk $node.$name "$indent  " } }
}

Say "Phone Link $((Get-AppxPackage Microsoft.YourPhone -ErrorAction SilentlyContinue).Version)"
Say '--- the card'
try { Walk (Get-Content -LiteralPath (Join-Path $state 'StartMenu\StartMenuCompanion.json') -Raw -Encoding UTF8 -ErrorAction Stop | ConvertFrom-Json) '' } catch { Say "$_" }
Say '--- files next to it'
Get-ChildItem $state -Recurse -File -ErrorAction SilentlyContinue | Select-Object -First 60 | ForEach-Object { Say "$($_.FullName.Substring($home_.Length))  $($_.Length)" }
Say '--- pictures and databases in its cache'
Get-ChildItem (Join-Path $home_ 'LocalCache') -Recurse -File -ErrorAction SilentlyContinue |
  Where-Object { $_.Extension -in '.db', '.jpg', '.jpeg', '.png', '.webp' -and $_.FullName -notlike '*\User\*' } | Select-Object -First 60 | ForEach-Object {
    $start = ''
    try { $file = [IO.File]::Open($_.FullName, 'Open', 'Read', 'ReadWrite'); $bytes = New-Object byte[] 8; [void]$file.Read($bytes, 0, 8); $file.Dispose(); $start = [BitConverter]::ToString($bytes) } catch { }
    Say "$($_.FullName.Substring($home_.Length))  $($_.Length)  $start"
  }
$out
$out -join "`r`n" | Set-Clipboard
Write-Host "`nThis is on your clipboard now." -ForegroundColor Green
