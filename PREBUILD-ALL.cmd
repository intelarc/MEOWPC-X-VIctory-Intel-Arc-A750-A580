@echo off
rem Optional, for when you are away from the PC (2 hours or more): builds every shader the game lists, for
rem fewer freezes in new places. It carries on where it stopped, so you can close it at any time.
call "%~dp0find-game.cmd" %1 || exit /b 1
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0prebuild.ps1" -Game "%GAME%" -All
pause
