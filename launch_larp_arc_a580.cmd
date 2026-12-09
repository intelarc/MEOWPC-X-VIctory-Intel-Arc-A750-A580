@echo off
setlocal EnableExtensions DisableDelayedExpansion

:: ============================================================================
:: larp (Intel Arc A580 8 GB) - GTA VI Series S Launcher
:: ============================================================================
::   Usage:
::     launch_larp_arc_a580.cmd
::     launch_larp_arc_a580.cmd --prebuild-fast   (4 shards x 3 threads, ~1.9k early PSOs)
::     launch_larp_arc_a580.cmd --prebuild        (4 shards x 3 threads, all recorded PSOs)
::     launch_larp_arc_a580.cmd --prebuild-compute
::     launch_larp_arc_a580.cmd --hold            (wait on menu hold until preload finishes)
::     launch_larp_arc_a580.cmd --no-hold         (default: skip menu hold; compile on demand)
::     launch_larp_arc_a580.cmd --no-rt
::     launch_larp_arc_a580.cmd --lite-rt         (LARP_RT=gi: RT GI + local shadows, no 512 MB positions pool / RT reflections)
::     launch_larp_arc_a580.cmd --profile         (LARP_CARD_TIMES=1 GPU pass profiler)
::     launch_larp_arc_a580.cmd --dred
::     launch_larp_arc_a580.cmd "C:\Path\To\game_scarlett_master.exe"
::
::   Defaults:
::     LARP_GAME_DIR=C:\RDPUserFiles\MysteryGame
::     LARP_GAME_EXE=C:\RDPUserFiles\MysteryGame\game_scarlett_master.exe
::
::   In-game:
::     F10 = Settings, F9 = Overlay, F7 = 1st-Person, Alt+Enter = Fullscreen
:: ============================================================================

for %%I in ("%~dp0.") do set "ROOT=%%~fI"
cd /d "%ROOT%"

