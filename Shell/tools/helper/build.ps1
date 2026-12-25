# Builds the helper with the compiler that comes with Windows, if Helper.cs is not the one it was built
# from. Goes by what is in the file: dates get lost in zips.
#   build.ps1           builds it when needed
#   build.ps1 -Check    only says whether that is needed: True or False
param([switch]$Check)
$source = Join-Path $PSScriptRoot 'Helper.cs'
$helper = Join-Path $env:LOCALAPPDATA 'waku\win11-helper.exe'
$note = Join-Path $env:LOCALAPPDATA 'waku\win11-helper.from'
$now = (Get-FileHash -LiteralPath $source).Hash
$old = -not (Test-Path $helper) -or -not (Test-Path $note) -or (Get-Content -LiteralPath $note -TotalCount 1) -ne $now
if ($Check) { return $old }
if (-not $old) { return }

New-Item -ItemType Directory -Force (Split-Path $helper) | Out-Null
$compiler = Join-Path $env:SystemRoot 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
$said = & $compiler /nologo /optimize /target:winexe "/out:$helper" $source
if ($LASTEXITCODE -eq 0) {
  Set-Content -LiteralPath $note $now
} else {
  Write-Warning "The helper could not be built, so the Windows key and crash recovery will not work.`n$said"
}
