@echo off
chcp 65001 >nul
rem A lancer UNE FOIS sur chaque ordinateur ou Telecam Capture est deja installe.
rem Installe le lanceur avec mise a jour automatique et refait les raccourcis.

set "DEST=%LOCALAPPDATA%\Programs\TelecamCapture"
if not exist "%DEST%\_internal" (
  echo Telecam Capture n'est pas installe dans %DEST%.
  echo Installez-le d'abord avec INSTALLER.bat, puis relancez ce fichier.
  pause
  exit /b 1
)

copy /Y "%~dp0Lancer-Telecam.ps1" "%DEST%\" >nul
copy /Y "%~dp0Lancer-Telecam.vbs" "%DEST%\" >nul

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$d=$env:LOCALAPPDATA+'\Programs\TelecamCapture';" ^
  "$w=New-Object -ComObject WScript.Shell;" ^
  "foreach($p in @([Environment]::GetFolderPath('Desktop')+'\Telecam Capture.lnk', $env:APPDATA+'\Microsoft\Windows\Start Menu\Programs\Telecam Capture.lnk')){" ^
  "  $s=$w.CreateShortcut($p); $s.TargetPath=$env:WINDIR+'\System32\wscript.exe';" ^
  "  $s.Arguments='\"'+$d+'\Lancer-Telecam.vbs\"'; $s.WorkingDirectory=$d;" ^
  "  $s.IconLocation=$d+'\TelecamCapture.exe,0'; $s.Save() }"

echo.
echo Mises a jour automatiques activees.
echo A chaque lancement depuis le raccourci du bureau ou du menu Demarrer,
echo le logiciel verifie sur GitHub s'il existe une nouvelle version.
echo.
echo IMPORTANT : si Telecam Capture est epingle a la barre des taches,
echo desepinglez-le, puis faites clic droit sur le raccourci du bureau
echo et choisissez "Epingler a la barre des taches".
echo.
pause