set "PREBUILD_MODE=0"
set "PREBUILD_EARLY_ONLY=0"
set "PREBUILD_COMPUTE_ONLY=0"
:parse_args
if /i "%~1"=="--prebuild" (
    set "PREBUILD_MODE=1"
    set "PREBUILD_EARLY_ONLY=0"
    set "PREBUILD_COMPUTE_ONLY=0"
    if not defined LARP_INTEL_BLOB_STAGE2 set "LARP_INTEL_BLOB_STAGE2=stage1"
    shift
    goto :parse_args
)
if /i "%~1"=="--prebuild-fast" (
    set "PREBUILD_MODE=1"
    set "PREBUILD_EARLY_ONLY=1"
    set "PREBUILD_COMPUTE_ONLY=0"
    if not defined LARP_INTEL_BLOB_STAGE2 set "LARP_INTEL_BLOB_STAGE2=stage1"
    shift
    goto :parse_args
)
if /i "%~1"=="--prebuild-compute" (
    set "PREBUILD_MODE=1"
    set "PREBUILD_EARLY_ONLY=0"
    set "PREBUILD_COMPUTE_ONLY=1"
    if not defined LARP_INTEL_BLOB_STAGE2 set "LARP_INTEL_BLOB_STAGE2=stage1"
    shift
    goto :parse_args
)
if /i "%~1"=="--hold" (
    set "LARP_SKIP_MENU_HOLD=0"
    shift
    goto :parse_args
)
if /i "%~1"=="--no-hold" (
    set "LARP_SKIP_MENU_HOLD=1"
    if not defined LARP_PRELOAD_THREADS set "LARP_PRELOAD_THREADS=2"
    shift
    goto :parse_args
)
if /i "%~1"=="--no-rt" (
    set "LARP_RT=0"
    if not defined LARP_AMBIENT set "LARP_AMBIENT=0.8"
    if not defined LARP_AMBIENT_FLOOR set "LARP_AMBIENT_FLOOR=0.016"
    if not defined LARP_AMBIENT_AIR set "LARP_AMBIENT_AIR=1.5"
    if not defined LARP_AMBIENT_AIR_ROOM set "LARP_AMBIENT_AIR_ROOM=1"
    if not defined LARP_AMBIENT_HOLD set "LARP_AMBIENT_HOLD=0.25"
    if not defined LARP_AMBIENT_CHROMA_SCRUB set "LARP_AMBIENT_CHROMA_SCRUB=1"
    if not defined LARP_AMBIENT_SPECULAR set "LARP_AMBIENT_SPECULAR=0.8,0.15"
    if not defined LARP_AMBIENT_SPECULAR_BOUND set "LARP_AMBIENT_SPECULAR_BOUND=1"
    if not defined LARP_RAYMISS_ESTIMATED set "LARP_RAYMISS_ESTIMATED=1"
    shift
    goto :parse_args
)
if /i "%~1"=="--lite-rt" (
    set "LARP_RT=gi"
    if not defined LARP_RT_FAST_TRACE set "LARP_RT_FAST_TRACE=1"
    if not defined LARP_AMBIENT_SPECULAR set "LARP_AMBIENT_SPECULAR=0.8,0.15"
    if not defined LARP_AMBIENT_SPECULAR_BOUND set "LARP_AMBIENT_SPECULAR_BOUND=1"
    if not defined LARP_RAYMISS_ESTIMATED set "LARP_RAYMISS_ESTIMATED=1"
    shift
    goto :parse_args
)
if /i "%~1"=="--preload" (
    set "LARP_PRELOAD=1"
    shift
    goto :parse_args
)
if /i "%~1"=="--dred" (
    set "LARP_D3D12_DRED=1"
    shift
    goto :parse_args
)
if /i "%~1"=="--profile" (
    set "LARP_FRAME_PROF=1"
    set "LARP_CARD_TIMES=1"
    set "LARP_GPU_PROF=auto"
    shift
    goto :parse_args
)
if /i "%~1"=="--series-x" (
    set "LARP_CONSOLE=series-x"
    shift
    goto :parse_args
)

if not defined LARP_GAME_DIR set "LARP_GAME_DIR=C:\RDPUserFiles\MysteryGame"
if not defined LARP_GAME_EXE set "LARP_GAME_EXE=%LARP_GAME_DIR%\game_scarlett_master.exe"
if not "%~1"=="" set "GAME_EXE=%~1"
if not defined GAME_EXE set "GAME_EXE=%LARP_GAME_EXE%"
if not exist "%GAME_EXE%" if exist "%LARP_GAME_DIR%\game_scarlett_master.exe" set "GAME_EXE=%LARP_GAME_DIR%\game_scarlett_master.exe"
if not exist "%GAME_EXE%" if defined LARP_GAME_DIR (
    for %%E in ("%LARP_GAME_DIR%\*.exe") do if not exist "%GAME_EXE%" set "GAME_EXE=%%~fE"
)

if not exist "%GAME_EXE%" (
    echo ERROR: Title executable not found: "%GAME_EXE%"
    echo Pass the path as argument 1 or set LARP_GAME_EXE / LARP_GAME_DIR.
    pause
    exit /b 1
)

if not defined LARP_CONSOLE set "LARP_CONSOLE=series-s"

if not defined LARP_EXE (
    if exist "%ROOT%\target\release\larp.exe" (
        set "LARP_EXE=%ROOT%\target\release\larp.exe"
    ) else if exist "%ROOT%\larp.exe" (
        set "LARP_EXE=%ROOT%\larp.exe"
    )
)

if not defined LARP_EXE (
    echo ERROR: larp.exe not found. Build first with: cargo build --release --locked -p larp
    pause
    exit /b 1
)

