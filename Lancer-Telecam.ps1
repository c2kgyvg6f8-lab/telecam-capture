# Telecam Capture - lanceur avec mise a jour automatique depuis GitHub.
# 1. met a jour le moteur Python (_internal) si besoin
# 2. met a jour le programme TelecamCapture.exe si besoin
# 3. se met a jour lui-meme pour la fois suivante
# 4. lance le logiciel
# Sans Internet (ou si GitHub ne repond pas), le logiciel se lance tel quel.

$ErrorActionPreference = 'Stop'
$ProgressPreference    = 'SilentlyContinue'
$Repo   = 'c2kgyvg6f8-lab/telecam-capture'
$Base   = "https://raw.githubusercontent.com/$Repo/main"
$Dir    = Split-Path -Parent $MyInvocation.MyCommand.Path
$Exe    = Join-Path $Dir 'TelecamCapture.exe'
$VerLoc = Join-Path $Dir 'version.txt'
$RtLoc  = Join-Path $Dir 'runtime.txt'
$Me     = $MyInvocation.MyCommand.Path
$Log    = Join-Path $Dir 'mise-a-jour.log'
$Splash = $null

function Write-Log($msg) {
    try { Add-Content -Path $Log -Value ("{0:yyyy-MM-dd HH:mm:ss}  {1}" -f (Get-Date), $msg) } catch {}
}

function Read-Ver($text) {
    $h = @{}
    foreach ($line in ($text -split "`r?`n")) {
        if ($line -match '^\s*([a-z0-9_]+)\s*=\s*(.+?)\s*$') { $h[$Matches[1]] = $Matches[2] }
    }
    return $h
}

function Get-Sha($path) { (Get-FileHash -Algorithm SHA256 $path).Hash.ToLower() }

function Show-Splash($text) {
    try {
        Add-Type -AssemblyName System.Windows.Forms
        $f = New-Object System.Windows.Forms.Form
        $f.Text = 'Telecam Capture'; $f.Width = 420; $f.Height = 120
        $f.StartPosition = 'CenterScreen'; $f.FormBorderStyle = 'FixedDialog'
        $f.ControlBox = $false; $f.TopMost = $true
        $l = New-Object System.Windows.Forms.Label
        $l.Text = $text; $l.Dock = 'Fill'; $l.TextAlign = 'MiddleCenter'
        $l.Font = New-Object System.Drawing.Font('Segoe UI', 11)
        $f.Controls.Add($l); $f.Show(); [System.Windows.Forms.Application]::DoEvents()
        return $f
    } catch { return $null }
}

function Download($name, $sha, $out) {
    Invoke-WebRequest -UseBasicParsing -TimeoutSec 600 "$Base/$name" -OutFile $out
    if ((Get-Sha $out) -ne $sha.ToLower()) {
        Remove-Item $out -Force -ErrorAction SilentlyContinue
        throw "empreinte SHA-256 differente pour $name"
    }
}

# Un seul lanceur a la fois (double-clic repete)
$mutex = New-Object System.Threading.Mutex($false, 'Local\TelecamCaptureLanceur')
if (-not $mutex.WaitOne(0)) { exit }

try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    if (-not (Get-Process -Name 'TelecamCapture' -ErrorAction SilentlyContinue)) {
        $remote = Read-Ver ((Invoke-WebRequest -UseBasicParsing -TimeoutSec 6 -Headers @{ 'Cache-Control' = 'no-cache' } "$Base/version.txt").Content)
        $local = @{}; if (Test-Path $VerLoc) { $local = Read-Ver (Get-Content -Raw $VerLoc) }
        $rt    = @{}; if (Test-Path $RtLoc)  { $rt    = Read-Ver (Get-Content -Raw $RtLoc) }

        # 1. moteur Python (_internal)
        if ($remote['runtime'] -and $remote['runtime_sha256'] -and ($remote['runtime'] -ne $rt['runtime'])) {
            $Splash = Show-Splash "Mise a jour de Telecam Capture en cours...`nCela peut prendre une minute."
            $zip = Join-Path $Dir 'runtime.zip.nouveau'
            Download $remote['runtime_file'] $remote['runtime_sha256'] $zip
            $tmp = Join-Path $Dir '_internal.nouveau'
            if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
            Add-Type -AssemblyName System.IO.Compression.FileSystem
            [System.IO.Compression.ZipFile]::ExtractToDirectory($zip, $tmp)
            $cur = Join-Path $Dir '_internal'; $old = Join-Path $Dir '_internal.ancien'
            if (Test-Path $old) { Remove-Item $old -Recurse -Force }
            if (Test-Path $cur) { Rename-Item $cur '_internal.ancien' }
            Move-Item (Join-Path $tmp '_internal') $cur
            Remove-Item $tmp -Recurse -Force; Remove-Item $zip -Force
            Remove-Item $old -Recurse -Force -ErrorAction SilentlyContinue
            Set-Content -Path $RtLoc -Value ("runtime={0}" -f $remote['runtime'])
            Write-Log ("moteur mis a jour : {0} -> {1}" -f $rt['runtime'], $remote['runtime'])
            $local = @{}   # force la mise a jour du programme qui va avec
        }

        # 2. programme
        if ($remote['version'] -and $remote['sha256'] -and ($remote['version'] -ne $local['version'])) {
            if (-not $Splash) { $Splash = Show-Splash 'Mise a jour de Telecam Capture en cours...' }
            $tmp = "$Exe.nouveau"
            Download 'TelecamCapture.exe' $remote['sha256'] $tmp
            if (Test-Path $Exe) { Copy-Item $Exe (Join-Path $Dir 'TelecamCapture_precedent.exe') -Force }
            Move-Item $tmp $Exe -Force
            Set-Content -Path $VerLoc -Value ("version={0}`r`nsha256={1}" -f $remote['version'], $remote['sha256'])
            Write-Log ("programme mis a jour : {0} -> {1}" -f $local['version'], $remote['version'])
        }

        # 3. lanceur (pris en compte au prochain lancement)
        if ($remote['launcher_sha256'] -and ((Get-Sha $Me) -ne $remote['launcher_sha256'].ToLower())) {
            $tmp = "$Me.nouveau"
            Download 'Lancer-Telecam.ps1' $remote['launcher_sha256'] $tmp
            Move-Item $tmp $Me -Force
            Write-Log 'lanceur mis a jour'
        }
    }
} catch {
    Write-Log ("pas de mise a jour : " + $_.Exception.Message)
} finally {
    if ($Splash) { try { $Splash.Close() } catch {} }
}

Start-Process -FilePath $Exe -WorkingDirectory $Dir
$mutex.ReleaseMutex()
