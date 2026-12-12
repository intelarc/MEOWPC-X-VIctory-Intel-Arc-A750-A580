# Starts larp, waits for the world, checks that the window is not white, samples the Intel card's
# hardware counters and closes larp. Build oaprobe.exe first (build.ps1).
#
#   tools\intel\counters\larp-counters.ps1 -Game C:\path\to\game -Data C:\path\to\test-data -Name rt
#   ... -NoRt                                  the no-RT preset
#   ... -Set 'LARP_SKIP_PIPELINES=<hash>,<hash>'
#
# Give -Data a copy of your data folder, not the one you play with: the run may save.
# Output in -Out: <name>-<time>.txt (counters), .csv (fine sample for idle.py and gaps.py),
# .png (the window) and .log / .err.log (larp's own).
param(
    [string]$Game = $env:LARP_GAME_DIR,
    [string]$Data = $env:LARP_DATA_DIR,
    [string]$Exe = '',
    [string]$Name = 'run',
    [string]$Set = '',
    [string]$Out = "$env:TEMP\larp-counters",
    [string]$Console = 'series-s',
    [switch]$NoRt,
    [string]$Sets = 'RenderBasic,GpuBusyness,ComputeOverview,RenderPipeProfile_Slice0,AsyncCompute,RenderBasic',
    [int]$Settle = 20,          # seconds in the world before sampling (the intro pan)
    [int]$LoadLimit = 300,
    [double]$WhiteAt = 0.85     # give up when the window is brighter than this (2 = never)
)
$ErrorActionPreference = 'Stop'
if (Get-Process larp -ErrorAction SilentlyContinue) { throw 'larp is already running' }
if (-not $Game) { throw 'no game folder: pass -Game or set LARP_GAME_DIR' }
if (-not $Data) { throw 'no data folder: pass -Data or set LARP_DATA_DIR' }
$probe = "$PSScriptRoot\oaprobe.exe"
if (-not (Test-Path $probe)) { throw 'no oaprobe.exe: run build.ps1 first' }
if (-not $Exe) { $Exe = [IO.Path]::GetFullPath("$PSScriptRoot\..\..\..\target\release\larp.exe") }
$title = Get-ChildItem $Game -Filter 'game_*.exe' | Select-Object -First 1
if (-not $title) { throw "no game_*.exe in $Game" }
New-Item -ItemType Directory -Force $Out | Out-Null
$base = Join-Path $Out "$Name-$(Get-Date -Format yyyyMMdd-HHmmss)"

$vars = [ordered]@{ LARP_GAME_DIR = $Game; LARP_DATA_DIR = $Data; LARP_DISPLAY_MODE = 'windowed'
    LARP_LOG = 'info,larp_gpu::host=info'; LARP_FRAME_GENERATION = 'off'; LARP_SKIP_INTRO = '1' }
foreach ($dir in "$(Split-Path $Exe)\shader-replace", "$(Split-Path $Exe)\..\shader-replace") {
    if ((Test-Path $dir) -and -not $env:LARP_SHADER_REPLACE) { $vars.LARP_SHADER_REPLACE = (Resolve-Path $dir).Path; break }
}
if ($NoRt) {
    $vars += [ordered]@{ LARP_RT = '0'; LARP_AMBIENT = '0.8'; LARP_AMBIENT_FLOOR = '0.016'; LARP_AMBIENT_AIR = '1.5'
        LARP_AMBIENT_AIR_ROOM = '1'; LARP_AMBIENT_HOLD = '0.25'; LARP_AMBIENT_CHROMA_SCRUB = '1'
        LARP_AMBIENT_SPECULAR = '0.8,0.15'; LARP_AMBIENT_SPECULAR_BOUND = '1' }
}
foreach ($kv in $Set -split ';') { if ($kv -match '^\s*([^=]+)=(.*)$') { $vars[$Matches[1].Trim()] = $Matches[2] } }
# A every 4 s gets through the title and the profile prompts.
$pad = "$base.pad.txt"
(6..90 | Where-Object { ($_ - 6) % 4 -eq 0 } | ForEach-Object { "${_}s press A" }) | Set-Content -Encoding ascii $pad
$vars.LARP_INPUT_SCRIPT = $pad

$before = @{}
foreach ($k in $vars.Keys) { $before[$k] = [Environment]::GetEnvironmentVariable($k); Set-Item "Env:$k" $vars[$k] }
try {
    $p = Start-Process $Exe -PassThru -WorkingDirectory (Split-Path $Exe) -RedirectStandardOutput "$base.log" -RedirectStandardError "$base.err.log" `
        -ArgumentList 'run', "`"$($title.FullName)`"", '--console', $Console, '--execute'
} finally { foreach ($k in $vars.Keys) { [Environment]::SetEnvironmentVariable($k, $before[$k]) } }

function Draws { $m = Select-String -Path "$base.err.log", "$base.log" -Pattern '([\d.]+) fps,.*?(\d+) draws/frame' -ErrorAction SilentlyContinue | Select-Object -Last 1
    if ($m) { [int]$m.Matches[0].Groups[2].Value } else { 0 } }
$bad = 0
try {
    $start = Get-Date
    while (-not $p.HasExited -and (Draws) -lt 1000 -and ((Get-Date) - $start).TotalSeconds -lt $LoadLimit) { Start-Sleep 3 }
    if ($p.HasExited -or (Draws) -lt 1000) { Write-Host 'the world did not load: not sampled'; $bad = 1; return }
    Write-Host "world after $([int]((Get-Date) - $start).TotalSeconds) s"
    Start-Sleep $Settle
    $bright = [double](& "$PSScriptRoot\window-shot.ps1" -Out "$base.png" -Id $p.Id)
    if ($bright -gt $WhiteAt) { Write-Host "white window ($bright): not sampled"; $bad = 1; return }
    & $probe run $Sets 8 1000 | Set-Content -Encoding utf8 "$base.txt"
    & $probe run RenderBasic 5 100 "$base.csv" | Add-Content -Encoding utf8 "$base.txt"
    $fps = @(Select-String -Path "$base.err.log", "$base.log" -Pattern '([\d.]+) fps,.*?(\d+) draws/frame' |
        Where-Object { [int]$_.Matches[0].Groups[2].Value -ge 1000 } | Select-Object -Last 8 |
        ForEach-Object { "$($_.Matches[0].Groups[1].Value)/$($_.Matches[0].Groups[2].Value)" })
    Write-Host "fps/draws: $($fps -join ' ')"
    Select-String "$base.txt" -Pattern '^(GpuBusy|XveActive|XveStall|XveThreadOccupancy) ' | Select-Object -First 4 | ForEach-Object { Write-Host $_.Line }
    Write-Host "-> $base.txt"
} finally {
    if (-not $p.HasExited) { $null = $p.CloseMainWindow(); if (-not $p.WaitForExit(60000)) { Stop-Process -Id $p.Id -Force } }
}
exit $bad