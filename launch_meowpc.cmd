@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem MEOWPC X VIctory settings on top of the Larp On Arc launcher. Takes the same arguments.
rem Saves, settings and shaders are kept in %LOCALAPPDATA%\MEOWPC, so updating never touches them.
if not defined MEOWPC_HOME set "MEOWPC_HOME=%LOCALAPPDATA%\MEOWPC"
if not defined LARP_CACHE_DIR set "LARP_CACHE_DIR=%MEOWPC_HOME%\cache"
if not defined LARP_DATA_DIR  set "LARP_DATA_DIR=%MEOWPC_HOME%\data"
if not defined LARP_EXE if exist "%~dp0larp.exe" set "LARP_EXE=%~dp0larp.exe"
if not defined LARP_SHADER_REPLACE if exist "%~dp0shader-replace" set "LARP_SHADER_REPLACE=%~dp0shader-replace"
if not exist "%~dp0dxil.dll" (
    echo The Microsoft and Intel files are missing. Run SETUP.cmd first.
    pause
    exit /b 1
)
if not exist "%LARP_DATA_DIR%\7952987A\settings.ini" (
    if not exist "%LARP_DATA_DIR%\7952987A" mkdir "%LARP_DATA_DIR%\7952987A"
    copy /y "%~dp0settings-arc-8gb.ini" "%LARP_DATA_DIR%\7952987A\settings.ini" >nul
)
rem Ray tracing is off: an 8 GB card has no room for it. Set MEOWPC_RT=1 to turn it on.
set "MEOWPC_RT_ARG=--no-rt"
if "%MEOWPC_RT%"=="1" set "MEOWPC_RT_ARG="
call "%~dp0launch_larp_arc_a580.cmd" %MEOWPC_RT_ARG% %*
exit /b %ERRORLEVEL%
