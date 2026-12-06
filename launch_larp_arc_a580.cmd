@echo off
setlocal EnableExtensions DisableDelayedExpansion

:: ============================================================================
:: larp (Intel Arc A580 8 GB) - GTA VI Series S Launcher
:: ============================================================================
::   Usage:
::     launch_larp_arc_a580.cmd
::     launch_larp_arc_a580.cmd --no-rt
::     launch_larp_arc_a580.cmd --preload
::     launch_larp_arc_a580.cmd --dred
::     launch_larp_arc_a580.cmd "C:\Path\To\game_scarlett_master.exe"
::
::   In-game:
::     F10 = Settings, F9 = Overlay, F7 = 1st-Person, Alt+Enter = Fullscreen
:: ============================================================================

for %%I in ("%~dp0.") do set "ROOT=%%~fI"
cd /d "%ROOT%"

:parse_args
if /i "%~1"=="--no-rt" (
    set "LARP_RT=0"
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
if /i "%~1"=="--series-x" (
    set "LARP_CONSOLE=series-x"
    shift
    goto :parse_args
)

if not defined LARP_GAME_DIR set "LARP_GAME_DIR=C:\RDPUserFiles\MysteryGame"
if not "%~1"=="" set "GAME_EXE=%~1"
if not defined GAME_EXE if exist "%LARP_GAME_DIR%\game_scarlett_master.exe" set "GAME_EXE=%LARP_GAME_DIR%\game_scarlett_master.exe"

if not defined GAME_EXE (
    echo ERROR: game_scarlett_master.exe not found in "%LARP_GAME_DIR%"!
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

if not exist "%ROOT%\cache" mkdir "%ROOT%\cache"
if not exist "%ROOT%\data"  mkdir "%ROOT%\data"
if not exist "%ROOT%\logs"  mkdir "%ROOT%\logs"
if not exist "%ROOT%\mods"  mkdir "%ROOT%\mods"

:: --- Paths (self-contained inside larp-intel-arc) ---
if not defined LARP_CACHE_DIR      set "LARP_CACHE_DIR=%ROOT%\cache"
if not defined LARP_DATA_DIR       set "LARP_DATA_DIR=%ROOT%\data"
if not defined LARP_SHADER_REPLACE set "LARP_SHADER_REPLACE=%ROOT%\target\shader-replace"
if not defined LARP_DXIL if exist "%ROOT%\dxil.dll" set "LARP_DXIL=%ROOT%\dxil.dll"

:: --- Intel Arc A580 8 GB (Win10 + Agility SDK 1.620 + DXC 1.9) ---
:: Keep mip cache bounded on 8 GB cards; disable D3D12 background shader work (prevents IGC stalls/TDR).
if not defined LARP_KEPT_MIPS_MB         set "LARP_KEPT_MIPS_MB=512"
if not defined LARP_D3D12_BACKGROUND     set "LARP_D3D12_BACKGROUND=0"
if not defined LARP_KEEP_DRAWN_PIPELINES set "LARP_KEEP_DRAWN_PIPELINES=1"
if not defined LARP_NO_ADVISOR           set "LARP_NO_ADVISOR=1"
if not defined LARP_SKIP_INTRO           set "LARP_SKIP_INTRO=1"
if not defined LARP_CONTROLS             set "LARP_CONTROLS=auto"
if not defined LARP_DISPLAY_MODE         set "LARP_DISPLAY_MODE=borderless"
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

echo ============================================================================
echo Starting GTA VI via larp (Intel Arc A580 8 GB / %LARP_CONSOLE%)
echo   Exe:     %LARP_EXE%
echo   Game:    %GAME_EXE%
echo   Replace: %LARP_SHADER_REPLACE%
echo   Cache:   %LARP_CACHE_DIR%
echo   MipsCap: %LARP_KEPT_MIPS_MB% MiB ^| RT=%LARP_RT% (unset=ON)
echo   Keys:    F10=Settings  F9=Overlay  F7=1st-Person  Alt+Enter=Fullscreen
echo ============================================================================
echo.

powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$log = Join-Path (Join-Path $env:ROOT 'logs') ('larp_arc_a580_{0:yyyyMMdd_HHmmss}.log' -f (Get-Date)); Write-Host ('Log: ' + $log); & $env:LARP_EXE run $env:GAME_EXE --console $env:LARP_CONSOLE --execute 2>&1 | Tee-Object -FilePath $log; exit $LASTEXITCODE"
set "RC=%ERRORLEVEL%"
if not "%RC%"=="0" pause
exit /b %RC%
