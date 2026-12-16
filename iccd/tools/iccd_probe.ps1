param([string]$Device='scope',[string]$Out="$env:LOCALAPPDATA\USTCORILabAgent\probe.png",[string]$Log="$env:LOCALAPPDATA\USTCORILabAgent\probe.log",[switch]$KeepOpen)
$ErrorActionPreference='Stop'
foreach($p in @($Out,$Log)){ $parent=Split-Path -Parent $p; if($parent -and -not (Test-Path $parent)){ New-Item -ItemType Directory -Force -Path $parent | Out-Null } }
Add-Type -AssemblyName System.Drawing
Add-Type -TypeDefinition @'
using System; using System.Text; using System.Runtime.InteropServices;
public class IccdProbe {
 [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int cx, int cy, uint flags);
 [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
 [DllImport("user32.dll")] public static extern void mouse_event(uint flags, uint dx, uint dy, uint data, UIntPtr extra);
 [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
 [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
 [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowTextW(IntPtr h, StringBuilder s, int n);
 [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
 [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc p, IntPtr l);
 [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int cmd);
 [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
 [DllImport("user32.dll")] public static extern IntPtr SetThreadDpiAwarenessContext(IntPtr v);
 public delegate bool EnumProc(IntPtr h, IntPtr l);
 [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L,T,R,B; }
}
'@
[void][IccdProbe]::SetProcessDPIAware()
try{[void][IccdProbe]::SetThreadDpiAwarenessContext([IntPtr](-4))}catch{}
"START probe $Device $(Get-Date -Format HH:mm:ss)" | Set-Content -Path $Log -Encoding utf8
$proc=Get-Process Main | Where-Object {$_.MainWindowHandle -ne 0} | Select-Object -First 1
$main=[IntPtr]$proc.MainWindowHandle; $mainPid=[uint32]$proc.Id
function RectOf([IntPtr]$h){$r=New-Object IccdProbe+RECT;[void][IccdProbe]::GetWindowRect($h,[ref]$r);return $r}
function Emit([string]$s){[IO.File]::AppendAllText($Log,$s+"`r`n",[Text.Encoding]::UTF8)}
$map=@{scope=@('示波器',580,845); sig=@('信号发生器',350,836); pulse=@('高压脉冲发生器',615,920); mfc=@('流量控制显示仪',330,940); dc=@('直流电源',335,892); helium=@('氦气瓶',160,860)}
$info=$map[$Device]; $title=$info[0]; $ox=[double]$info[1]; $oy=[double]$info[2]
try{
 for($i=0;$i -lt 30;$i++){[void][IccdProbe]::ShowWindow($main,9);[void][IccdProbe]::SetWindowPos($main,[IntPtr](-1),400,90,1527,1110,0x0040);Start-Sleep -Milliseconds 30;$r=RectOf $main;if($r.L -eq 400 -and $r.T -eq 90 -and ($r.R-$r.L) -eq 1527 -and ($r.B-$r.T) -ge 1080){break}}
 Emit "main rect=$($r.L),$($r.T),$($r.R-$r.L),$($r.B-$r.T) target=$title rel=$ox,$oy"
 function FindWin([string]$want){$script:found=[IntPtr]::Zero;$script:want2=$want;$cb=[IccdProbe+EnumProc]{param($h,$l);if(-not [IccdProbe]::IsWindowVisible($h)){return $true};$p=[uint32]0;[void][IccdProbe]::GetWindowThreadProcessId($h,[ref]$p);if($p -ne $mainPid){return $true};$sb=New-Object Text.StringBuilder 256;[void][IccdProbe]::GetWindowTextW($h,$sb,256);if($sb.ToString() -like "*$($script:want2)*"){$script:found=$h;return $false};return $true};[void][IccdProbe]::EnumWindows($cb,[IntPtr]::Zero);return $script:found}
 $sx=$r.L+[int]$ox;$sy=$r.T+[int]$oy
 [void][IccdProbe]::SetCursorPos($sx,$sy);Start-Sleep -Milliseconds 20
 for($j=0;$j -lt 2;$j++){[IccdProbe]::mouse_event(0x2,0,0,0,[UIntPtr]::Zero);Start-Sleep -Milliseconds 35;[IccdProbe]::mouse_event(0x4,0,0,0,[UIntPtr]::Zero);if($j -eq 0){Start-Sleep -Milliseconds 70}}
 $w=[IntPtr]::Zero
 for($i=0;$i -lt 30;$i++){Start-Sleep -Milliseconds 100;$w=FindWin $title;if($w -ne [IntPtr]::Zero){break}}
 Emit "opened at ${sx},${sy} hwnd=$w"
 if($w -eq [IntPtr]::Zero){
   $fr=RectOf $main;Emit "after click main rect=$($fr.L),$($fr.T),$($fr.R-$fr.L),$($fr.B-$fr.T)"
   $fb=New-Object System.Drawing.Bitmap(1527,1110);$fg=[System.Drawing.Graphics]::FromImage($fb);$fg.CopyFromScreen(400,90,0,0,(New-Object System.Drawing.Size(1527,1110)));$fg.Dispose();$fb.Save($Out+'.fail.png',[System.Drawing.Imaging.ImageFormat]::Png);$fb.Dispose()
   throw "Could not open $title"
 }
 [void][IccdProbe]::SetWindowPos($w,[IntPtr](-1),0,0,0,0,0x13);Start-Sleep -Milliseconds 450
 $wr=RectOf $w;$rw=$wr.R-$wr.L;$rh=$wr.B-$wr.T;Emit "win rect=$($wr.L),$($wr.T),$rw,$rh"
 $bmp=New-Object System.Drawing.Bitmap($rw,$rh);$g=[System.Drawing.Graphics]::FromImage($bmp);$g.CopyFromScreen($wr.L,$wr.T,0,0,(New-Object System.Drawing.Size($rw,$rh)));$g.Dispose();$bmp.Save($Out,[System.Drawing.Imaging.ImageFormat]::Png);$bmp.Dispose()
 # close inspected device view (does not change power state)
 $cx=$wr.R-16;$cy=$wr.T+12;[void][IccdProbe]::SetCursorPos($cx,$cy);Start-Sleep -Milliseconds 20;[IccdProbe]::mouse_event(0x2,0,0,0,[UIntPtr]::Zero);Start-Sleep -Milliseconds 30;[IccdProbe]::mouse_event(0x4,0,0,0,[UIntPtr]::Zero);Start-Sleep -Milliseconds 350
 Emit "closed view"
}catch{Emit "ERROR $($_.Exception.Message) line $($_.InvocationInfo.ScriptLineNumber)"}
finally{if(-not $KeepOpen){try{[void][IccdProbe]::ShowWindow($main,6)}catch{}};Emit "DONE $(Get-Date -Format HH:mm:ss)"}
