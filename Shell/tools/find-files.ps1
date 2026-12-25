# Finds files by name in the index of Windows. Stays, and answers every line it reads with one line of JSON:
#   { words, list: [{ name, path, folder }] }
# Only names are looked at, not what is in the files. Which folders are in the index: Settings, Privacy & security,
# Searching Windows.
#   find-files.ps1 -Show    prints the question it would ask instead
param([switch]$Show)
$utf8 = New-Object Text.UTF8Encoding $false
$in = New-Object IO.StreamReader([Console]::OpenStandardInput(), $utf8)
$out = New-Object IO.StreamWriter([Console]::OpenStandardOutput(), $utf8)
$out.AutoFlush = $true
$index = $null

while ($null -ne ($line = $in.ReadLine())) {
  # Letters and digits only, so nothing that is typed can mean something in the question
  $words = @([regex]::Matches($line, '[\p{L}\p{N}]+') | ForEach-Object { $_.Value })
  $list = New-Object Collections.ArrayList
  if ($words.Count -gt 0) {
    $names = ($words | ForEach-Object { "CONTAINS(System.FileName, '`"$_*`"')" }) -join ' AND '
    $question = "SELECT TOP 12 System.ItemPathDisplay, System.ItemType FROM SystemIndex WHERE SCOPE='file:' AND $names ORDER BY System.DateModified DESC"
    if ($Show) { $out.WriteLine($question); continue }
    try {
      if (-not $index) {
        $index = New-Object Data.OleDb.OleDbConnection "Provider=Search.CollatorDSO;Extended Properties='Application=Windows';"
        $index.Open()
      }
      $rows = (New-Object Data.OleDb.OleDbCommand $question, $index).ExecuteReader()
      while ($rows.Read() -and $list.Count -lt 5) {
        $path = [string]$rows[0]
        if (-not $path -or $path -match '\.(lnk|url|tmp)$') { continue }       # apps and recent files are found already
        [void]$list.Add([ordered]@{ name = [IO.Path]::GetFileName($path); path = $path; folder = [string]$rows[1] -eq 'Directory' })
      }
      $rows.Close()
    } catch {
      $index = $null                                          # the index is off or starting; try again next time
    }
  }
  if (-not $Show) { $out.WriteLine((ConvertTo-Json -Compress -Depth 3 -InputObject ([ordered]@{ words = $line; list = @($list) }))) }
}
