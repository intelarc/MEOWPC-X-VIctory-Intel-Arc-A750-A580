@echo off
rem Step 2 (once, about 20 minutes): builds every shader ahead of time so the game does not stutter or
rem stop to compile them. Run it again after updating. It resumes where it stopped.
call "%~dp0find-game.cmd" %1 || exit /b 1
set "VICTORY_NO_PAUSE=1"
call "%~dp0launch_arc_a750.cmd" --prebuild-all "%GAME%"
pause
