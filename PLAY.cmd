@echo off
rem Starts the game. Drag game_scarlett_master.exe onto this file the first time, or paste the path when
rem asked. The path is remembered in game-path.txt.
call "%~dp0find-game.cmd" %1 || exit /b 1
call "%~dp0launch_meowpc.cmd" "%GAME%"