:: --- Paths (cache/data MUST live outside the git repo per larp-core policy) ---
if not defined LARP_CACHE_DIR      set "LARP_CACHE_DIR=%LOCALAPPDATA%\larp\cache"
if not defined LARP_DATA_DIR       set "LARP_DATA_DIR=%LOCALAPPDATA%\larp\data"
if not defined LARP_SHADER_REPLACE set "LARP_SHADER_REPLACE=%ROOT%\target\shader-replace"
if not defined LARP_DXIL if exist "%ROOT%\dxil.dll" set "LARP_DXIL=%ROOT%\dxil.dll"

if not exist "%LARP_CACHE_DIR%" mkdir "%LARP_CACHE_DIR%"
if not exist "%LARP_DATA_DIR%"  mkdir "%LARP_DATA_DIR%"
if not exist "%ROOT%\logs"      mkdir "%ROOT%\logs"
if not exist "%ROOT%\mods"      mkdir "%ROOT%\mods"

:: --- Intel Arc A580 8 GB (Win10 + Agility SDK 1.620 + DXC 1.9) ---
:: Keep mip cache bounded on 8 GB cards; disable D3D12 background shader work (prevents IGC stalls/TDR).
if not defined LARP_KEPT_MIPS_MB         set "LARP_KEPT_MIPS_MB=64"
if not defined LARP_KEPT_SWEEP           set "LARP_KEPT_SWEEP=1"
if not defined LARP_CARD_COPIES_MB       set "LARP_CARD_COPIES_MB=0"
if not defined LARP_D3D12_BACKGROUND     set "LARP_D3D12_BACKGROUND=0"
if not defined LARP_KEEP_DRAWN_PIPELINES set "LARP_KEEP_DRAWN_PIPELINES=0"
if not defined LARP_NO_ADVISOR           set "LARP_NO_ADVISOR=1"
if not defined LARP_SKIP_INTRO           set "LARP_SKIP_INTRO=1"
if not defined LARP_CONTROLS             set "LARP_CONTROLS=auto"
if not defined LARP_DISPLAY_MODE         set "LARP_DISPLAY_MODE=windowed"
if not defined LARP_SKIP_MENU_HOLD       set "LARP_SKIP_MENU_HOLD=1"
if "%LARP_SKIP_MENU_HOLD%"=="1" if not defined LARP_PRELOAD_THREADS set "LARP_PRELOAD_THREADS=2"
if not defined LARP_PATCH_CLZERO         set "LARP_PATCH_CLZERO=1"
if not defined LARP_PATCH_WAITS          set "LARP_PATCH_WAITS=1"
if not defined LARP_PIPELINE_WAIT_MS     set "LARP_PIPELINE_WAIT_MS=16"
if not defined LARP_MIP_BIAS             set "LARP_MIP_BIAS=auto-soft"
if not defined LARP_FRAME_PROF           set "LARP_FRAME_PROF=0"
if not defined LARP_GPU_PROF             set "LARP_GPU_PROF=0"
:: Optional overrides:
::   set LARP_RT=0                  (disable DXR 1.1 RT for A/B)
::   set LARP_LANE_PAIRS=1          (re-enable LanePairs rule on Intel; off by default to avoid IGC hang)
::   set LARP_PRELOAD_THREADS=6     (override background compiler thread count)
::   set LARP_BYTE_VIEWS=0          (fallback if ID3D12Device15 byte views misbehave)

:: Verify bundled Agility SDK 1.620 sits next to larp.exe
for %%P in ("%LARP_EXE%") do set "LARP_BIN_DIR=%%~dpP"
if not exist "%LARP_BIN_DIR%D3D12\D3D12Core.dll" (
    if exist "%ROOT%\D3D12\D3D12Core.dll" (
        if not exist "%LARP_BIN_DIR%D3D12" mkdir "%LARP_BIN_DIR%D3D12"
        copy /y "%ROOT%\D3D12\*.dll" "%LARP_BIN_DIR%D3D12\" >nul
    ) else (
        echo WARNING: D3D12\D3D12Core.dll not found next to larp.exe! Windows 10 inbox D3D12 lacks SM 6.6.
    )
)
if not exist "%LARP_BIN_DIR%xess\libxess.dll" (
    if exist "%ROOT%\xess\libxess.dll" (
        if not exist "%LARP_BIN_DIR%xess" mkdir "%LARP_BIN_DIR%xess"
        copy /y "%ROOT%\xess\*.dll" "%LARP_BIN_DIR%xess\" >nul
    )
)

