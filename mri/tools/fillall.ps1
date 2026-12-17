param([string]$Values = "")
$dir = $PSScriptRoot
$send = Join-Path $dir "send.ps1"
$w = & $send -Json '{"op":"allwins"}'
$hw = 0; $rx = 0; $ry = 0; $rw = 0; $rh = 0
foreach ($l in ($w -split "`n")) {
  if ($l -match 'hwnd=(\d+) pid=(\d+) vis=True rect=(-?\d+),(-?\d+),(\d+),(\d+) class=\S+ title=' + [char]0x5B9E + [char]0x9A8C + [char]0x6570 + [char]0x636E + [char]0x8868 + [char]0x683C) {
    $hw = [int]$matches[1]; $rx = [int]$matches[3]; $ry = [int]$matches[4]; $rw = [int]$matches[5]; $rh = [int]$matches[6]
  }
}
if ($hw -eq 0) { "NO_DATA_WINDOW"; exit 1 }
$txt = & $send -Json ('{"op":"sdump","hwnd":' + $hw + '}')
$labs = @()
foreach ($l in ($txt -split "`n")) {
  if ($l -match 'ControlType\.Text \| (.+) \|  \| (\d+),(\d+),566,(\d+)') { $labs += ,@($matches[1], [int]$matches[3]) }
}
$labs = $labs | Sort-Object { $_[1] }
$first = $labs[0]
"rect=$rx,$ry fields=" + ($labs.Count) + " first=" + $first[0] + "@" + $first[1]
$cx = $rx + 260
& $send -Json ('{"op":"riclick","sx":' + $cx + ',"sy":' + ($first[1] + 22) + ',"n":1}') | Out-Null
Start-Sleep -Milliseconds 400
$i = 0
foreach ($v in ($Values -split ',')) {
  & $send -Json '{"op":"key","text":"^a"}' | Out-Null
  Start-Sleep -Milliseconds 120
  & $send -Json ('{"op":"key","text":"' + $v + '"}') | Out-Null
  Start-Sleep -Milliseconds 200
  if ($i -lt (($Values -split ',').Count - 1)) { & $send -Json '{"op":"key","text":"{TAB}"}' | Out-Null; Start-Sleep -Milliseconds 250 }
  $i++
}
"filled: $Values"
