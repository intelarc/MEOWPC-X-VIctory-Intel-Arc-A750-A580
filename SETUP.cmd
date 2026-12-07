@echo off
rem Step 1: downloads the Microsoft and Intel runtime DLLs from their official sources (checked by SHA-256).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0get-runtime.ps1"
pause