if "%PREBUILD_MODE%"=="1" goto :do_prebuild

echo ============================================================================
echo Starting GTA VI via larp (Intel Arc A580 8 GB / %LARP_CONSOLE%)
echo   Exe:     %LARP_EXE%
echo   Game:    %GAME_EXE%
echo   Replace: %LARP_SHADER_REPLACE%
echo   Cache:   %LARP_CACHE_DIR%
echo   MipsCap: %LARP_KEPT_MIPS_MB% MiB ^| RT=%LARP_RT% (unset=ON) ^| Ambient=%LARP_AMBIENT% ^| SkipHold=%LARP_SKIP_MENU_HOLD%
echo   Keys:    F10=Settings  F9=Overlay  F7=1st-Person  Alt+Enter=Fullscreen
echo ============================================================================
echo.

powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference = 'Continue'; $log = Join-Path (Join-Path $env:ROOT 'logs') ('larp_arc_a580_{0:yyyyMMdd_HHmmss}.log' -f (Get-Date)); Write-Host ('Log: ' + $log); & $env:LARP_EXE run $env:GAME_EXE --console $env:LARP_CONSOLE --execute 2>&1 | ForEach-Object { $_.ToString() } | Tee-Object -FilePath $log; exit $LASTEXITCODE"
set "RC=%ERRORLEVEL%"
if not "%RC%"=="0" pause
exit /b %RC%

:do_prebuild
if not defined LARP_PREBUILD_SHARDS set "LARP_PREBUILD_SHARDS=4"
if not defined LARP_PREBUILD_JOBS   set "LARP_PREBUILD_JOBS=3"
if not defined LARP_PREBUILD_TIMEOUT_S set "LARP_PREBUILD_TIMEOUT_S=90"
for /f "usebackq delims=" %%T in (`powershell -NoProfile -Command "Get-Date -Format 'yyyyMMdd_HHmmss'"`) do set "RUN_STAMP=%%T"
if not defined RUN_STAMP set "RUN_STAMP=latest"
set "LOG_BASE=%ROOT%\logs\larp_arc_a580_prebuild_%RUN_STAMP%"

echo ============================================================================
echo [Arc A580 PREBUILD] Exe:     %LARP_EXE%
echo [Arc A580 PREBUILD] Cache:   %LARP_CACHE_DIR%
echo [Arc A580 PREBUILD] Shards:  %LARP_PREBUILD_SHARDS% x %LARP_PREBUILD_JOBS% threads ^| early_only=%PREBUILD_EARLY_ONLY% ^| compute_only=%PREBUILD_COMPUTE_ONLY% ^| timeout=%LARP_PREBUILD_TIMEOUT_S%s
echo [Arc A580 PREBUILD] Logs:    %LOG_BASE%_s*.log
echo ============================================================================
echo.

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%ROOT%\scripts\prebuild_shards.ps1" ^
    -LarpExe "%LARP_EXE%" ^
    -LogBase "%LOG_BASE%" ^
    -Shards %LARP_PREBUILD_SHARDS% ^
    -JobsPerShard %LARP_PREBUILD_JOBS% ^
    -EarlyOnly %PREBUILD_EARLY_ONLY% ^
    -ComputeOnly %PREBUILD_COMPUTE_ONLY% ^
    -TimeoutSec %LARP_PREBUILD_TIMEOUT_S%
set "RC=%ERRORLEVEL%"
if not "%RC%"=="0" pause
exit /b %RC%
