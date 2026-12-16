param(
  [int]$Hwnd = 0,
  [string]$Dir = ""
)
if (-not $Dir) { $Dir = Join-Path $env:LOCALAPPDATA "USTCORILabAgent" }
New-Item -ItemType Directory -Force -Path $Dir | Out-Null
$ErrorActionPreference = "Continue"
Add-Type -AssemblyName UIAutomationClient
Add-Type -AssemblyName UIAutomationTypes
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Windows.Forms

$src = @"
using System; using System.Text; using System.Runtime.InteropServices;
public class U2 {
  [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr a, int x,int y,int cx,int cy,uint f);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool ScreenToClient(IntPtr h, ref POINT p);
  [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr h, ref POINT p);
  [DllImport("user32.dll")] public static extern IntPtr SendMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("user32.dll", EntryPoint="SendMessageW", CharSet=CharSet.Unicode)] public static extern IntPtr SendMessageStr(IntPtr h, uint m, IntPtr w, string l);
  [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr hdc, uint f);
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] public static extern bool IsWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern IntPtr SetThreadDpiAwarenessContext(IntPtr v);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowTextW(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc p, IntPtr l);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern bool GetCursorPos(out POINT p);
  [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint d, UIntPtr e);
  [DllImport("user32.dll")] public static extern IntPtr WindowFromPoint(POINT p);
  [DllImport("user32.dll")] public static extern IntPtr GetAncestor(IntPtr h, uint ga);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  public delegate bool EnumProc(IntPtr h, IntPtr l);
  [StructLayout(LayoutKind.Sequential)] public struct RECT{public int L,T,R,B;}
  [StructLayout(LayoutKind.Sequential)] public struct POINT{public int X,Y;}
}
"@
Add-Type -TypeDefinition $src
Add-Type -TypeDefinition @"
using System; using System.Text; using System.Runtime.InteropServices;
public class U3 {
  [DllImport("user32.dll")] public static extern bool EnumChildWindows(IntPtr h, EnumProc p, IntPtr l);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetClassNameW(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowTextW(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern int GetWindowLong(IntPtr h, int i);
  [DllImport("user32.dll")] public static extern IntPtr GetWindow(IntPtr h, uint c);
  [DllImport("user32.dll")] public static extern int GetDlgCtrlID(IntPtr h);
  [DllImport("user32.dll")] public static extern IntPtr GetDlgItem(IntPtr h, int id);
  [DllImport("user32.dll", EntryPoint="SendMessageW", CharSet=CharSet.Unicode)] public static extern IntPtr SendMessageStr(IntPtr h, uint m, IntPtr w, string l);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc p, IntPtr l);
  public delegate bool EnumProc(IntPtr h, IntPtr l);
  [StructLayout(LayoutKind.Sequential)] public struct RECT{public int L,T,R,B;}
}
"@
[void][U2]::SetProcessDPIAware()
try { [void][U2]::SetThreadDpiAwarenessContext([IntPtr](-4)) } catch {}

$cmdFile = Join-Path $Dir "cmd.json"
$resFile = Join-Path $Dir "res.json"
$stateFile = Join-Path $Dir "agent.state"
"agent started $(Get-Date -Format HH:mm:ss) pid=$PID hwnd=$Hwnd admin=$(([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator))" | Out-File $stateFile -Encoding utf8

function Get-Pid2 {
  $p = [uint32]0
  [void][U2]::GetWindowThreadProcessId([IntPtr]$Hwnd, [ref]$p)
  return [int]$p
}

function Get-TopWins {
  $pid2 = Get-Pid2
  $script:targetPid = $pid2
  $list = New-Object System.Collections.ArrayList
  $script:winlist = $list
  $cb = [U3+EnumProc]{
    param($ch, $l)
    $p = [uint32]0
    [void][U2]::GetWindowThreadProcessId($ch, [ref]$p)
    if ($p -eq $script:targetPid) { [void]$script:winlist.Add($ch) }
    return $true
  }
  [void][U3]::EnumWindows($cb, [IntPtr]::Zero)
  $els = New-Object System.Collections.ArrayList
  foreach ($h in $list) {
    try {
      if (-not [U3]::IsWindowVisible($h)) { continue }
      $e = [System.Windows.Automation.AutomationElement]::FromHandle($h)
      if ($null -ne $e) { [void]$els.Add($e) }
    } catch {}
  }
  return $els
}

function Match-El($e, $name, $aid, $type, $en) {
  try {
    if ($aid) { if ($e.Current.AutomationId -ne $aid) { return $false } }
    if ($type) { if ($e.Current.ControlType.ProgrammaticName -notlike "*$type*") { return $false } }
    if ($name) {
      if ($name.EndsWith("*")) { if ($e.Current.Name -notlike $name) { return $false } }
      elseif ($name -eq "@re") { }
      elseif (-not $name.StartsWith("/")) { if ($e.Current.Name -ne $name) { return $false } }
      else { $rx = $name.Substring(1); if ($e.Current.Name -notmatch $rx) { return $false } }
    }
    if ($en -and (-not $e.Current.IsEnabled)) { return $false }
    return $true
  } catch { return $false }
}

function Find-All2($name, $aid, $type, $en) {
  $out = New-Object System.Collections.ArrayList
  foreach ($w in Get-TopWins) {
    $kids = $null
    try { $kids = $w.FindAll([System.Windows.Automation.TreeScope]::Descendants, [System.Windows.Automation.Condition]::TrueCondition) } catch { continue }
    foreach ($k in $kids) { if (Match-El $k $name $aid $type $en) { [void]$out.Add($k) } }
  }
  return $out
}

function Find-One($name, $aid, $type, $en, $nth) {
  $all = Find-All2 $name $aid $type $en
  if ($all.Count -eq 0) { return $null }
  $n = 0
  if ($null -ne $nth) { $n = [int]$nth }
  if ($n -ge $all.Count) { return $null }
  return $all[$n]
}

function El-Hwnd($e) {
  try { $h = $e.Current.NativeWindowHandle; if ($h -ne 0) { return [IntPtr]$h } } catch {}
  try {
    $w = [System.Windows.Automation.TreeWalker]::ControlViewWalker
    $p = $w.GetParent($e); $g = 0
    while ($null -ne $p -and $g -lt 40) {
      $h = $p.Current.NativeWindowHandle
      if ($h -ne 0) { return [IntPtr]$h }
      $p = $w.GetParent($p); $g++
    }
  } catch {}
  return [IntPtr]$Hwnd
}

function El-Point($e) {
  try { $pt = $e.GetClickablePoint(); return @([int]$pt.X, [int]$pt.Y) } catch {}
  $r = $e.Current.BoundingRectangle
  return @([int]($r.X + $r.Width / 2), [int]($r.Y + $r.Height / 2))
}

function Do-Click($el, [int]$mode) {
  # mode 0 = single left, 1 = double left, 2 = right, 3 = two singles
  $h = El-Hwnd $el
  $pt = El-Point $el
  $p = New-Object U2+POINT
  $p.X = $pt[0]; $p.Y = $pt[1]
  [void][U2]::ScreenToClient($h, [ref]$p)
  $lp = [IntPtr](($p.X -band 0xFFFF) -bor (($p.Y -band 0xFFFF) -shl 16))
  [void][U2]::PostMessage($h, 0x0200, [IntPtr]::Zero, $lp)
  Start-Sleep -Milliseconds 40
  if ($mode -eq 2) {
    [void][U2]::PostMessage($h, 0x0204, [IntPtr]2, $lp)
    Start-Sleep -Milliseconds 40
    [void][U2]::PostMessage($h, 0x0205, [IntPtr]::Zero, $lp)
  } elseif ($mode -eq 1) {
    [void][U2]::PostMessage($h, 0x0201, [IntPtr]1, $lp); Start-Sleep -Milliseconds 30
    [void][U2]::PostMessage($h, 0x0202, [IntPtr]::Zero, $lp); Start-Sleep -Milliseconds 30
    [void][U2]::PostMessage($h, 0x0203, [IntPtr]1, $lp); Start-Sleep -Milliseconds 30
    [void][U2]::PostMessage($h, 0x0202, [IntPtr]::Zero, $lp)
  } elseif ($mode -eq 3) {
    for ($i = 0; $i -lt 2; $i++) {
      [void][U2]::PostMessage($h, 0x0201, [IntPtr]1, $lp); Start-Sleep -Milliseconds 60
      [void][U2]::PostMessage($h, 0x0202, [IntPtr]::Zero, $lp); Start-Sleep -Milliseconds 120
    }
  } else {
    [void][U2]::PostMessage($h, 0x0201, [IntPtr]1, $lp); Start-Sleep -Milliseconds 40
    [void][U2]::PostMessage($h, 0x0202, [IntPtr]::Zero, $lp)
  }
  Start-Sleep -Milliseconds 250
  return "click[$mode] $($pt[0]),$($pt[1]) -> hwnd=$($h.ToInt64()) client=$($p.X),$($p.Y)"
}

function Do-Pattern($el, $pat, $val) {
  $o = $null
  switch ($pat) {
    "invoke" { if ($el.TryGetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern, [ref]$o)) { $o.Invoke(); return "invoke ok" } }
    "expand" { if ($el.TryGetCurrentPattern([System.Windows.Automation.ExpandCollapsePattern]::Pattern, [ref]$o)) { $o.Expand(); return "expand ok" } }
    "collapse" { if ($el.TryGetCurrentPattern([System.Windows.Automation.ExpandCollapsePattern]::Pattern, [ref]$o)) { $o.Collapse(); return "collapse ok" } }
    "select" { if ($el.TryGetCurrentPattern([System.Windows.Automation.SelectionItemPattern]::Pattern, [ref]$o)) { $o.Select(); return "select ok" } }
    "toggle" { if ($el.TryGetCurrentPattern([System.Windows.Automation.TogglePattern]::Pattern, [ref]$o)) { $o.Toggle(); return "toggle ok -> " + $o.Current.ToggleState } }
    "set" { if ($el.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern, [ref]$o)) { $o.SetValue([string]$val); return "set ok" } }
    "get" { if ($el.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern, [ref]$o)) { return "value=" + $o.Current.Value } }
    "state" { }
  }
  if ($pat -eq "state") {
    $ts = ""; $ex = ""
    if ($el.TryGetCurrentPattern([System.Windows.Automation.TogglePattern]::Pattern, [ref]$o)) { $ts = " toggle=" + $o.Current.ToggleState }
    if ($el.TryGetCurrentPattern([System.Windows.Automation.ExpandCollapsePattern]::Pattern, [ref]$o)) { $ex = " expand=" + $o.Current.ExpandCollapseState }
    $v = ""
    if ($el.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern, [ref]$o)) { $v = " value=" + $o.Current.Value }
    return "state:" + $ts + $ex + $v
  }
  return "no pattern $pat"
}

