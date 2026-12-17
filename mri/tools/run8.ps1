param([switch]$SkipFirstExpand, [int]$Max = 8, [int]$StartAt = 1, [switch]$NoFinal, [string]$AnswerFile = '', [switch]$CurrentTask)
$dir = $PSScriptRoot
$send = Join-Path $dir "send.ps1"
$mri = $PSScriptRoot
$py = if ($env:MRI_PYTHON) { $env:MRI_PYTHON } else { "python" }
function C($x, $y, $n = 1) { & $send -Json ('{"op":"riclick","sx":' + $x + ',"sy":' + $y + ',"n":' + $n + '}') | Out-Null }
function RMove($x, $y) { & $send -Json ('{"op":"rimove","sx":' + $x + ',"sy":' + $y + ',"n":1}') | Out-Null }
function DataRect {
  $w = & $send -Json '{"op":"allwins"}'
  foreach ($l in ($w -split "`n")) {
    if ($l -match 'hwnd=(\d+) pid=\d+ vis=True rect=(-?\d+),(-?\d+),(\d+),(\d+)' ) {
      $ww = [int]$matches[4]; $hh = [int]$matches[5]
      if ($ww -ge 650 -and $ww -le 690 -and $hh -ge 490 -and $hh -le 570) { return @([int]$matches[2], [int]$matches[3], $ww, $hh) }
    }
  }
  return $null
}
function CloseData {
  $r = DataRect
  if ($null -ne $r) { C ($r[0] + $r[2] - 10) ($r[1] + 12) 2; Start-Sleep -Milliseconds 800 }
}
function ExpandPanel {
  # After a question reset (and on initial launch) the chooser is already
  # expanded.  Clicking its header here would collapse it and make the next
  # absolute click land on the wrong task (root cause of only Q1/Q8 being saved).
  Start-Sleep -Milliseconds 200
}
function Submit { & (Join-Path $mri "submit.ps1") | Out-Null }
function Dismiss {
  for ($k=0; $k -lt 50; $k++) {
    $w = (& $send -Json '{"op":"allwins"}') -join "`n"
    foreach ($l in ($w -split "`n")) {
      if ($l -match 'hwnd=(\d+) pid=\d+ vis=True rect=(\d+),(\d+),378,140 class=') {
        $dh=[int]$matches[1]; $dx=[int]$matches[2]; $dy=[int]$matches[3]
        $d = (& $send -Json ('{"op":"sdump","hwnd":' + $dh + '}')) -join "`n"
        if ($d -match 'btn01 \| ([\d-]+),([\d-]+),([\d-]+),([\d-]+)') {
          $bx=[int]$matches[1]; $by=[int]$matches[2]; $bw=[int]$matches[3]; $bh=[int]$matches[4]
          if ($bx -gt 0 -and $bw -gt 0) { C ($bx + [int]($bw/2)) ($by + [int]($bh/2)) 1; Start-Sleep -Milliseconds 1200; return }
        }
      }
    }
    Start-Sleep -Milliseconds 400
  }
  throw 'Success dialog not found for dismissal'
}

$vals = @{
  1 = @('0.5', '22.438', '16')
  2 = @('0.5', '22.438', '20', '40')
  3 = @('0.5', '22.438', '18', '36')
  4 = @('0.5', '22.438', '19', '38')
  5 = @('0.5', '22.438', '21')
  6 = @('0.5', '22.438', '16')
  7 = @('0.5', '22.438', '21', '42')
  8 = @('0.5', '22.438', '19', '38')
}
$tv = @{ 3 = '50'; 4 = '176.4'; 5 = '176.4' }
$itemY = @{ 1 = 483; 2 = 516; 3 = 550; 4 = 584; 5 = 618; 6 = 652; 7 = 685; 8 = 719 }

if ($AnswerFile) {
  $cfg = Get-Content $AnswerFile -Raw -Encoding UTF8 | ConvertFrom-Json
  $vals = @{}
  foreach ($p in $cfg.vals.PSObject.Properties) {
    $arr = @()
    foreach ($v in @($p.Value)) { $arr += [string]$v }
    $vals[[int]$p.Name] = $arr
  }
  $tv = @{}
  if ($cfg.tv) {
    foreach ($p in $cfg.tv.PSObject.Properties) { $tv[[int]$p.Name] = [string]$p.Value }
  }
}

CloseData
Start-Sleep -Milliseconds 500
for ($i = $StartAt; $i -le $Max; $i++) {
  if (-not $CurrentTask -and ($i -gt 1 -or -not $SkipFirstExpand)) {
    CloseData
    ExpandPanel
    C 896 $itemY[$i] 1
    Start-Sleep -Milliseconds 1800
    C 1238 737 1
    Start-Sleep -Milliseconds 2500
  }
  C 847 125 1
  Start-Sleep -Milliseconds 1800
  $f = (& (Join-Path $mri "fillall.ps1") -Values ($vals[$i] -join ','))
  Write-Output $f
  if ($tv.ContainsKey($i)) {
    & $send -Json '{"op":"wheel","sx":1250,"sy":800,"n":8}' | Out-Null
    Start-Sleep -Milliseconds 700
    C 1180 920 1
    Start-Sleep -Milliseconds 300
    & $send -Json ('{"op":"key","text":"' + $tv[$i] + '"}') | Out-Null
    Start-Sleep -Milliseconds 400
  }
  Submit
  # Poll for the actual success dialog (up to ~20s) instead of always sleeping
  # twelve seconds.  Dismiss only returns after it has clicked OK.
  Dismiss
  Start-Sleep -Milliseconds 350
  "exp $i done"
}
if (-not $NoFinal) {
  CloseData
  Start-Sleep -Milliseconds 600
  C 940 122 1
  Start-Sleep 2
  C 1238 737 1
  Start-Sleep 4
  "batch finished"
}
