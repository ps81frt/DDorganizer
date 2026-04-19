# =============================================================
#
#  Organisateur de disque dur — v5.0
#  Auteur  : ps81frt @ itdevops
#  Config  : organise_config_v4.json
#  Modifie : 2026-04-19
# =============================================================
#
#  PRINCIPE
#  --------
#  Ce script lit un fichier JSON de config et deplace
#  automatiquement tous les fichiers/dossiers de la RACINE
#  d'un disque vers des sous-dossiers categorises.
#  Il ne touche JAMAIS aux sous-dossiers deja ranges.
#
#  POUR AJOUTER UNE CATEGORIE
#  --------------------------
#  Ouvre organise_config_v4.json et ajoute un bloc :
#
#    "11_MaCategorie": {
#      "keywords": ["motcle1", "motcle2"],
#      "extensions": [".ext1", ".ext2"]
#    }
#
#  Le script creera le dossier et rangera tout seul.
#  Ne modifie JAMAIS ce fichier .ps1 !
#
#  POUR AJOUTER UN MOT-CLE A UNE CATEGORIE EXISTANTE
#  --------------------------------------------------
#  Ouvre le JSON, trouve la categorie, ajoute le mot-cle :
#    "keywords": ["existant1", "existant2", "nouveau"]
#
#  USAGE
#  -----
#    .\organise_F_v5.ps1 -Help              affiche cette aide
#    .\organise_F_v5.ps1 -DryRun            simulation (rien ne bouge)
#    .\organise_F_v5.ps1                    applique sur F:\
#    .\organise_F_v5.ps1 -Base "D:\"        applique sur D:\
#    .\organise_F_v5.ps1 -Config "mon.json" utilise un autre JSON
#
#  FICHIERS NON CLASSES
#  --------------------
#  Si un fichier apparait en WARN "NON CLASSE" dans le log,
#  ajoute son nom (ou un bout) dans le JSON et relance.
#
#  GESTION DES CROCHETS [ ] DANS LES NOMS
#  ----------------------------------------
#  Gere nativement via -LiteralPath. Aucune action requise.
#
# =============================================================

param(
    [string]$Base   = "F:\",
    [string]$Config = "organise_config_v5.json",
    [switch]$DryRun,
    [switch]$Help
)

# ── Banniere ───────────────────────────────────────────
function Show-Banner {

    Write-Host ""

    # Banner ASCII
    $banner = @"
 ██████╗ ██████╗  ██████╗  █████╗ ███╗   ██╗██╗███████╗███████╗██████╗ 
██╔═══██╗██╔══██╗██╔════╝ ██╔══██╗████╗  ██║██║╚══███╔╝██╔════╝██╔══██╗
██║   ██║██████╔╝██║  ███╗███████║██╔██╗ ██║██║  ███╔╝ █████╗  ██████╔╝
██║   ██║██╔══██╗██║   ██║██╔══██║██║╚██╗██║██║ ███╔╝  ██╔══╝  ██╔══██╗
╚██████╔╝██║  ██║╚██████╔╝██║  ██║██║ ╚████║██║███████╗███████╗██║  ██║
 ╚═════╝ ╚═╝  ╚═╝ ╚═════╝ ╚═╝  ╚═╝╚═╝  ╚═══╝╚═╝╚══════╝╚══════╝╚═╝  ╚═╝
"@

    Write-Host $banner -ForegroundColor Cyan

    # 🔍 Détection JSON
    $configFile = Get-ChildItem -Path "." -Filter "*.json" -File | Select-Object -First 1

    $configName = "Aucun fichier JSON"
    $version = ""

    if ($configFile) {
        $configName = $configFile.Name

        try {
            $json = Get-Content $configFile.FullName -Raw | ConvertFrom-Json

            # tente plusieurs noms possibles pour être robuste
            if ($json.version) { $version = $json.version }
            elseif ($json.Version) { $version = $json.Version }
            elseif ($json.appVersion) { $version = $json.appVersion }

        } catch {
            $version = ""
        }
    }

    # 👤 user + machine
    $author = "$env:USERNAME@$env:COMPUTERNAME"

    Write-Host ""

    if ($version) {
        Write-Host "  Organisateur de disque dur $version — $author" -ForegroundColor DarkCyan
    } else {
        Write-Host "  Organisateur de disque dur — $author" -ForegroundColor DarkCyan
    }

    Write-Host "  Config : $configName" -ForegroundColor DarkGray
    Write-Host ""
}