function FmtI($v) {
  try {
    $d = [double]$v
    if ([double]::IsNaN($d) -or [double]::IsInfinity($d)) { return "-1" }
    return [string][int]$d
  } catch { return "-1" }
}
function Describe($e) {
  $r = $e.Current.BoundingRectangle
  return $e.Current.ControlType.ProgrammaticName + " | " + $e.Current.Name + " | " + $e.Current.AutomationId + " | " + (FmtI $r.X) + "," + (FmtI $r.Y) + "," + (FmtI $r.Width) + "," + (FmtI $r.Height) + " | en=" + $e.Current.IsEnabled
}

function Dump-Tree([int]$maxDepth) {
  $sb = New-Object System.Text.StringBuilder
  $walker = [System.Windows.Automation.TreeWalker]::ControlViewWalker
  foreach ($w in Get-TopWins) {
    $script:sb = $sb
    Walk3 $w 0 $walker $maxDepth
  }
  return $sb.ToString()
}
function Walk3($el, $d, $walker, $maxD) {
  if ($d -gt $maxD) { return }
  try {
    $r = $el.Current.BoundingRectangle
    $n = $el.Current.Name
    $aid = $el.Current.AutomationId
    $ct = $el.Current.ControlType.ProgrammaticName
    if ($n -or $aid) {
      $script:sb.AppendLine(("  " * $d) + $ct + " | " + $n + " | " + $aid + " | " + (FmtI $r.X) + "," + (FmtI $r.Y) + "," + (FmtI $r.Width) + "," + (FmtI $r.Height) + " | en=" + $el.Current.IsEnabled) | Out-Null
    }
    $c = $walker.GetFirstChild($el)
    $i = 0
    while ($null -ne $c -and $i -lt 400) { Walk3 $c ($d + 1) $walker $maxD; $c = $walker.GetNextSibling($c); $i++ }
  } catch {}
}

