[CmdletBinding()]
param(
  [string]$ProcessName = 'Main',
  [string]$StateDir = ''
)

# Start the elevated Win32/UIA input executor for an already running simulation window.
# The UAC prompt, if shown, must be approved by the user. Nothing here bypasses Windows security.
$ErrorActionPreference = 'Stop'
if (-not $StateDir) { $StateDir = Join-Path $env:LOCALAPPDATA 'USTCORILabAgent' }
$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identity)
$isAdmin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
  $stateFile = Join-Path $StateDir 'agent.state'
  $requestedAt = Get-Date
  $arguments = @('-NoProfile','-ExecutionPolicy','Bypass','-File',('"' + $PSCommandPath + '"'),'-ProcessName',('"' + $ProcessName + '"'),'-StateDir',('"' + $StateDir + '"'))
  # Do NOT use -Wait here: the elevated process starts the long-lived InputAgent, and
  # Start-Process -Wait also waits for that child tree. Poll the state handshake instead.
  $launcher = Start-Process powershell -Verb RunAs -ArgumentList $arguments -PassThru -WindowStyle Hidden
  $deadline = (Get-Date).AddSeconds(20)
  while ((Get-Date) -lt $deadline) {
    Start-Sleep -Milliseconds 250
    if (Test-Path $stateFile) {
      $line = Get-Content $stateFile -Head 1 -ErrorAction SilentlyContinue
      $mtime = (Get-Item $stateFile).LastWriteTime
      if ($mtime -ge $requestedAt.AddSeconds(-1) -and $line -match '^agent started') { Write-Output $line; exit 0 }
    }
    if ($launcher.HasExited -and $launcher.ExitCode -ne 0) { break }
  }
  $stateFileForMessage = $stateFile
  Write-Error "Elevated helper did not confirm startup. Check UAC cancellation or $stateFileForMessage"
  exit 1
}

New-Item -ItemType Directory -Force -Path $StateDir | Out-Null

# Stop previous copies of this executor (only scripts named InputAgent.ps1).
Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" -ErrorAction SilentlyContinue |
  Where-Object { $_.CommandLine -and $_.CommandLine -match 'InputAgent\.ps1' } |
  ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
Start-Sleep -Milliseconds 350

$target = Get-Process -Name $ProcessName -ErrorAction SilentlyContinue |
  Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1
if (-not $target) { throw "No visible window found for process '$ProcessName'. Start the experiment first." }
$hwnd = [int64]$target.MainWindowHandle

# Reset the command mailbox for the new session; the counter is monotonic and kept on disk.
foreach ($f in 'cmd.json','res.json') { Remove-Item (Join-Path $StateDir $f) -ErrorAction SilentlyContinue }
$targetInfo = [ordered]@{ process = $ProcessName; pid = $target.Id; hwnd = $hwnd; startedAt = (Get-Date).ToString('s') } | ConvertTo-Json
[IO.File]::WriteAllText((Join-Path $StateDir 'target.json'), $targetInfo, (New-Object Text.UTF8Encoding($false)))
"target process=$($target.ProcessName) pid=$($target.Id) hwnd=$hwnd"

$agent = Join-Path $PSScriptRoot 'InputAgent.ps1'
$psArgs = @('-NoProfile','-ExecutionPolicy','Bypass','-File',('"' + $agent + '"'),'-Hwnd',[string]$hwnd,'-Dir',('"' + $StateDir + '"'))
Start-Process powershell -ArgumentList $psArgs -WindowStyle Minimized
Start-Sleep -Seconds 2
$stateFile = Join-Path $StateDir 'agent.state'
if (Test-Path $stateFile) { Get-Content $stateFile -Head 1 } else { 'Agent state not written yet.' }