# ── Aide ───────────────────────────────────────────────────────
function Show-Help {
    Show-Banner
    Write-Host "  USAGE" -ForegroundColor Yellow
    Write-Host "  -----"
    Write-Host "    .\organise_F_v5.ps1 -Help              affiche cette aide"
    Write-Host "    .\organise_F_v5.ps1 -DryRun            simulation (rien ne bouge)"
    Write-Host "    .\organise_F_v5.ps1                    applique sur F:\"
    Write-Host "    .\organise_F_v5.ps1 -Base `"D:\`"        applique sur D:\"
    Write-Host "    .\organise_F_v5.ps1 -Config `"mon.json`" utilise un autre JSON"
    Write-Host ""
    Write-Host "  AJOUTER UNE NOUVELLE CATEGORIE" -ForegroundColor Yellow
    Write-Host "  -------------------------------"
    Write-Host "    Ouvre organise_config_v4.json et ajoute :"
    Write-Host ""
    Write-Host '    "11_MaCategorie": {'
    Write-Host '      "keywords": ["motcle1", "motcle2"],'
    Write-Host '      "extensions": [".ext1"]'
    Write-Host '    }'
    Write-Host ""
    Write-Host "  AJOUTER UN MOT-CLE A UNE CATEGORIE EXISTANTE" -ForegroundColor Yellow
    Write-Host "  ----------------------------------------------"
    Write-Host '    "keywords": ["existant1", "existant2", "nouveau"]'
    Write-Host ""
    Write-Host "  FICHIERS NON CLASSES" -ForegroundColor Yellow
    Write-Host "  ---------------------"
    Write-Host "    Les WARN dans le log = fichiers sans categorie."
    Write-Host "    Ajoute un bout du nom dans le JSON et relance."
    Write-Host ""
    Write-Host "  NOTE" -ForegroundColor Yellow
    Write-Host "  ----"
    Write-Host "    Les noms avec [ ] sont geres automatiquement."
    Write-Host "    Ne modifie jamais ce .ps1, uniquement le JSON."
    Write-Host ""
    exit 0
}

# ── Affiche l'aide si demande ──────────────────────────────────
if ($Help) { Show-Help }

Show-Banner

# ── Chemins ────────────────────────────────────────────────────
$ScriptDir  = Split-Path -Parent $MyInvocation.MyCommand.Path
$ConfigPath = if ([System.IO.Path]::IsPathRooted($Config)) { $Config } else { Join-Path $ScriptDir $Config }
$LogTag     = if ($DryRun) { "SIMU" } else { "REEL" }
$LogFile    = Join-Path $Base ("organise_{0}_{1}.log" -f $LogTag, (Get-Date -Format "yyyy-MM-dd_HH'h'mm'm'ss's'"))

# ── Log ────────────────────────────────────────────────────────
function Write-Log {
    param([string]$Level, [string]$Msg)
    $line = "{0} | {1,-5} | {2}" -f (Get-Date -Format "HH:mm:ss"), $Level, $Msg
    Add-Content -Path $LogFile -Value $line -Encoding UTF8
    switch ($Level) {
        "INFO"  { Write-Host $line -ForegroundColor Cyan }
        "WARN"  { Write-Host $line -ForegroundColor Yellow }
        "ERROR" { Write-Host $line -ForegroundColor Red }
        "OK"    { Write-Host $line -ForegroundColor Green }
        default { Write-Host $line }
    }
}

