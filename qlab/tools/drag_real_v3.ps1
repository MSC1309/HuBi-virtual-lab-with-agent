param(
 [Parameter(Mandatory)][int]$SourceX,[Parameter(Mandatory)][int]$SourceY,
 [Parameter(Mandatory)][int]$TargetX,[Parameter(Mandatory)][int]$TargetY,
 [Parameter(Mandatory)][string]$Tag,[Parameter(Mandatory)][string]$Out
)
# V3: genuine RELATIVE mouse-motion events during button-down.
# Old v1/v2 used SetCursorPos during the drag. The real renderer ignores those
# as drag motion: only a target ghost moved, leaving both visual and physical
# instrument behind. Relative mouse_event motion is recognised (verified r05).
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing; Add-Type -AssemblyName System.Windows.Forms
if(-not ('DragNative' -as [type])) {
Add-Type @"
using System; using System.Runtime.InteropServices;
public class DragNative {
 [DllImport("user32.dll")] public static extern bool SetCursorPos(int x,int y);
 [DllImport("user32.dll")] public static extern bool GetCursorPos(out POINT p);
 [DllImport("user32.dll")] public static extern void mouse_event(uint f,int dx,int dy,uint d,UIntPtr e);
 [StructLayout(LayoutKind.Sequential)] public struct POINT{public int X,Y;}
 public static void Move(int dx,int dy,int ms){
   int n=Math.Max(1,(Math.Abs(dx)+Math.Abs(dy)+5)/6);
   int px=0,py=0;
   for(int i=1;i<=n;i++){
     int nx=(int)Math.Round((double)dx*i/n), ny=(int)Math.Round((double)dy*i/n);
     mouse_event(0x0001,nx-px,ny-py,0,UIntPtr.Zero); px=nx;py=ny;System.Threading.Thread.Sleep(ms);
   }
 }
}
"@
}
function Shot([string]$name){
 $b=[System.Windows.Forms.Screen]::PrimaryScreen.Bounds
 $bmp=New-Object System.Drawing.Bitmap($b.Width,$b.Height)
 $g=[System.Drawing.Graphics]::FromImage($bmp);$g.CopyFromScreen($b.Left,$b.Top,0,0,$b.Size);$g.Dispose()
 $bmp.Save((Join-Path $Out ($name+'.png')),[System.Drawing.Imaging.ImageFormat]::Png);$bmp.Dispose()
}
New-Item -ItemType Directory -Force $Out | Out-Null
[DragNative]::SetCursorPos($SourceX,$SourceY); Start-Sleep -Milliseconds 250
[DragNative]::mouse_event(2,0,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 320
$x2=$SourceX+20; $y2=$SourceY-15
[DragNative]::Move($x2-$SourceX,$y2-$SourceY,35); Start-Sleep -Milliseconds 250
Shot ($Tag+'_v3_hold')
$pt=New-Object DragNative+POINT
# mouse_event relative counts undergo pointer acceleration: requested deltas do
# not equal displayed pixel displacement. Close the loop on actual cursor pos.
for($pass=0;$pass -lt 10;$pass++){
 [DragNative]::GetCursorPos([ref]$pt)|Out-Null
 $ex=$TargetX-$pt.X; $ey=$TargetY-$pt.Y
 "$Tag pass=$pass actual=$($pt.X),$($pt.Y) err=$ex,$ey"
 if([math]::Abs($ex) -le 1 -and [math]::Abs($ey) -le 1){break}
 [DragNative]::Move($ex,$ey,35); Start-Sleep -Milliseconds 180
}
Start-Sleep -Milliseconds 400
"$Tag realcursor=$($pt.X),$($pt.Y) wanted=$TargetX,$TargetY"
Shot ($Tag+'_v3_over')
# Tiny real-motion settle cells near the target before committing release.
[DragNative]::Move(1,0,45); [DragNative]::Move(-1,0,45); Start-Sleep -Milliseconds 350
[DragNative]::mouse_event(4,0,0,0,[UIntPtr]::Zero); Start-Sleep -Milliseconds 800
Shot ($Tag+'_v3_placed')
"OK $Tag"
