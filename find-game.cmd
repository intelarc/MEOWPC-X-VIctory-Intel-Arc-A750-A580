@echo off
rem Sets GAME to the game's exe: the argument, else game-path.txt, else asks.
set "GAME=%~1"
if not defined GAME if exist "%~dp0game-path.txt" set /p GAME=<"%~dp0game-path.txt"
if not defined GAME set /p "GAME=Full path to game_scarlett_master.exe: "
set "GAME=%GAME:"=%"
if not exist "%GAME%" (
    echo Not found: %GAME%
    del "%~dp0game-path.txt" 2>nul
    pause
    exit /b 1
)
>"%~dp0game-path.txt" echo %GAME%
exit /b 0
