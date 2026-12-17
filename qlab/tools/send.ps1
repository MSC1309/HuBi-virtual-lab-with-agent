param([Parameter(Mandatory)][string]$Json)
$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$agent = Join-Path $repoRoot 'scripts\win32\Invoke-Agent.ps1'
& $agent -Json $Json
exit $LASTEXITCODE
