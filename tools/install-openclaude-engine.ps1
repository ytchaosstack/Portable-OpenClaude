param(
    [Parameter(Mandatory = $true)][string]$EngineDir,
    [Parameter(Mandatory = $true)][string]$NpmCmd,
    [Parameter(Mandatory = $true)][string]$CacheDir,
    [Parameter(Mandatory = $true)][string]$LogFile
)

$ErrorActionPreference = 'Stop'

New-Item -ItemType Directory -Force -Path $EngineDir | Out-Null
New-Item -ItemType Directory -Force -Path $CacheDir | Out-Null

# Make EngineDir a self-contained npm project root. Without a package.json here,
# npm walks UP the directory tree and may install into an ancestor project,
# leaving EngineDir\node_modules empty and the engine "incomplete".
$enginePkgJson = Join-Path $EngineDir 'package.json'
if (-not (Test-Path $enginePkgJson)) {
    '{ "name": "openclaude-engine", "version": "1.0.0", "private": true }' | Set-Content -Path $enginePkgJson -Encoding UTF8
}
$logParent = Split-Path -Parent $LogFile
if ($logParent) {
    New-Item -ItemType Directory -Force -Path $logParent | Out-Null
}

"[$(Get-Date -Format s)] Starting npm install @gitlawb/openclaude@latest" | Set-Content -Path $LogFile -Encoding UTF8
"EngineDir=$EngineDir" | Add-Content -Path $LogFile -Encoding UTF8
"CacheDir=$CacheDir" | Add-Content -Path $LogFile -Encoding UTF8
"NpmCmd=$NpmCmd" | Add-Content -Path $LogFile -Encoding UTF8

$psi = [System.Diagnostics.ProcessStartInfo]::new()
$psi.FileName = "$env:ComSpec"
$psi.WorkingDirectory = $EngineDir
$npmArgs = 'install @gitlawb/openclaude@latest --prefix "' + $EngineDir + '" --no-audit --no-fund --loglevel=warn --no-bin-links --cache "' + $CacheDir + '"'
$cmdLine = '""' + $NpmCmd + '" ' + $npmArgs + ' >> "' + $LogFile + '" 2>&1"'
$psi.Arguments = '/d /s /c ' + $cmdLine
$psi.UseShellExecute = $false
$psi.RedirectStandardOutput = $false
$psi.RedirectStandardError = $false
$psi.CreateNoWindow = $true
$process = [System.Diagnostics.Process]::new()
$process.StartInfo = $psi

[void]$process.Start()

$started = Get-Date
$lastSize = 0
while (-not $process.HasExited) {
    Start-Sleep -Seconds 10
    $elapsed = [int]((Get-Date) - $started).TotalSeconds
    $size = 0
    if (Test-Path $LogFile) {
        $size = (Get-Item $LogFile).Length
    }
    $activity = if ($size -gt $lastSize) { 'log updated' } else { 'waiting for npm output' }
    $lastSize = $size
    Write-Host ("    Still installing OpenClaude Engine... {0}s elapsed ({1}). Log: {2}" -f $elapsed, $activity, $LogFile)
}

$process.WaitForExit()
"[$(Get-Date -Format s)] npm exited with code $($process.ExitCode)" | Add-Content -Path $LogFile -Encoding UTF8
exit $process.ExitCode