# ── Verification config ────────────────────────────────────────
if (-not (Test-Path $ConfigPath)) {
    Write-Host "[ERREUR] Config introuvable : $ConfigPath" -ForegroundColor Red
    Write-Host "Lance : .\organise_F_v5.ps1 -Help" -ForegroundColor Yellow
    exit 1
}
$Regles = Get-Content $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json

# ── Elements systeme a ignorer ─────────────────────────────────
$DossiersCibles = $Regles.PSObject.Properties.Name
$Ignorer = @(
    '$RECYCLE.BIN',
    'System Volume Information',
    'Recovery',
    'msdownld.tmp'
)

# ── Resume ─────────────────────────────────────────────────────
Write-Log "INFO" ("=" * 55)
Write-Log "INFO" "Racine  : $Base"
Write-Log "INFO" "Config  : $ConfigPath"
Write-Log "INFO" ("Mode    : " + $(if ($DryRun) { "SIMULATION — rien ne bouge" } else { "REEL — fichiers deplaces" }))
Write-Log "INFO" ("=" * 55)

# ── Compteurs ──────────────────────────────────────────────────
$cOk = 0; $cConflit = 0; $cNonClasse = 0

# ── Scan racine (pas recursif) + LiteralPath pour les [] ───────
$Items = Get-ChildItem -LiteralPath $Base -Force | Where-Object {
    $_.Name -notin $DossiersCibles -and
    $_.Name -notin $Ignorer -and
    $_.Name -notlike "organise_*.log" -and
    $_.Name -notlike "organise_*.ps1" -and
    $_.Name -notlike "organise_*.json"
}

foreach ($Item in $Items) {
    $NomLower  = $Item.Name.ToLower()
    $Ext       = $Item.Extension.ToLower()
    $Categorie = $null

    foreach ($Prop in $Regles.PSObject.Properties) {
        $Cat   = $Prop.Name
        $Regle = $Prop.Value

        foreach ($KW in $Regle.keywords) {
            if ($NomLower -like ("*" + $KW.ToLower() + "*")) {
                $Categorie = $Cat; break
            }
        }
        if ($Categorie) { break }

        foreach ($E in $Regle.extensions) {
            if ($Ext -eq $E.ToLower()) {
                $Categorie = $Cat; break
            }
        }
        if ($Categorie) { break }
    }

    if (-not $Categorie) {
        Write-Log "WARN" "NON CLASSE  --> $($Item.Name)  [ajouter dans le JSON]"
        $cNonClasse++
        continue
    }

    $DstDir = Join-Path $Base $Categorie
    $Dst    = Join-Path $DstDir $Item.Name

    if (Test-Path -LiteralPath $Dst) {
        Write-Log "WARN" "CONFLIT     --> $($Item.Name)  (existe deja dans $Categorie)"
        $cConflit++
        continue
    }

    if ($DryRun) {
        Write-Log "INFO" "DRY-RUN     --> $($Item.Name)  =>  $Categorie\"
    } else {
        if (-not (Test-Path -LiteralPath $DstDir)) {
            New-Item -ItemType Directory -Path $DstDir | Out-Null
        }
        Move-Item -LiteralPath $Item.FullName -Destination $Dst -ErrorAction Stop
        Write-Log "OK"   "DEPLACE     --> $($Item.Name)  =>  $Categorie\"
    }
    $cOk++
}

# ── Bilan final ────────────────────────────────────────────────
Write-Log "INFO" ("=" * 55)
Write-Log "OK"   "Deplaces    : $cOk"
if ($cConflit   -gt 0) { Write-Log "WARN" "Conflits    : $cConflit" }
if ($cNonClasse -gt 0) { Write-Log "WARN" "Non classes : $cNonClasse  --> ajoute-les dans le JSON !" }
if ($DryRun)           { Write-Log "INFO" "--> Relance SANS -DryRun pour appliquer" }
Write-Log "INFO" ("=" * 55)
Write-Log "INFO" "Log : $LogFile"
