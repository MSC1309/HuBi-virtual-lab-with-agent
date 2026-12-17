[CmdletBinding()]
param(
    [int[]]$Tasks = @(1,2,3,4,5,6,7,8),
    [string]$RunId = (Get-Date -Format 'yyyyMMdd_HHmmss'),
    [int]$AcquireMs = 3500,
    [int]$SettleMs = 900,
    [double]$NearPeakBand = 6.0,
    [double]$TieBand = 2.0,
    [int]$TieReps = 1,
    [switch]$NoSubmit,
    [switch]$NoFinal
)

# Official-procedure MRI assistant.
# Prerequisite: a FRESH Main.exe attempt has been opened in Edge and its data
# window is showing the initial Q1 form.  No experiment answers need be filled.
# The script then performs reset -> native GS -> 采样/显示模数据 -> numeric
# peak -> current-task submission for each requested question.
$ErrorActionPreference = 'Stop'
$tools = $PSScriptRoot
$root = Split-Path $tools -Parent
$repoRoot = Split-Path $root -Parent
$agent = Join-Path $repoRoot 'scripts\win32\Invoke-Agent.ps1'
$measure = Join-Path $tools 'native_mod_peak.ps1'
$submitCurrent = Join-Path $tools 'run8.ps1'
$runDir = Join-Path $root ('auto_runs\' + $RunId)
if (-not (Test-Path $runDir)) { New-Item -ItemType Directory -Path $runDir -Force | Out-Null }
$csv = Join-Path $runDir 'measurements.csv'
Set-Content -Path $csv -Value 'task,param,value,peak,run,time' -Encoding ascii
$answerPath = Join-Path $runDir 'answers.json'
$logPath = Join-Path $runDir 'round.log'
$itemY = @{ 1=483; 2=516; 3=550; 4=584; 5=618; 6=652; 7=685; 8=719 }
$paramByTask = @{ 1='tbP1'; 2='tbP1'; 3='tbP1'; 4='tbP1'; 5='tbP1'; 6='tbRFAmp1'; 7='tbRFAmp1'; 8='tbRFAmp1' }
$answers = @{ vals=@{}; tv=@{ '3'='50'; '4'='176.4'; '5'='176.4' } }
$mainPid = (Get-Process Main | Select-Object -First 1).Id
$mainHwnd = [int64](Get-Process -Id $mainPid).MainWindowHandle
$script:measureRun = 0

function Say($s) {
    $line = '[{0}] {1}' -f (Get-Date -Format 'HH:mm:ss'), $s
    Write-Output $line
    Add-Content -Path $logPath -Value $line -Encoding utf8
}
function Send($obj) { & $agent -Json ($obj | ConvertTo-Json -Compress -Depth 8) }
function Dump($hwnd) { ((& $agent -Json ('{"op":"sdump","hwnd":' + $hwnd + '}')) -join "`n") }
function Click($x,$y,$n=1) { Send @{op='riclick';sx=[int]$x;sy=[int]$y;n=$n} | Out-Null }
function SleepMs($n) { Start-Sleep -Milliseconds $n }
function AllWindows { ((& $agent -Json '{"op":"allwins"}') -join "`n") }
function BoundsOf($text,$pattern) {
    $m = [regex]::Match($text,$pattern)
    if (-not $m.Success) { return $null }
    return @([int]$m.Groups[1].Value,[int]$m.Groups[2].Value,[int]$m.Groups[3].Value,[int]$m.Groups[4].Value)
}
function ClickBounds($b,$n=1) { Click ($b[0]+[int]($b[2]/2)) ($b[1]+[int]($b[3]/2)) $n }
function Get-Software {
    $w = AllWindows
    foreach ($l in ($w -split "`r?`n")) {
        if ($l -match ('hwnd=(\d+) pid=' + $mainPid + ' vis=True rect=(-?\d+),(-?\d+),(\d+),(\d+)')) {
            if ([int]$matches[4] -eq 996 -and [int]$matches[5] -eq 719) {
                return @{ hwnd=[int64]$matches[1]; rx=[int]$matches[2]; ry=[int]$matches[3]; w=996; h=719 }
            }
        }
    }
    return $null
}
function Get-SoftwareOrThrow {
    $sw = Get-Software
    if ($null -eq $sw) { throw 'WinMRI software window not found' }
    return $sw
}
function Close-Software {
    $sw = Get-Software
    if ($null -eq $sw) { return }
    Click ($sw.rx + $sw.w - 18) ($sw.ry + 12)
    for ($i=0; $i -lt 20; $i++) { SleepMs 200; if ($null -eq (Get-Software)) { return } }
    throw 'Software window did not close'
}
function Set-Field($sw,$aid,$value) {
    $t = Dump $sw.hwnd
    $b = BoundsOf $t ('ControlType\.Edit \|  \| ' + $aid + ' \| (\d+),(\d+),(\d+),(\d+)')
    if (-not $b) { throw "Field $aid not found" }
    ClickBounds $b
    SleepMs 220
    Send @{op='key';text='^a'} | Out-Null
    SleepMs 140
    Send @{op='key';text=[string]$value} | Out-Null
    SleepMs 190
    Send @{op='key';text='{TAB}'} | Out-Null
    SleepMs 500
    $shown = ((Send @{op='act';hwnd=$sw.hwnd;aid=$aid;do='get'}) -join ' ').Trim()
    if ($shown -notmatch ('value=' + [regex]::Escape([string]$value) + ' ')) { throw "Readback mismatch for ${aid}: $shown" }
}
function Select-Sequence($sw,$index) {
    $t = Dump $sw.hwnd
    $b = BoundsOf $t 'ControlType\.Custom \|  \| btnNew \| (\d+),(\d+),(\d+),(\d+)'
    if (-not $b) { throw 'New button not found' }
    ClickBounds $b 2
    SleepMs 1400
    $dx = $sw.rx - 782; $dy = $sw.ry - 337
    $map = @{ 1=616; 2=635; 3=654; 4=674; 5=694; 6=712; 7=732; 8=809 }
    Click (1050+$dx) ($map[$index]+$dy)
    SleepMs 450
    Click (1417+$dx) (820+$dy)
    SleepMs 1800
}
function Enable-ModulusMode($sw) {
    # Native top menu: 采样 -> 显示模数据 (the official time-domain modulus).
    Click ($sw.rx + 107) ($sw.ry + 34)
    SleepMs 550
    Click ($sw.rx + 150) ($sw.ry + 73)
    SleepMs 750
}
function Reset-ToTask($task) {
    Close-Software
    & $agent -Json ('{"op":"top","hwnd":' + $mainHwnd + '}') | Out-Null
    Click 996 726
    SleepMs 1100
    Click 896 $itemY[$task]
    SleepMs 1700
    Click 1238 737
    SleepMs 3800
}
function Initialize-Task {
    & (Join-Path $tools 'init_new.ps1') -MainHwnd $mainHwnd | Out-Null
    for ($i=0; $i -lt 20; $i++) { if (Get-Software) { return }; SleepMs 300 }
    throw 'Software did not open after initialization'
}
function Measure-Candidate($task,$aid,$value,$rawDir) {
    $script:measureRun++
    $o = & $measure -Aid $aid -Value $value -WaitMs $AcquireMs -SettleMs $SettleMs -Run $script:measureRun -RawDir $rawDir
    $s = ($o -join ' ')
    if ($s -notmatch 'MOD_PEAK ([-0-9.]+)') { throw "Native modulus measurement failed: $s" }
    $peak = [double]::Parse($matches[1],[Globalization.CultureInfo]::InvariantCulture)
    Add-Content -Path $csv -Value ("{0},{1},{2},{3},{4},{5}" -f $task,$aid,$value,$peak,$script:measureRun,(Get-Date -Format o)) -Encoding ascii
    return $peak
}
function Save-Answers {
    $answers | ConvertTo-Json -Depth 8 | Set-Content -Path $answerPath -Encoding UTF8
}

Say "run=$RunId tasks=$($Tasks -join ',') acquire=${AcquireMs}ms settle=${SettleMs}ms"
    $first = $true
foreach ($task in $Tasks) {
    if ($task -lt 1 -or $task -gt 8) { throw "Invalid task $task" }
    if ($first) {
        # Always consume the freshly launched default view by explicitly
        # selecting the requested task (even for Q1).  This gives one known
        # chooser state before power-on and avoids toggling already-on units.
        $w0 = AllWindows
        foreach ($l in ($w0 -split "`r?`n")) {
            if ($l -match ('hwnd=\d+ pid=' + $mainPid + ' vis=True rect=(-?\d+),(-?\d+),(\d+),(\d+)')) {
                $ww=[int]$matches[3]; $hh=[int]$matches[4]
                if ($ww -ge 650 -and $ww -le 690 -and $hh -ge 490 -and $hh -le 570) {
                    Click ([int]$matches[1]+$ww-17) ([int]$matches[2]+12)
                    SleepMs 750
                    break
                }
            }
        }
        Click 896 $itemY[$task]
        SleepMs 1700
        Click 1238 737
        SleepMs 3800
        Initialize-Task
        $first = $false
    } else {
        Reset-ToTask $task
        Initialize-Task
    }
    $sw = Get-SoftwareOrThrow
    if ($task -ge 6) {
        Select-Sequence $sw 6   # S_SP1D is the official tuning sequence for Q6-Q8
        $sw = Get-SoftwareOrThrow
    }
    Enable-ModulusMode $sw
    Set-Field $sw 'tbO1' '438'
    $aid = $paramByTask[$task]
    $rawDir = 'auto_runs\' + $RunId + '\raw'
    $vals = @{}
    foreach ($v in @(14,16,18,20,22,24)) { $vals[$v] = Measure-Candidate $task $aid $v $rawDir }
    $mx = ($vals.Values | Measure-Object -Maximum).Maximum
    $band = [Math]::Max($NearPeakBand, 0.035 * $mx)
    $odds = @()
    $cs = @(14,16,18,20,22,24)
    for ($j=0; $j -lt $cs.Count-1; $j++) {
        if ($vals[$cs[$j]] -ge ($mx-$band) -or $vals[$cs[$j+1]] -ge ($mx-$band)) {
            $odd = [int](($cs[$j]+$cs[$j+1])/2)
            if (-not $vals.ContainsKey($odd)) { $odds += $odd }
        }
    }
    if ($vals[14] -eq $mx) { $odds += 13 }
    if ($vals[24] -eq $mx) { $odds += 25 }
    foreach ($v in ($odds | Select-Object -Unique)) { $vals[$v] = Measure-Candidate $task $aid $v $rawDir }
    # Recheck only the two closest contenders, and only when they are tied
    # within readout noise.  Other candidates are never re-acquired.
    $sorted = $vals.GetEnumerator() | Sort-Object Value -Descending
    $top1 = $sorted[0]; $top2 = $sorted[1]
    $reps = @{}
    if ($TieReps -gt 0 -and ($top1.Value-$top2.Value) -le [Math]::Max($TieBand,0.012*$mx)) {
        foreach ($v in @([int]$top1.Key,[int]$top2.Key)) {
            $extra = @()
            for ($r=0; $r -lt $TieReps; $r++) { $extra += Measure-Candidate $task $aid $v $rawDir }
            $avg = (($vals[$v] + ($extra | Measure-Object -Sum).Sum) / (1+$extra.Count))
            $reps[$v] = $avg
        }
    }
    $final = @{}
    foreach ($v in $vals.Keys) { $final[$v] = $vals[$v] }
    foreach ($v in $reps.Keys) { $final[$v] = $reps[$v] }
    $bestEntry = $final.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 1
    $best = [int]$bestEntry.Key
    $brief = ($final.GetEnumerator() | Sort-Object Key | ForEach-Object { '{0}={1:N1}' -f $_.Key,$_.Value }) -join ' '
    Say ("Q{0} native-modulus: {1}; chosen={2}" -f $task,$brief,$best)
    if ($NoSubmit) { continue }
    # Fill the official answer relationships, then submit WITHOUT resetting the
    # task (resetting would redraw and invalidate the just-measured target).
    if ($task -eq 1) { $answers.vals[[string]$task] = @('0.5','22.438',[string]$best) }
    elseif ($task -ge 2 -and $task -le 4) { $answers.vals[[string]$task] = @('0.5','22.438',[string]$best,[string](2*$best)) }
    elseif ($task -eq 5 -or $task -eq 6) { $answers.vals[[string]$task] = @('0.5','22.438',[string]$best) }
    else { $answers.vals[[string]$task] = @('0.5','22.438',[string]$best,[string](2*$best)) }
    Save-Answers
    Close-Software
    & $submitCurrent -StartAt $task -Max $task -NoFinal -CurrentTask -AnswerFile $answerPath
    Say "Q$task submitted from same active session"
}
if (-not $NoSubmit -and -not $NoFinal) {
    $out = & $agent -Json ('{"op":"act","hwnd":' + $mainHwnd + ',"aid":"ButtonExit","do":"invoke"}')
    SleepMs 1800
    $w = AllWindows
    $m = [regex]::Match($w,'hwnd=(\d+) pid=' + $mainPid + ' vis=True rect=(\d+),(\d+),378,140')
    if (-not $m.Success) { throw 'Final confirmation dialog not found' }
    $d = Dump ([int64]$m.Groups[1].Value)
    $b = BoundsOf $d 'btn01 \| (\d+),(\d+),(\d+),(\d+)'
    if (-not $b) { throw 'Final confirm button not found' }
    ClickBounds $b
    for ($i=0; $i -lt 50; $i++) { SleepMs 300; if (-not (Get-Process Main -ErrorAction SilentlyContinue)) { break } }
    Say 'Final submit confirmed; Main exited. Check official grade in Edge.'
}
Say ("done; answers={0}; measurements={1}" -f $answerPath,$csv)
