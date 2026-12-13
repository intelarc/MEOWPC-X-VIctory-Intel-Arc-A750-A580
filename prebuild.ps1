# Builds the game's shaders ahead of play. The list of shaders comes from the game itself, so the first time
# this starts the game, waits until the list is written, closes the game, and then builds.
param(
    [Parameter(Mandatory = $true)][string]$Game,
    [switch]$All
)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$homeDir = if ($env:MEOWPC_HOME) { $env:MEOWPC_HOME } else { Join-Path $env:LOCALAPPDATA 'MEOWPC' }
$cache = if ($env:LARP_CACHE_DIR) { $env:LARP_CACHE_DIR } else { Join-Path $homeDir 'cache' }
$lists = @('created-pipelines.bin', 'created-shaders.bin') | ForEach-Object { Join-Path $cache "pipelines\$_" }

function Get-ListSize {
    $size = 0
    foreach ($l in $lists) {
        if (-not (Test-Path $l)) { return 0 }
        $size += (Get-Item $l).Length
    }
    return $size
}

if (Get-Process larp -ErrorAction SilentlyContinue) {
    Write-Host 'The game is running. Close it first, then run this again.'
    exit 1
}
if (-not (Test-Path (Join-Path $root 'dxil.dll'))) {
    Write-Host 'The Microsoft and Intel files are missing. Run SETUP.cmd first.'
    exit 1
}

if ((Get-ListSize) -lt 1MB) {
    Write-Host 'Step 1: the game starts once to list its shaders. The screen goes black: that is normal.'
    Write-Host 'Click the game window if it waits at its start screen. It closes by itself.'
    $launcher = Join-Path $root 'launch_meowpc.cmd'
    Start-Process cmd.exe -ArgumentList '/c', "`"`"$launcher`" `"$Game`"`"" -WindowStyle Minimized
    $deadline = (Get-Date).AddMinutes(15)
    $last = 0; $same = 0; $seen = $false
    while ($true) {
        Start-Sleep -Seconds 5
        $running = [bool](Get-Process larp -ErrorAction SilentlyContinue)
        if ($running) { $seen = $true }
        $size = Get-ListSize
        if ($size -gt 1MB -and $size -eq $last) { $same++ } else { $same = 0 }
        $last = $size
        # Unchanged for 30 s: the list is complete.
        if ($same -ge 6) { break }
        if ($seen -and -not $running) {
            if ($size -gt 1MB) { break }
            Write-Host "The game closed before it listed its shaders. See the newest file in $root\logs."
            exit 1
        }
        if ((Get-Date) -gt $deadline) {
            Get-Process larp -ErrorAction SilentlyContinue | Stop-Process -Force
            Write-Host 'The game did not list its shaders within 15 minutes. Run PLAY.cmd, reach the title screen, then run this again.'
            exit 1
        }
    }
    Get-Process larp -ErrorAction SilentlyContinue | Stop-Process -Force
    Start-Sleep -Seconds 3
}

# As many workers as memory allows (about 2.5 GB each, 4 GB left for Windows), and three quarters of the
# processor's threads between them, so the PC stays usable.
$free = (Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory / 1MB
$shards = [int][math]::Max(1, [math]::Min(4, [math]::Floor(($free - 4) / 2.5)))
$jobs = [int][math]::Max(1, [math]::Floor([Environment]::ProcessorCount * 0.75 / $shards))
if (-not $env:LARP_PREBUILD_SHARDS) { $env:LARP_PREBUILD_SHARDS = "$shards" }
if (-not $env:LARP_PREBUILD_JOBS) { $env:LARP_PREBUILD_JOBS = "$jobs" }

$stages = @('--prebuild-compute', '--prebuild-fast')
if ($All) { $stages += '--prebuild' }
$failed = $false
foreach ($stage in $stages) {
    Write-Host ''
    Write-Host "Building shaders: $stage ($env:LARP_PREBUILD_SHARDS workers, $env:LARP_PREBUILD_JOBS threads each)"
    # Empty input answers the launcher's "Press any key" after an error.
    '' | & cmd.exe /c (Join-Path $root 'launch_meowpc.cmd') $stage $Game
    if ($LASTEXITCODE -ne 0) { $failed = $true; Write-Host "$stage ended with code $LASTEXITCODE" }
}
Write-Host ''
if ($failed) {
    Write-Host 'Some shaders could not be built. You can play; those are tried again in the game.'
} else {
    Write-Host 'Done. Run PLAY.cmd.'
}
