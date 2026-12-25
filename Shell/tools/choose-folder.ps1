# Asks for a folder, or a picture, with Windows' own dialog and prints its path, or nothing when cancelled.
param([switch]$Picture)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
Add-Type -AssemblyName System.Windows.Forms
if ($Picture) {
  $dialog = New-Object System.Windows.Forms.OpenFileDialog
  $dialog.Title = 'Choose a picture'
  $dialog.Filter = 'Pictures|*.jpg;*.jpeg;*.png;*.webp;*.bmp'
  if ($dialog.ShowDialog() -eq 'OK') { $dialog.FileName }
  return
}
$dialog = New-Object System.Windows.Forms.FolderBrowserDialog
$dialog.Description = 'Choose a folder'
if ($dialog.ShowDialog() -eq 'OK') { $dialog.SelectedPath }
