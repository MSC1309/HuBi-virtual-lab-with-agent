param([string]$Aid='tbRFAmp1',[double]$Value=17,[int]$WaitMs=4000,[int]$Run=1,[string]$RawDir='auto_runs\manual_reads\raw',[int]$SettleMs=900)
$ErrorActionPreference='Stop'
$repoRoot=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent; $A=Join-Path $repoRoot 'scripts\win32\Invoke-Agent.ps1'
$py=if($env:MRI_PYTHON){$env:MRI_PYTHON}else{'python'}
$here=$PSScriptRoot
$outdir=Split-Path $here -Parent
$rawdir=Join-Path $outdir $RawDir
if(-not (Test-Path $rawdir)){New-Item -ItemType Directory -Path $rawdir | Out-Null}
function Send($o){ & $A -Json ($o | ConvertTo-Json -Compress -Depth 6) }
function Dump($hw){ ((& $A -Json ("{`"op`":`"sdump`",`"hwnd`":$hw}")) -join "`n") }
function Click($x,$y,$n=1){ Send @{op='riclick';sx=$x;sy=$y;n=$n} | Out-Null }
function Bounds($text,$pattern){
  $m=[regex]::Match($text,$pattern)
  if(-not $m.Success){ return $null }
  return @([int]$m.Groups[1].Value,[int]$m.Groups[2].Value,[int]$m.Groups[3].Value,[int]$m.Groups[4].Value)
}
function ClickBounds($b,$n=1){ Click ($b[0]+[int]($b[2]/2)) ($b[1]+[int]($b[3]/2)) $n }
$w=(Send @{op='allwins'}) -join "`n"
$mp=(Get-Process Main | Select-Object -First 1).Id
$sw=[int64]0;$wx=0;$wy=0
foreach($m in [regex]::Matches($w,'hwnd=(\d+) pid='+$mp+' vis=True rect=(-?\d+),(-?\d+),(\d+),(\d+)')){
 if([int]$m.Groups[4].Value -eq 996 -and [int]$m.Groups[5].Value -eq 719){$sw=[int64]$m.Groups[1].Value;$wx=[int]$m.Groups[2].Value;$wy=[int]$m.Groups[3].Value}
}
if(-not $sw){throw 'software window not found'}
$t=Dump $sw
$b=Bounds $t ('ControlType\.Edit \|  \| '+$Aid+' \| (\d+),(\d+),(\d+),(\d+)')
if(-not $b){throw "field $Aid not found"}
ClickBounds $b; Start-Sleep -Milliseconds 280
Send @{op='key';text='^a'} | Out-Null; Start-Sleep -Milliseconds 180
Send @{op='key';text=[string]$Value} | Out-Null; Start-Sleep -Milliseconds 250
Send @{op='key';text='{TAB}'} | Out-Null; Start-Sleep -Milliseconds 800
$shown=((Send @{op='act';hwnd=$sw;aid=$Aid;do='get'}) -join ' ').Trim()
if($shown -notmatch '^value=([^ ]+)'){
  throw "field readback did not contain a numeric value: $shown"
}
$readValue=[double]::Parse($matches[1],[Globalization.CultureInfo]::InvariantCulture)
if([Math]::Abs($readValue-[double]$Value) -gt 1e-9){
  throw "field readback mismatch wanted=$Value got=$readValue : $shown"
}
$t=Dump $sw
$b=Bounds $t 'ControlType\.Custom \|  \| btnGS \| (\d+),(\d+),(\d+),(\d+)'
if(-not $b){throw 'GS button not found'}
ClickBounds $b 2
Start-Sleep -Milliseconds $WaitMs
$t=Dump $sw
$b=Bounds $t 'ControlType\.Custom \|  \| btnStop \| (\d+),(\d+),(\d+),(\d+)'
if($b){ClickBounds $b 1}
Start-Sleep -Milliseconds $SettleMs
$t=Dump $sw
$vals=New-Object System.Collections.ArrayList
foreach($line in ($t -split "`r?`n")){
 if($line -match '^\s*ControlType\.Text \| ([-+0-9.]+) \|  \| (\d+),(\d+),150,28 \|'){
  $yy=[int]$matches[3]+14-$wy
  [void]$vals.Add(('{0} {1}' -f $matches[1],$yy))
 }
}
$cal=Join-Path $here 'mod_cal_tmp.txt'
Set-Content -Path $cal -Value $vals -Encoding ascii
$name=('{0}_{1}_run{2}.png' -f $Aid,$Value,$Run)
$raw=Join-Path $rawdir $name
& $py -c "from PIL import ImageGrab; ImageGrab.grab(bbox=($wx,$wy,$wx+996,$wy+719),all_screens=True).save(r'$raw')"
$o=(& $py (Join-Path $here 'native_mod_amp.py') $raw $cal ([string]$wx) ([string]$wy)) -join ' ; '
"${Aid}=$Value run=$Run $o"
