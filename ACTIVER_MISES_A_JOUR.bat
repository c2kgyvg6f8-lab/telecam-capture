@echo off
rem A lancer UNE FOIS sur chaque ordinateur ou Telecam Capture est deja installe.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Activer-Mises-a-jour.ps1"
echo.
pause
