param(
  [string] $Path = (Join-Path $env:ProgramFiles 'BespokeSynth\BespokeSynth.exe')
)

$ErrorActionPreference = 'Stop'

$ExpectedSize = 14401536
$ExpectedOriginalSha256 = '79BB2D5CC2EAF9842FD589CA3E3EE97A568B08FF9DF821C66BB360E5BB9521C0'
$ExpectedPatchedSha256 = 'FF5B4FF3F6F7F57F3407A5677D5CDEF8350CA535D225D2AB37D3997F3DD00005'
$Offset = 0x2410BA
$OriginalBytes = [byte[]](0x41, 0xB1, 0x01)
$PatchedBytes = [byte[]](0x41, 0xB1, 0x00)

function Format-Bytes {
  param([byte[]] $Bytes)
  return (($Bytes | ForEach-Object { $_.ToString('X2') }) -join ' ')
}

function Test-ByteSequence {
  param(
    [byte[]] $Data,
    [int] $Start,
    [byte[]] $Expected
  )

  for ($i = 0; $i -lt $Expected.Length; $i++) {
    if ($Data[$Start + $i] -ne $Expected[$i]) {
      return $false
    }
  }

  return $true
}

$resolved = Resolve-Path -LiteralPath $Path
$file = Get-Item -LiteralPath $resolved

if ($file.Length -ne $ExpectedSize) {
  throw "Unexpected file size: $($file.Length). Expected $ExpectedSize bytes for the supported BespokeSynth 1.3.0 Windows executable."
}

$hash = (Get-FileHash -Algorithm SHA256 -LiteralPath $resolved).Hash.ToUpperInvariant()

if ($hash -eq $ExpectedPatchedSha256) {
  Write-Output "Already patched: $resolved"
  exit 0
}

if ($hash -ne $ExpectedOriginalSha256) {
  throw "Unexpected SHA-256: $hash. This script only supports the exact original executable documented in README.md."
}

$data = [System.IO.File]::ReadAllBytes($resolved)
$current = $data[$Offset..($Offset + $OriginalBytes.Length - 1)]

if (-not (Test-ByteSequence -Data $data -Start $Offset -Expected $OriginalBytes)) {
  throw "Unexpected bytes at offset 0x$($Offset.ToString('X')): $(Format-Bytes $current). Expected $(Format-Bytes $OriginalBytes)."
}

$backup = "$resolved.bak-autocorrelation-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
Copy-Item -LiteralPath $resolved -Destination $backup

for ($i = 0; $i -lt $PatchedBytes.Length; $i++) {
  $data[$Offset + $i] = $PatchedBytes[$i]
}

[System.IO.File]::WriteAllBytes($resolved, $data)

$newHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $resolved).Hash.ToUpperInvariant()
if ($newHash -ne $ExpectedPatchedSha256) {
  throw "Patch was written, but the resulting SHA-256 is unexpected: $newHash. Backup: $backup"
}

Write-Output "Patched: $resolved"
Write-Output "Backup: $backup"
Write-Output "Offset 0x$($Offset.ToString('X')): $(Format-Bytes $OriginalBytes) -> $(Format-Bytes $PatchedBytes)"
