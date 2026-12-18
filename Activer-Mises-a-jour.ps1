# Installe le lanceur avec mise a jour automatique et recree les raccourcis.
# Appele par ACTIVER_MISES_A_JOUR.bat (a lancer une fois par ordinateur).

$ErrorActionPreference = 'Stop'
$src  = Split-Path -Parent $MyInvocation.MyCommand.Path
$dest = Join-Path $env:LOCALAPPDATA 'Programs\TelecamCapture'

if (-not (Test-Path (Join-Path $dest '_internal'))) {
    Write-Host "Telecam Capture n'est pas installe dans $dest." -ForegroundColor Red
    Write-Host "Installez-le d'abord avec INSTALLER.bat, puis relancez ce fichier."
    exit 1
}

foreach ($f in @('Lancer-Telecam.ps1', 'Lancer-Telecam.vbs')) {
    Copy-Item -Path (Join-Path $src $f) -Destination $dest -Force
    Unblock-File -Path (Join-Path $dest $f) -ErrorAction SilentlyContinue
}

$desktop   = [Environment]::GetFolderPath('Desktop')
$startMenu = [Environment]::GetFolderPath('Programs')
$links = @(
    (Join-Path $desktop   'Telecam Capture.lnk'),
    (Join-Path $startMenu 'Telecam Capture.lnk')
)

$shell = New-Object -ComObject WScript.Shell
foreach ($p in $links) {
    $s = $shell.CreateShortcut($p)
    $s.TargetPath       = Join-Path $env:WINDIR 'System32\wscript.exe'
    $s.Arguments        = '"' + (Join-Path $dest 'Lancer-Telecam.vbs') + '"'
    $s.WorkingDirectory = $dest
    $s.IconLocation     = (Join-Path $dest 'TelecamCapture.exe') + ',0'
    $s.Description      = 'Telecam Capture (avec mises a jour automatiques)'
    $s.Save()
    Write-Host "Raccourci cree : $p"
}

Write-Host ''
Write-Host 'Mises a jour automatiques activees.' -ForegroundColor Green
Write-Host "A chaque lancement depuis le raccourci du bureau ou du menu Demarrer,"
Write-Host "le logiciel verifie sur GitHub s'il existe une nouvelle version."
Write-Host ''
Write-Host 'IMPORTANT : si Telecam Capture est epingle a la barre des taches,'
Write-Host 'desepinglez-le, puis faites clic droit sur le raccourci du bureau'
Write-Host 'et choisissez "Epingler a la barre des taches".'
