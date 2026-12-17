$dir = $PSScriptRoot
$repoRoot = Split-Path (Split-Path $dir -Parent) -Parent
$send = Join-Path $repoRoot 'scripts\win32\Invoke-Agent.ps1'
$py = if ($env:MRI_PYTHON) { $env:MRI_PYTHON } else { 'python' }
$w = & $send -Json '{"op":"allwins"}'
$rx = 0; $ry = 0; $rw = 0; $rh = 0
foreach ($l in ($w -split "`n")) {
  if ($l -match 'hwnd=(\d+) pid=(\d+) vis=True rect=(-?\d+),(-?\d+),(\d+),(\d+)') {
    $ww = [int]$matches[5]; $hh = [int]$matches[6]
    if ($ww -ge 650 -and $ww -le 690 -and $hh -ge 490 -and $hh -le 570) {
      $rx = [int]$matches[3]; $ry = [int]$matches[4]; $rw = $ww; $rh = $hh
    }
  }
}
if ($rw -eq 0) { 'NO_DATA_WINDOW'; exit 1 }
$out = & $py (Join-Path $dir 'find_submit_button.py') $rx $ry $rw $rh
"btn=$out rect=$rx,$ry,$rw,$rh"
$p = "$out".Trim() -split ','
if ($p.Count -eq 2) {
  & $send -Json ('{"op":"riclick","sx":' + $p[0] + ',"sy":' + $p[1] + ',"n":1}') | Out-Null
  Start-Sleep -Milliseconds 1500
}
