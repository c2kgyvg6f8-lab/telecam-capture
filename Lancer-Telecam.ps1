# Telecam Capture - lanceur avec mise a jour automatique depuis GitHub.
# Verifie s'il existe une nouvelle version, l'installe, puis lance le logiciel.
# Sans Internet (ou si GitHub ne repond pas), le logiciel se lance tel quel.

$ErrorActionPreference = 'Stop'
$Repo   = 'c2kgyvg6f8-lab/telecam-capture'
$Base   = "https://raw.githubusercontent.com/$Repo/main"
$Dir    = Split-Path -Parent $MyInvocation.MyCommand.Path
$Exe    = Join-Path $Dir 'TelecamCapture.exe'
$VerLoc = Join-Path $Dir 'version.txt'
$Log    = Join-Path $Dir 'mise-a-jour.log'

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

try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $running = Get-Process -Name 'TelecamCapture' -ErrorAction SilentlyContinue
    if (-not $running) {
        $remote = Read-Ver ((Invoke-WebRequest -UseBasicParsing -TimeoutSec 6 -Headers @{ 'Cache-Control' = 'no-cache' } "$Base/version.txt").Content)
        $local  = @{}
        if (Test-Path $VerLoc) { $local = Read-Ver (Get-Content -Raw $VerLoc) }

        if ($remote['version'] -and $remote['sha256'] -and ($remote['version'] -ne $local['version'])) {
            $tmp = "$Exe.nouveau"
            Invoke-WebRequest -UseBasicParsing -TimeoutSec 120 "$Base/TelecamCapture.exe" -OutFile $tmp
            $sha = (Get-FileHash -Algorithm SHA256 $tmp).Hash.ToLower()
            if ($sha -eq $remote['sha256'].ToLower()) {
                if (Test-Path $Exe) { Copy-Item $Exe (Join-Path $Dir 'TelecamCapture_precedent.exe') -Force }
                Move-Item $tmp $Exe -Force
                Set-Content -Path $VerLoc -Value ("version={0}`r`nsha256={1}" -f $remote['version'], $remote['sha256'])
                Write-Log ("mise a jour installee : {0} -> {1}" -f $local['version'], $remote['version'])
            } else {
                Remove-Item $tmp -Force -ErrorAction SilentlyContinue
                Write-Log "fichier telecharge refuse (empreinte SHA-256 differente)"
            }
        }
    }
} catch {
    Write-Log ("pas de mise a jour : " + $_.Exception.Message)
}

Start-Process -FilePath $Exe -WorkingDirectory $Dir
