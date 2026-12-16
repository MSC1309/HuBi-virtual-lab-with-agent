# Stop any running InputAgent.ps1 instances. Requires elevation (auto UAC if run normally).
$ErrorActionPreference = 'SilentlyContinue'
$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identity)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
  $child = Start-Process powershell -Verb RunAs -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-File',('"' + $PSCommandPath + '"')) -PassThru -Wait -WindowStyle Hidden
  exit $child.ExitCode
}
$procs = Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" | Where-Object { $_.CommandLine -and $_.CommandLine -match 'InputAgent\.ps1' }
foreach ($p in $procs) { Stop-Process -Id $p.ProcessId -Force }
if ($procs) { "Stopped $($procs.Count) InputAgent instance(s)." } else { 'No InputAgent instance is running.' }
