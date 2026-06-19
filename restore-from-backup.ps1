param(
  [Parameter(Mandatory = $true)]
  [string] $BackupPath,

  [string] $Path = (Join-Path $env:ProgramFiles 'BespokeSynth\BespokeSynth.exe')
)

$ErrorActionPreference = 'Stop'

$backup = Resolve-Path -LiteralPath $BackupPath
$target = Resolve-Path -LiteralPath $Path

$backupItem = Get-Item -LiteralPath $backup
if ($backupItem.Length -ne 14401536) {
  throw "Backup size is unexpected: $($backupItem.Length). Refusing to restore."
}

Copy-Item -LiteralPath $backup -Destination $target -Force
Write-Output "Restored: $target"
Write-Output "From backup: $backup"
