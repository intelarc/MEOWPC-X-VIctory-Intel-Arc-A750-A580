# Runs this tree's larp.exe (target\release) with the replacement shaders this tree's build made
# (target\shader-replace), and logs to <data>\logs\run-<time>.log (UTF-16: read it with iconv -f UTF-16).
#
#   tools\intel\run-larp.ps1 -Game C:\path\to\game -Data C:\path\to\larp-data -Set 'LARP_LOG_CREATING=1;LARP_PIPELINE_BLOBS=0'
#
# -Game and -Data default to LARP_GAME_DIR and LARP_DATA_DIR. The cache goes to <data>\cache unless
# LARP_CACHE_DIR is set. -Set adds environment switches for this run only ('K=V;K=V').
param(
    [string]$Game = $env:LARP_GAME_DIR,
    [string]$Data = $env:LARP_DATA_DIR,
    [string]$Set = '',
    [string]$Console = 'series-s'
)
$ErrorActionPreference = 'Stop'
$root = Resolve-Path "$PSScriptRoot\..\.."
if (-not $Game) { throw 'no game folder: pass -Game or set LARP_GAME_DIR' }
if (-not $Data) { throw 'no data folder: pass -Data or set LARP_DATA_DIR' }
$exe = Get-ChildItem $Game -Filter '*.exe' | Where-Object Name -like 'game_*' | Select-Object -First 1
if (-not $exe) { throw "no game_*.exe in $Game" }
$env:LARP_GAME_DIR = $Game
$env:LARP_DATA_DIR = $Data
if (-not $env:LARP_CACHE_DIR) { $env:LARP_CACHE_DIR = "$Data\cache" }
$env:LARP_SHADER_REPLACE = "$root\target\shader-replace"
foreach ($kv in ($Set -split ';')) {
    if ($kv -match '^\s*([^=]+)=(.*)$') { Set-Item -Path "env:$($Matches[1].Trim())" -Value $Matches[2] }
}
New-Item -ItemType Directory -Force "$Data\logs" | Out-Null
$log = "$Data\logs\run-$(Get-Date -Format yyyyMMdd-HHmmss).log"
"settings: $Set" | Tee-Object -FilePath $log
$ErrorActionPreference = 'Continue'
cmd /c "`"$root\target\release\larp.exe`" run `"$($exe.FullName)`" --execute --console $Console 2>&1" |
    Tee-Object -FilePath $log -Append
"exit: $LASTEXITCODE" | Tee-Object -FilePath $log -Append
