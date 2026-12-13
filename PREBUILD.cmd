@echo off
rem Run once before playing (about 25 minutes on a Ryzen 7 5700X): builds the shaders that otherwise leave
rem you on a black screen. It carries on where it stopped. Run it again after an update.
call "%~dp0find-game.cmd" %1 || exit /b 1
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0prebuild.ps1" -Game "%GAME%"
pause
