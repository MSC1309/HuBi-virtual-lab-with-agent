param([int]$MainHwnd)
$ErrorActionPreference='Stop'
$repoRoot=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent; $A=Join-Path $repoRoot 'scripts\win32\Invoke-Agent.ps1'
function Send($o){ & $A -Json ($o | ConvertTo-Json -Compress -Depth 6) }
function W { (Send @{op='allwins'}) -join "`n" }
function C($x,$y,$n=1){ Send @{op='riclick';sx=$x;sy=$y;n=$n} | Out-Null }
function CloseData {
  $w=W
  foreach($m in [regex]::Matches($w,'hwnd=(\d+) pid=(\d+) vis=True rect=(-?\d+),(-?\d+),(\d+),(\d+)')){
    $ww=[int]$m.Groups[5].Value;$hh=[int]$m.Groups[6].Value
    if($ww -ge 650 -and $ww -le 690 -and $hh -ge 490 -and $hh -le 570){
      $rx=[int]$m.Groups[3].Value;$ry=[int]$m.Groups[4].Value
      C ($rx+$ww-17) ($ry+12) 1; Start-Sleep -Milliseconds 900; return
    }
  }
}
CloseData
Send @{op='top';hwnd=$MainHwnd} | Out-Null
# Panel is expanded after a reset: collapse it; otherwise leave already-collapsed layout alone.
C 1000 447 1; Start-Sleep -Milliseconds 900
# Industrial PC big view: power on, wait, close.
C 762 515 2; Start-Sleep -Milliseconds 1800
C 1372 686 1; Start-Sleep -Milliseconds 1800
C 1294 730 1; Start-Sleep -Milliseconds 1500
C 1638 520 1; Start-Sleep -Milliseconds 1300
# Magnet view: insert sample; close with X (dynamic position is 877,393 for this layout).
C 545 460 2; Start-Sleep -Milliseconds 1800
C 1604 791 1; Start-Sleep -Milliseconds 10000
C 1667 404 1; Start-Sleep -Milliseconds 1300
# RF unit.
C 770 372 2; Start-Sleep -Milliseconds 1800
C 1496 742 1; Start-Sleep -Milliseconds 1800
C 1644 518 1; Start-Sleep -Milliseconds 1300
# Gradient amplifier (after RF is on).
C 770 455 2; Start-Sleep -Milliseconds 1800
C 1489 738 1; Start-Sleep -Milliseconds 1800
C 1644 518 1; Start-Sleep -Milliseconds 1300
# Open software from the PC scene monitor.
C 205 430 2; Start-Sleep -Milliseconds 3200
$w=W
foreach($l in ($w -split "`r?`n")){if($l -match 'title=软件操作'){ $l.Substring(0,[Math]::Min(180,$l.Length)) }}
