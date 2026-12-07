@echo off
rem Starts the game on an Intel Arc card. Drag game_scarlett_master.exe onto this file the first time,
rem or run it and paste the path when asked. The path is remembered in game-path.txt.
call "%~dp0find-game.cmd" %1 || exit /b 1
call "%~dp0launch_arc_a750.cmd" "%GAME%"
