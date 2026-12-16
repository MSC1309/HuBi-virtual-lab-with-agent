param([string]$Title='',[string]$Actions='',[string]$Out="$env:LOCALAPPDATA\USTCORILabAgent\clickseq.png",[string]$Log="$env:LOCALAPPDATA\USTCORILabAgent\clickseq.log")
$ErrorActionPreference='Stop'
foreach($p in @($Out,$Log)){ $parent=Split-Path -Parent $p; if($parent -and -not (Test-Path $parent)){ New-Item -ItemType Directory -Force -Path $parent | Out-Null } }
Add-Type -AssemblyName System.Drawing
Add-Type -TypeDefinition @'
using System; using System.Text; using System.Runtime.InteropServices;
public class IccdClickSeq {
 [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int cx, int cy, uint flags);
 [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
 [DllImport("user32.dll")] public static extern void mouse_event(uint flags, uint dx, uint dy, uint data, UIntPtr extra);
 [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
 [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
 [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowTextW(IntPtr h, StringBuilder s, int n);
 [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
 [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc p, IntPtr l);
 [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
 [DllImport("user32.dll")] public static extern IntPtr SetThreadDpiAwarenessContext(IntPtr v);
 public delegate bool EnumProc(IntPtr h, IntPtr l);
 [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L,T,R,B; }
}
'@
[void][IccdClickSeq]::SetProcessDPIAware(); try{[void][IccdClickSeq]::SetThreadDpiAwarenessContext([IntPtr](-4))}catch{}
"START clickseq $Title $(Get-Date -Format HH:mm:ss)" | Set-Content -Path $Log -Encoding utf8
function Emit([string]$s){[IO.File]::AppendAllText($Log,$s+"`r`n",[Text.Encoding]::UTF8)}
$proc=Get-Process Main | Where-Object {$_.MainWindowHandle -ne 0} | Select-Object -First 1
$mainPid=[uint32]$proc.Id
function RectOf([IntPtr]$h){$r=New-Object IccdClickSeq+RECT;[void][IccdClickSeq]::GetWindowRect($h,[ref]$r);return $r}
function FindWin([string]$want){$script:found=[IntPtr]::Zero;$script:want2=$want;$cb=[IccdClickSeq+EnumProc]{param($h,$l);if(-not [IccdClickSeq]::IsWindowVisible($h)){return $true};$p=[uint32]0;[void][IccdClickSeq]::GetWindowThreadProcessId($h,[ref]$p);if($p -ne $mainPid){return $true};$sb=New-Object Text.StringBuilder 256;[void][IccdClickSeq]::GetWindowTextW($h,$sb,256);if($sb.ToString() -like "*$($script:want2)*"){$script:found=$h;return $false};return $true};[void][IccdClickSeq]::EnumWindows($cb,[IntPtr]::Zero);return $script:found}
try{
 if(-not $Title.Trim()){ $h=[IntPtr]$proc.MainWindowHandle } else { $h=FindWin $Title }
 if($h -eq [IntPtr]::Zero){throw "window not found: $Title"}
 [void][IccdClickSeq]::SetWindowPos($h,[IntPtr](-1),0,0,0,0,0x13);Start-Sleep -Milliseconds 200
 foreach($act in ($Actions -split ';')){
  if(-not $act.Trim()){continue}
  $a=$act -split ','; $kind=$a[0]; $rx=[double]$a[1]; $ry=[double]$a[2]; $delay=350; if($kind -notmatch '^D' -and $a.Count -gt 3){$delay=[int]$a[3]}
  $r=RectOf $h; $sx=[int]($r.L+$rx);$sy=[int]($r.T+$ry)
  if($kind -eq 'D' -or $kind -eq 'DR'){ # drag: rx,ry,dx,dy,durationMs
    $dx=[int]$a[3];$dy=[int]$a[4];$dur=[int]$a[5]; $delay=800; if($a.Count -gt 6){$delay=[int]$a[6]}
    [void][IccdClickSeq]::SetCursorPos($sx,$sy);Start-Sleep -Milliseconds 120
    $rightDown=0x8; $rightUp=0x10; $leftDown=0x2; $leftUp=0x4
    if($kind -eq 'D'){[IccdClickSeq]::mouse_event($leftDown,0,0,0,[UIntPtr]::Zero)}else{[IccdClickSeq]::mouse_event($rightDown,0,0,0,[UIntPtr]::Zero)}
    Start-Sleep -Milliseconds 120
    $steps=[Math]::Max(2,[int]($dur/30))
    for($i=1;$i -le $steps;$i++){[void][IccdClickSeq]::SetCursorPos([int]($sx+$dx*$i/$steps),[int]($sy+$dy*$i/$steps));Start-Sleep -Milliseconds ([int]($dur/$steps))}
    Start-Sleep -Milliseconds 120
    if($kind -eq 'D'){[IccdClickSeq]::mouse_event($leftUp,0,0,0,[UIntPtr]::Zero)}else{[IccdClickSeq]::mouse_event($rightUp,0,0,0,[UIntPtr]::Zero)}
    Emit "drag $kind from $sx,$sy d=$dx,$dy dur=$dur rect=$($r.L),$($r.T)"
  } else {
    [void][IccdClickSeq]::SetCursorPos($sx,$sy);Start-Sleep -Milliseconds 25
    $nclick=1; if($a.Count -gt 3 -and [int]$a[3] -gt 1){$nclick=[int]$a[3]}
    for($j=0;$j -lt $nclick;$j++){
      if($kind -eq 'L'){[IccdClickSeq]::mouse_event(0x2,0,0,0,[UIntPtr]::Zero);Start-Sleep -Milliseconds 35;[IccdClickSeq]::mouse_event(0x4,0,0,0,[UIntPtr]::Zero)}else{[IccdClickSeq]::mouse_event(0x8,0,0,0,[UIntPtr]::Zero);Start-Sleep -Milliseconds 35;[IccdClickSeq]::mouse_event(0x10,0,0,0,[UIntPtr]::Zero)}
      if($j -lt $nclick-1){Start-Sleep -Milliseconds 70}
    }
    Emit "click $kind at $sx,$sy rect=$($r.L),$($r.T)"
  }
  Start-Sleep -Milliseconds $delay
 }
 Start-Sleep -Milliseconds 700
 $r=RectOf $h; $rw=$r.R-$r.L;$rh=$r.B-$r.T
 $bmp=New-Object System.Drawing.Bitmap($rw,$rh);$g=[System.Drawing.Graphics]::FromImage($bmp);$g.CopyFromScreen($r.L,$r.T,0,0,(New-Object System.Drawing.Size($rw,$rh)));$g.Dispose();$bmp.Save($Out,[System.Drawing.Imaging.ImageFormat]::Png);$bmp.Dispose()
 Emit "captured $rw x $rh rect=$($r.L),$($r.T)"
}catch{Emit "ERROR $($_.Exception.Message) line $($_.InvocationInfo.ScriptLineNumber)"}
Emit "DONE $(Get-Date -Format HH:mm:ss)"
