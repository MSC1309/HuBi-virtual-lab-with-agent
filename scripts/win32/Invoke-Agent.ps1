[CmdletBinding()]
param(
  [Parameter(Mandatory=$true)][string]$Json,
  [string]$StateDir = '',
  [int]$TimeoutSec = 25
)

# Send one JSON command to InputAgent and print its message.
# Commands are executed one at a time (monotonic id handshake).
$ErrorActionPreference = 'Stop'
if (-not $StateDir) { $StateDir = Join-Path $env:LOCALAPPDATA 'USTCORILabAgent' }
if (-not (Test-Path (Join-Path $StateDir 'agent.state'))) { throw "Agent state not found in $StateDir. Run Start-Agent.ps1 first." }
try { $obj = $Json | ConvertFrom-Json -ErrorAction Stop } catch { throw "Invalid JSON: $($_.Exception.Message)" }

$idFile = Join-Path $StateDir 'counter.txt'
$id = 0
if (Test-Path $idFile) { try { $id = [int](Get-Content $idFile -Raw) } catch { $id = 0 } }
$id++
[IO.File]::WriteAllText($idFile,[string]$id,(New-Object Text.UTF8Encoding($false)))
if (-not ($obj.PSObject.Properties.Name -contains 'id')) { $obj | Add-Member -NotePropertyName id -NotePropertyValue $id -Force }
$utf8 = New-Object Text.UTF8Encoding($false)
$cmdFile = Join-Path $StateDir 'cmd.json'
$resFile = Join-Path $StateDir 'res.json'
[IO.File]::WriteAllText($cmdFile, ($obj | ConvertTo-Json -Compress -Depth 12), $utf8)

$deadline = (Get-Date).AddSeconds($TimeoutSec)
while ((Get-Date) -lt $deadline) {
  Start-Sleep -Milliseconds 130
  try {
    $raw = [IO.File]::ReadAllText($resFile)
    if ($raw) {
      $r = $raw | ConvertFrom-Json
      if ($r.id -eq $id) { Write-Output $r.msg; if (-not $r.ok) { exit 2 }; exit 0 }
    }
  } catch { }
}
Write-Output 'TIMEOUT waiting for InputAgent'
exit 1