function Shot([string]$path) {
  $h = [IntPtr]$Hwnd
  $r = New-Object U2+RECT
  [void][U2]::GetWindowRect($h, [ref]$r)
  $w = $r.R - $r.L; $hh = $r.B - $r.T
  if ($w -le 0 -or $hh -le 0) { throw "bad rect" }
  $bmp = New-Object System.Drawing.Bitmap($w, $hh)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $hdc = $g.GetHdc()
  $okp = [U2]::PrintWindow($h, $hdc, 2)
  $g.ReleaseHdc($hdc)
  if (-not $okp) {
    $g.CopyFromScreen($r.L, $r.T, 0, 0, (New-Object System.Drawing.Size($w, $hh)))
  }
  $g.Dispose()
  $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
  return "shot=$($r.L),$($r.T),$w,$hh pw=$okp"
}

$lastId = 0
$stop = $false
while (-not $stop) {
  Start-Sleep -Milliseconds 100
  if (-not (Test-Path $cmdFile)) { continue }
  $raw = $null
  try { $raw = Get-Content $cmdFile -Raw -ErrorAction Stop } catch { continue }
  if (-not $raw) { continue }
  $cmd = $null
  try { $cmd = $raw | ConvertFrom-Json } catch { continue }
  if ($null -eq $cmd -or $cmd.id -le $lastId) { continue }
  $lastId = $cmd.id
  if (($cmd.PSObject.Properties.Name -contains "hwnd") -and $cmd.hwnd -and $cmd.op -ne "postclick" -and $cmd.op -ne "postdbl") { $Hwnd = [int]$cmd.hwnd }
  $msg = ""; $ok = $true
  try {
    switch ($cmd.op) {
      "act" {
        $el = Find-One $cmd.name $cmd.aid $cmd.type $cmd.en $cmd.nth
        if ($null -eq $el) { $ok = $false; $msg = "NOTFOUND name=$($cmd.name) aid=$($cmd.aid) type=$($cmd.type)" }
        else {
          $desc = Describe $el
          $what = $null
          if ($cmd.PSObject.Properties.Name -contains "do") { $what = $cmd.do } else { $what = "state" }
          switch ($what) {
            "click" { $msg = (Do-Click $el 0) + " | " + $desc }
            "dbl" { $msg = (Do-Click $el 1) + " | " + $desc }
            "twoclick" { $msg = (Do-Click $el 3) + " | " + $desc }
            "rclick" { $msg = (Do-Click $el 2) + " | " + $desc }
            "pos" { $msg = "pos only | " + $desc }
            default { $msg = (Do-Pattern $el $what $cmd.text) + " | " + $desc }
          }
        }
      }
      "find" {
        $all = Find-All2 $cmd.name $cmd.aid $cmd.type $cmd.en
        if ($all.Count -eq 0) { $ok = $false; $msg = "NONE" }
        else {
          $sb = New-Object System.Text.StringBuilder
          $i = 0
          foreach ($e in $all) { $sb.AppendLine("[$i] " + (Describe $e)) | Out-Null; $i++; if ($i -ge 40) { break } }
          $msg = "count=$($all.Count)`n" + $sb.ToString()
        }
      }
      "uia" { $d = 6; if ($cmd.PSObject.Properties.Name -contains "depth") { $d = [int]$cmd.depth }; $msg = Dump-Tree $d }
      "shot" { $msg = Shot $cmd.path }
      "resize" {
        [void][U2]::SetWindowPos([IntPtr]$Hwnd, [IntPtr]::Zero, [int]$cmd.x, [int]$cmd.y, [int]$cmd.w, [int]$cmd.h, 0x0004)
        Start-Sleep -Milliseconds 700
        $msg = "resized"
      }
      "restore" {
        [void][U2]::ShowWindow([IntPtr]$Hwnd, 9)
        Start-Sleep -Milliseconds 800
        $r = New-Object U2+RECT; [void][U2]::GetWindowRect([IntPtr]$Hwnd, [ref]$r)
        $msg = "restored $($r.L),$($r.T),$($r.R-$r.L),$($r.B-$r.T)"
      }
      "maximize" {
        [void][U2]::ShowWindow([IntPtr]$Hwnd, 3)
        Start-Sleep -Milliseconds 800
        $msg = "maximized"
      }
      "movehwnd" {
        [void][U2]::SetWindowPos([IntPtr][int64]$cmd.hwnd, [IntPtr]::Zero, [int]$cmd.x, [int]$cmd.y, [int]$cmd.w, [int]$cmd.h, 0x0004)
        Start-Sleep -Milliseconds 500
        $msg = "moved $($cmd.hwnd)"
      }
      "topprop" {
        [void][U2]::SetWindowPos([IntPtr][int64]$cmd.hwnd, [IntPtr](-1), 0,0,0,0, 0x0001 -bor 0x0002 -bor 0x0004)
        Start-Sleep -Milliseconds 300
        $msg = "topprop $($cmd.hwnd)"
      }
      "at" {
        $pt = New-Object U2+POINT; $pt.X = [int]$cmd.sx; $pt.Y = [int]$cmd.sy
        $h2 = [U2]::WindowFromPoint($pt)
        $sb2 = New-Object System.Text.StringBuilder 256
        [void][U3]::GetClassNameW($h2, $sb2, 256)
        $root = [U2]::GetAncestor($h2, 2)
        $sb3 = New-Object System.Text.StringBuilder 256
        [void][U3]::GetClassNameW($root, $sb3, 256)
        $fg = [U2]::GetForegroundWindow()
        $sb4 = New-Object System.Text.StringBuilder 256
        [void][U3]::GetClassNameW($fg, $sb4, 256)
        $msg = "at($($cmd.sx),$($cmd.sy)) hwnd=$($h2.ToInt64()) class=$sb2 root=$($root.ToInt64())/$sb3 fg=$($fg.ToInt64())/$sb4"
      }
      "draghold" {
        [void][U2]::SetCursorPos([int]$cmd.x1, [int]$cmd.y1)
        Start-Sleep -Milliseconds 250
        [U2]::mouse_event(0x0002, 0, 0, 0, [UIntPtr]::Zero)
        Start-Sleep -Milliseconds 200
        $steps = 18; if ($cmd.PSObject.Properties.Name -contains "steps") { $steps = [int]$cmd.steps }
        for ($i = 1; $i -le $steps; $i++) {
          $xx = [int]([int]$cmd.x1 + ([int]$cmd.x2 - [int]$cmd.x1) * $i / $steps)
          $yy = [int]([int]$cmd.y1 + ([int]$cmd.y2 - [int]$cmd.y1) * $i / $steps)
          [void][U2]::SetCursorPos($xx, $yy)
          Start-Sleep -Milliseconds 55
        }
        Start-Sleep -Milliseconds 300
        $msg = "draghold at $($cmd.x2),$($cmd.y2)"
      }
      "mouseup" {
        [U2]::mouse_event(0x0004, 0, 0, 0, [UIntPtr]::Zero)
        Start-Sleep -Milliseconds 250
        $msg = "mouseup"
      }
      "fillcell" {
        [void][U2]::SetCursorPos([int]$cmd.sx, [int]$cmd.sy)
        Start-Sleep -Milliseconds 120
        [U2]::mouse_event(0x0002, 0, 0, 0, [UIntPtr]::Zero)
        Start-Sleep -Milliseconds 45
        [U2]::mouse_event(0x0004, 0, 0, 0, [UIntPtr]::Zero)
        Start-Sleep -Milliseconds 180
        if ($cmd.PSObject.Properties.Name -contains "clear") {
          [System.Windows.Forms.SendKeys]::SendWait("^a")
          Start-Sleep -Milliseconds 90
        }
        [System.Windows.Forms.SendKeys]::SendWait([string]$cmd.text)
        Start-Sleep -Milliseconds 90
        $msg = "fillcell $($cmd.sx),$($cmd.sy) = $($cmd.text)"
      }
      "drag" {
        [void][U2]::SetCursorPos([int]$cmd.x1, [int]$cmd.y1)
        Start-Sleep -Milliseconds 250
        [U2]::mouse_event(0x0002, 0, 0, 0, [UIntPtr]::Zero)
        Start-Sleep -Milliseconds 200
        $steps = 18; if ($cmd.PSObject.Properties.Name -contains "steps") { $steps = [int]$cmd.steps }
        for ($i = 1; $i -le $steps; $i++) {
          $xx = [int]([int]$cmd.x1 + ([int]$cmd.x2 - [int]$cmd.x1) * $i / $steps)
          $yy = [int]([int]$cmd.y1 + ([int]$cmd.y2 - [int]$cmd.y1) * $i / $steps)
          [void][U2]::SetCursorPos($xx, $yy)
          Start-Sleep -Milliseconds 55
        }
        Start-Sleep -Milliseconds 250
        [U2]::mouse_event(0x0004, 0, 0, 0, [UIntPtr]::Zero)
        Start-Sleep -Milliseconds 250
        $msg = "drag $($cmd.x1),$($cmd.y1) -> $($cmd.x2),$($cmd.y2)"
      }
      "rect" {
        $r = New-Object U2+RECT; [void][U2]::GetWindowRect([IntPtr]$Hwnd, [ref]$r)
        $c = New-Object U2+RECT; [void][U2]::GetClientRect([IntPtr]$Hwnd, [ref]$c)
        $p = New-Object U2+POINT; [void][U2]::ClientToScreen([IntPtr]$Hwnd, [ref]$p)
        $msg = "win=$($r.L),$($r.T),$($r.R-$r.L),$($r.B-$r.T) client=$($c.R)x$($c.B) origin=$($p.X),$($p.Y)"
      }
      "wins" {
        $sb = New-Object System.Text.StringBuilder
        foreach ($w in Get-TopWins) {
          $h2 = 0; try { $h2 = $w.Current.NativeWindowHandle } catch {}
          $sb.AppendLine("hwnd=$h2 | " + $w.Current.ControlType.ProgrammaticName + " | " + $w.Current.Name + " | en=" + $w.Current.IsEnabled) | Out-Null
        }
        $msg = $sb.ToString()
      }
      "postdbl" {
        $h = [IntPtr][int64]$cmd.hwnd
        $lp = [IntPtr](([int]$cmd.x -band 0xFFFF) -bor (([int]$cmd.y -band 0xFFFF) -shl 16))
        [void][U2]::PostMessage($h, 0x0200, [IntPtr]::Zero, $lp)
        [void][U2]::PostMessage($h, 0x0201, [IntPtr]1, $lp)
        [void][U2]::PostMessage($h, 0x0202, [IntPtr]::Zero, $lp)
        [void][U2]::PostMessage($h, 0x0203, [IntPtr]1, $lp)
        [void][U2]::PostMessage($h, 0x0202, [IntPtr]::Zero, $lp)
        Start-Sleep -Milliseconds 400
        $msg = "postdbl $($cmd.x),$($cmd.y)"
      }
      "postclick" {
        $h = [IntPtr][int64]$cmd.hwnd
        $lp = [IntPtr](([int]$cmd.x -band 0xFFFF) -bor (([int]$cmd.y -band 0xFFFF) -shl 16))
        [void][U2]::PostMessage($h, 0x0200, [IntPtr]::Zero, $lp)
        Start-Sleep -Milliseconds 50
        [void][U2]::PostMessage($h, 0x0201, [IntPtr]1, $lp)
        Start-Sleep -Milliseconds 50
        [void][U2]::PostMessage($h, 0x0202, [IntPtr]::Zero, $lp)
        Start-Sleep -Milliseconds 300
        $msg = "postclick $($cmd.x),$($cmd.y)"
      }
      "rmouse" {
        $h = [IntPtr][int64]$cmd.hwnd
        $lp = [IntPtr](([int]$cmd.x -band 0xFFFF) -bor (([int]$cmd.y -band 0xFFFF) -shl 16))
        [void][U2]::PostMessage($h, 0x0200, [IntPtr]::Zero, $lp)
        Start-Sleep -Milliseconds 50
        [void][U2]::PostMessage($h, 0x0204, [IntPtr]2, $lp)
        Start-Sleep -Milliseconds 50
        [void][U2]::PostMessage($h, 0x0205, [IntPtr]::Zero, $lp)
        Start-Sleep -Milliseconds 300
        $msg = "rmouse $($cmd.x),$($cmd.y)"
      }
      "smove" {
        $h = [IntPtr][int64]$cmd.hwnd
        $lp = [IntPtr](([int]$cmd.x -band 0xFFFF) -bor (([int]$cmd.y -band 0xFFFF) -shl 16))
        [void][U2]::SendMessage($h, 0x0200, [IntPtr]::Zero, $lp)
        Start-Sleep -Milliseconds 250
        $msg = "smove $($cmd.x),$($cmd.y)"
      }
      "sclick" {
        $h = [IntPtr][int64]$cmd.hwnd
        $lp = [IntPtr](([int]$cmd.x -band 0xFFFF) -bor (([int]$cmd.y -band 0xFFFF) -shl 16))
        [void][U2]::SendMessage($h, 0x0200, [IntPtr]::Zero, $lp)
        Start-Sleep -Milliseconds 60
        [void][U2]::SendMessage($h, 0x0201, [IntPtr]1, $lp)
        Start-Sleep -Milliseconds 60
        [void][U2]::SendMessage($h, 0x0202, [IntPtr]::Zero, $lp)
        Start-Sleep -Milliseconds 250
        $msg = "sclick $($cmd.x),$($cmd.y)"
      }
      "sdbl" {
        $h = [IntPtr][int64]$cmd.hwnd
        $lp = [IntPtr](([int]$cmd.x -band 0xFFFF) -bor (([int]$cmd.y -band 0xFFFF) -shl 16))
        [void][U2]::SendMessage($h, 0x0200, [IntPtr]::Zero, $lp)
        Start-Sleep -Milliseconds 30
        [void][U2]::SendMessage($h, 0x0201, [IntPtr]1, $lp)
        Start-Sleep -Milliseconds 30
        [void][U2]::SendMessage($h, 0x0202, [IntPtr]::Zero, $lp)
        Start-Sleep -Milliseconds 30
        [void][U2]::SendMessage($h, 0x0203, [IntPtr]1, $lp)
        Start-Sleep -Milliseconds 30
        [void][U2]::SendMessage($h, 0x0202, [IntPtr]::Zero, $lp)
        Start-Sleep -Milliseconds 350
        $msg = "sdbl $($cmd.x),$($cmd.y)"
      }
      "key" {
        [System.Windows.Forms.SendKeys]::SendWait($cmd.text)
        Start-Sleep -Milliseconds 300
        $msg = "key $($cmd.text)"
      }
      "settxt" {
        $h = [IntPtr][int64]$cmd.hwnd
        $ip = [U2]::SendMessageStr($h, 0x000C, [IntPtr]::Zero, [string]$cmd.text)
        $msg = "settxt -> $($ip.ToInt64())"
      }
      "raw" {
        $h = [IntPtr][int64]$cmd.hwnd
        $r = [U2]::SendMessage($h, [uint32]$cmd.msg, [IntPtr][int64]$cmd.wp, [IntPtr][int64]$cmd.lp)
        $msg = "raw -> $($r.ToInt64())"
      }
      "childs" {
        $h = [IntPtr][int64]$cmd.hwnd
        $sb = New-Object System.Text.StringBuilder
        $cb = [U3+EnumProc]{
          param($ch, $l)
          $cn = New-Object System.Text.StringBuilder 256
          [void][U3]::GetClassNameW($ch, $cn, 256)
          $tt = New-Object System.Text.StringBuilder 256
          [void][U3]::GetWindowTextW($ch, $tt, 256)
          $rr = New-Object U3+RECT
          [void][U3]::GetWindowRect($ch, [ref]$rr)
          $script:cbsb.AppendLine("hwnd=$($ch.ToInt64()) class=$cn vis=$([U3]::IsWindowVisible($ch)) rect=$($rr.L),$($rr.T),$($rr.R-$rr.L),$($rr.B-$rr.T) text=$tt") | Out-Null
          return $true
        }
        $script:cbsb = $sb
        [void][U3]::EnumChildWindows($h, $cb, [IntPtr]::Zero)
        $cn0 = New-Object System.Text.StringBuilder 256
        [void][U3]::GetClassNameW($h, $cn0, 256)
        $msg = "self class=$cn0`n" + $sb.ToString()
      }
      "wclass" {
        $h = [IntPtr][int64]$cmd.hwnd
        $cn0 = New-Object System.Text.StringBuilder 256
        [void][U3]::GetClassNameW($h, $cn0, 256)
        $msg = "class=$cn0 style=$([U3]::GetWindowLong($h,-16)) ex=$([U3]::GetWindowLong($h,-20)) owner=$([U3]::GetWindow($h,4))"
      }
      "top" {
        [void][U2]::SetWindowPos([IntPtr]$Hwnd, [IntPtr](-1), 0, 0, 0, 0, 0x0013)
        Start-Sleep -Milliseconds 200
        $msg = "topmost on"
      }
      "untop" {
        [void][U2]::SetWindowPos([IntPtr]$Hwnd, [IntPtr](-2), 0, 0, 0, 0, 0x0013)
        Start-Sleep -Milliseconds 200
        $msg = "topmost off"
      }
      "riclick" {
        [void][U2]::SetCursorPos([int]$cmd.sx, [int]$cmd.sy)
        Start-Sleep -Milliseconds 150
        $n = 1; if ($cmd.PSObject.Properties.Name -contains "n") { $n = [int]$cmd.n }
        for ($i = 0; $i -lt $n; $i++) {
          [U2]::mouse_event(0x0002, 0, 0, 0, [UIntPtr]::Zero)
          Start-Sleep -Milliseconds 40
          [U2]::mouse_event(0x0004, 0, 0, 0, [UIntPtr]::Zero)
          Start-Sleep -Milliseconds 90
        }
        Start-Sleep -Milliseconds 250
        $msg = "riclick $($cmd.sx),$($cmd.sy) n=$n"
      }
      "rirclick" {
        [void][U2]::SetCursorPos([int]$cmd.sx, [int]$cmd.sy)
        Start-Sleep -Milliseconds 150
        [U2]::mouse_event(0x0008, 0, 0, 0, [UIntPtr]::Zero)
        Start-Sleep -Milliseconds 40
        [U2]::mouse_event(0x0010, 0, 0, 0, [UIntPtr]::Zero)
        Start-Sleep -Milliseconds 250
        $msg = "rirclick $($cmd.sx),$($cmd.sy)"
      }
      "rimove" {
        [void][U2]::SetCursorPos([int]$cmd.sx, [int]$cmd.sy)
        Start-Sleep -Milliseconds 150
        $msg = "rimove $($cmd.sx),$($cmd.sy)"
      }
      "grab" {
        Add-Type -AssemblyName System.Drawing
        Add-Type -AssemblyName System.Windows.Forms
        $b = [System.Windows.Forms.SystemInformation]::VirtualScreen
        $bmp = New-Object System.Drawing.Bitmap($b.Width, $b.Height)
        $g = [System.Drawing.Graphics]::FromImage($bmp)
        $g.CopyFromScreen($b.Left, $b.Top, 0, 0, (New-Object System.Drawing.Size($b.Width, $b.Height)))
        $g.Dispose()
        $bmp.Save($cmd.path, [System.Drawing.Imaging.ImageFormat]::Png)
        $bmp.Dispose()
        $p = New-Object U2+POINT
        [void][U2]::GetCursorPos([ref]$p)
        $msg = "grab=$($b.Left),$($b.Top),$($b.Width),$($b.Height) cursor=$($p.X),$($p.Y)"
      }
      "cursor" {
        $p = New-Object U2+POINT
        [void][U2]::GetCursorPos([ref]$p)
        $msg = "cursor=$($p.X),$($p.Y)"
      }
      "allwins" {
        $sb = New-Object System.Text.StringBuilder
        $script:awsb = $sb
        $cb2 = [U3+EnumProc]{
          param($ch, $l)
          $cn = New-Object System.Text.StringBuilder 256
          [void][U3]::GetClassNameW($ch, $cn, 256)
          $tt = New-Object System.Text.StringBuilder 512
          [void][U3]::GetWindowTextW($ch, $tt, 512)
          $rr = New-Object U3+RECT
          [void][U3]::GetWindowRect($ch, [ref]$rr)
          $w = $rr.R - $rr.L
          if ($w -gt 40) {
            $pid2 = [uint32]0
            [void][U2]::GetWindowThreadProcessId($ch, [ref]$pid2)
            $script:awsb.AppendLine("hwnd=$($ch.ToInt64()) pid=$pid2 vis=$([U3]::IsWindowVisible($ch)) rect=$($rr.L),$($rr.T),$w,$($rr.B-$rr.T) class=$cn title=$tt") | Out-Null
          }
          return $true
        }
        [void][U3]::EnumWindows($cb2, [IntPtr]::Zero)
        $msg = $sb.ToString()
      }
      "cbtext" {
        $h = [IntPtr][int64]$cmd.hwnd
        $sb = New-Object System.Text.StringBuilder 512
        [void][U2]::SendMessage($h, 0x000D, [IntPtr]512, $sb)
        $n = [U2]::SendMessage($h, 0x0146, [IntPtr]::Zero, [IntPtr]::Zero)
        $cur = [U2]::SendMessage($h, 0x0147, [IntPtr]::Zero, [IntPtr]::Zero)
        $msg = "text=$sb count=$($n.ToInt64()) sel=$($cur.ToInt64())"
      }
      "cbset" {
        $h = [IntPtr][int64]$cmd.hwnd
        $r = [U2]::SendMessage($h, 0x014E, [IntPtr][int]$cmd.index, [IntPtr]::Zero)
        Start-Sleep -Milliseconds 150
        $sb = New-Object System.Text.StringBuilder 512
        [void][U2]::SendMessage($h, 0x000D, [IntPtr]512, $sb)
        if ($cmd.PSObject.Properties.Name -contains "notify" -and $cmd.notify) {
          $parent = [U3]::GetWindow($h, 4)
          $id = [U3]::GetDlgCtrlID($h)
          $wp = [IntPtr]((1 -shl 16) -bor ($id -band 0xFFFF))
          [void][U2]::SendMessage($parent, 0x0111, $wp, $h)
        }
        $msg = "cbset $($cmd.index) -> $sb"
      }      "wheel" {
        [void][U2]::SetCursorPos([int]$cmd.sx, [int]$cmd.sy)
        Start-Sleep -Milliseconds 200
        $d = [int64]4294967176
        if ($cmd.PSObject.Properties.Name -contains "dir" -and $cmd.dir -eq "up") { $d = 120 }
        $n = 1; if ($cmd.PSObject.Properties.Name -contains "n") { $n = [int]$cmd.n }
        for ($i=0; $i -lt $n; $i++) { [U2]::mouse_event(0x0800, 0, 0, [uint32]([int64]$d -band 0xFFFFFFFF), [UIntPtr]::Zero); Start-Sleep -Milliseconds 120 }
        $msg = "wheel $($cmd.sx),$($cmd.sy) d=$d n=$n"
      }      "sset" {
        $h = [IntPtr][int64]$cmd.hwnd
        $root = [System.Windows.Automation.AutomationElement]::FromHandle($h)
        $acond = New-Object System.Windows.Automation.PropertyCondition([System.Windows.Automation.AutomationElement]::AutomationIdProperty, [string]$cmd.aid)
        $el = $root.FindFirst([System.Windows.Automation.TreeScope]::Descendants, $acond)
        if ($null -eq $el) { $ok = $false; $msg = "sset: aid not found $($cmd.aid)" }
        else {
          $vp = $null
          if ($el.TryGetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern, [ref]$vp)) {
            $vp.SetValue([string]$cmd.text); Start-Sleep -Milliseconds 200
            $msg = "sset $($cmd.aid)=$($cmd.text) now=$($vp.Current.Value)"
          } else { $ok = $false; $msg = "sset: no ValuePattern on $($cmd.aid)" }
        }
      }      "sdump" {
        $h = [IntPtr][int64]$cmd.hwnd
        $root = [System.Windows.Automation.AutomationElement]::FromHandle($h)
        $sb = New-Object System.Text.StringBuilder
        $walker = [System.Windows.Automation.TreeWalker]::ControlViewWalker
        $script:sb = $sb
        Walk3 $root 0 $walker 6
        $msg = $sb.ToString()
      }      "quit" { $stop = $true; $msg = "bye" }
      "exit" { $stop = $true; $msg = "bye" }
      default { $ok = $false; $msg = "unknown op $($cmd.op)" }
    }
  } catch { $ok = $false; $msg = "ERROR: " + $_.Exception.Message }
  $res = @{ id = $cmd.id; ok = $ok; msg = $msg } | ConvertTo-Json -Compress
  $res | Out-File $resFile -Encoding utf8
  "done id=$($cmd.id) ok=$ok $(Get-Date -Format HH:mm:ss)" | Out-File $stateFile -Append -Encoding utf8
}
"stopped" | Out-File $stateFile -Append -Encoding utf8
