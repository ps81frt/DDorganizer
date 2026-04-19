# DDorganizer

**Organisateur de disque dur piloté par JSON — v5**  
Script PowerShell qui trie automatiquement le contenu de la **racine** d'un disque vers des sous-dossiers catégorisés, sans jamais toucher aux dossiers déjà rangés.  
Toute la logique de tri est dans un fichier JSON externe — le `.ps1` n'a **jamais** besoin d'être modifié.

---

## 📊 Statut

![Platform](https://img.shields.io/badge/platform-Windows%2010%2F11%20x64-brightgreen)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-blue)
![License](https://img.shields.io/badge/license-MIT-green)
![Stars](https://img.shields.io/github/stars/ps81frt/DDorganizer)
![Forks](https://img.shields.io/github/forks/ps81frt/DDorganizer)
![Last commit](https://img.shields.io/github/last-commit/ps81frt/DDorganizer)
![Commit activity](https://img.shields.io/github/commit-activity/m/ps81frt/DDorganizer)
![Repo size](https://img.shields.io/github/repo-size/ps81frt/DDorganizer)
![Views](https://komarev.com/ghpvc/?username=ps81frt&repo=DDorganizer)
---

## Sommaire

- [Fonctionnement](#fonctionnement)
- [Installation](#installation)
- [Usage](#usage)
- [Configuration JSON](#configuration-json)
- [Ajouter une catégorie](#ajouter-une-catégorie)
- [Ajouter un mot-clé à une catégorie existante](#ajouter-un-mot-clé-à-une-catégorie-existante)
- [Fichiers non classés](#fichiers-non-classés)
- [Log](#log)
- [Compatibilité](#compatibilité)
- [Licence](#licence)

---

## Fonctionnement

Le script lit `organise_config_v5.json` et parcourt **uniquement la racine** du disque cible (pas récursif). Pour chaque fichier ou dossier trouvé, il cherche une correspondance dans l'ordre suivant :

1. **Mot-clé** — le nom du fichier contient-il un des mots-clés définis dans la catégorie ? (insensible à la casse)
2. **Extension** — si aucun mot-clé ne correspond, l'extension est-elle listée dans la catégorie ?

Le premier match trouvé détermine la destination. Si aucune règle ne correspond, le fichier est signalé `NON CLASSE` dans le log — rien n'est déplacé.

**Ce qui est toujours ignoré :**
- Les dossiers déjà catégorisés (ceux définis dans le JSON)
- Les fichiers du script lui-même (`organise_*.ps1`, `organise_*.json`, `organise_*.log`)
- Les dossiers système : `$RECYCLE.BIN`, `System Volume Information`, `Recovery`, `msdownld.tmp`

---

## Installation

```powershell
cd "$env:USERPROFILE\Downloads"
iwr https://github.com/ps81frt/DDorganizer/archive/refs/heads/main.zip -OutFile DDorganizer.zip
Expand-Archive DDorganizer.zip -DestinationPath DDorganizer
cd .\DDorganizer\DDorganizer-main\DDorganizer
Unblock-File .\organise_F_*.ps1
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force
.\organise_F_v5.ps1 -Help
```

Le script et le JSON restent dans le dossier extrait. On pointe vers le disque cible via `-Base`.

---

## Usage

```powershell
# Afficher l'aide intégrée
.\organise_F_v5.ps1 -Help

# Simulation sur F:\ — rien ne bouge, tout est loggué (à faire en premier !)
.\organise_F_v5.ps1 -Base "F:\" -DryRun

# Appliquer sur F:\
.\organise_F_v5.ps1 -Base "F:\"

# Appliquer sur D:\
.\organise_F_v5.ps1 -Base "D:\"

# Utiliser un fichier de config différent
.\organise_F_v5.ps1 -Base "F:\" -Config "mon_autre_config.json"

# Combiner : simulation sur D:\ avec un autre JSON
.\organise_F_v5.ps1 -Base "D:\" -Config "config_D.json" -DryRun
```

> ⚠️ **Toujours faire un `-DryRun` avant la première exécution réelle.**  
> Le log est créé automatiquement à la racine du disque cible.

---

## Structure des fichiers

Le script et le JSON peuvent se trouver **n'importe où** (ex. `Downloads`). Le disque cible est spécifié via `-Base`.

```
C:\Users\user\Downloads\DDorganizer\DDorganizer-main\DDorganizer\
├── organise_F_v5.ps1        ← script principal (ne jamais modifier)
└── organise_config_v5.json  ← configuration (seul fichier à éditer)

F:\                          ← disque cible (inchangé sauf nouveaux dossiers)
├── organise_REEL_2026-...log← log créé automatiquement à la racine du disque cible
├── organise_SIMU_2026-...log← log de dry-run
├── 01_Outils_Systeme\       ← créés automatiquement
├── 02_Securite_Forensics\
├── 03_Logiciels_Bureautique\
├── ...
└── 12_Game\
```

---

## Configuration JSON

Le fichier `organise_config_v5.json` contient toutes les règles de tri. C'est le **seul fichier à modifier**. Chaque entrée correspond à un dossier de destination qui sera créé automatiquement s'il n'existe pas.

### Structure d'une catégorie

```json
"01_Outils_Systeme": {
  "keywords": ["AIDA64", "CPU_Z", "hwinfo"],
  "extensions": []
}
```

| Champ        | Type    | Description |
|--------------|---------|-------------|
| `keywords`   | tableau | Fragments de noms de fichiers (insensibles à la casse). Un fichier dont le nom **contient** un de ces mots-clés est classé dans cette catégorie. |
| `extensions` | tableau | Extensions de fichiers (ex. `".iso"`, `".pdf"`). Utilisées en fallback si aucun mot-clé ne correspond. |

Les deux champs peuvent être utilisés ensemble ou séparément. Un tableau vide `[]` signifie que ce critère n'est pas utilisé.

### Catégories incluses par défaut

| Dossier | Contenu |
|---------|---------|
| `01_Outils_Systeme` | Utilitaires système, benchmarks (AIDA64, CPU-Z, GPU-Z, HWiNFO…), nettoyeurs, gestionnaires de partitions |
| `02_Securite_Forensics` | Forensics (KAPE, FTK Imager, WinHex), récupération de mots de passe, analyse réseau (Wireshark) |
| `03_Logiciels_Bureautique` | Office, PDF (Foxit, Nitro, Master PDF), virtualisation (VMware), navigateurs, OBS, GIMP, AnyDesk |
| `04_Multimedia` | FL Studio, DaVinci Resolve, samples audio — inclut `.flp` `.mp3` `.wav` `.mp4` `.mkv` `.flac` |
| `05_Dev_Scripts` | SDK, IDE (VSCode), LTspice, Pi-hole — inclut `.ps1` `.py` `.sh` `.bat` `.js` |
| `06_Radio_TYT` | Logiciels et firmwares radio numérique TYT/Tytera (MD-380, MD-390, MD-398) |
| `07_Drivers_Hardware` | Pilotes AMD (chipset, Ryzen, Radeon/Adrenalin), Corsair LINK |
| `08_WinPE_ISO_Boot` | Images ISO, WinPE, Sergei Strelec, Parted Magic, Ventoy, Balena Etcher — inclut `.iso` |
| `09_Book_Doc` | Livres et documentation technique — inclut `.pdf` `.epub` `.mobi` |
| `10_SENSIBLE` | Mots de passe, données bancaires, sauvegardes critiques — inclut `.kdbx` `.key` `.csv` |
| `11_Temp_Ignore` | Fichiers temporaires et résidus de téléchargement — inclut `.tmp` `.bin` |
| `12_Game` | Launchers et jeux (Riot, Steam, Conan, Soulmask…) |

---

## Ajouter une catégorie

Ouvrir `organise_config_v5.json` dans un éditeur de texte et ajouter un bloc **avant le dernier `}`** du fichier :

```json
  "13_MaCategorie": {
    "keywords": ["motcle1", "motcle2"],
    "extensions": [".ext1", ".ext2"]
  }
```

**Exemple concret — ajouter une catégorie pour les archives :**

```json
  "13_Archives": {
    "keywords": ["backup", "archive", "sauvegarde"],
    "extensions": [".zip", ".7z", ".rar", ".tar", ".gz"]
  }
```

Enregistrer le fichier, relancer le script. Le dossier `13_Archives` sera créé automatiquement et les fichiers correspondants y seront déplacés.

> **Règle de nommage :** préfixer avec un numéro pour contrôler l'ordre de priorité. `01_` est testé en premier, `12_` en dernier. En cas de conflit potentiel entre catégories, placer la plus spécifique avec le numéro le plus bas.

---

## Ajouter un mot-clé à une catégorie existante

Ouvrir `organise_config_v5.json`, trouver la catégorie concernée et compléter le tableau `keywords` :

**Avant :**
```json
"01_Outils_Systeme": {
  "keywords": ["AIDA64", "CPU_Z", "hwinfo"],
  "extensions": []
}
```

**Après — ajout de `CrystalDisk` et `Speccy` :**
```json
"01_Outils_Systeme": {
  "keywords": ["AIDA64", "CPU_Z", "hwinfo", "CrystalDisk", "Speccy"],
  "extensions": []
}
```

Le mot-clé est insensible à la casse et correspond à n'importe quelle position dans le nom du fichier. `"CrystalDisk"` classera `CrystalDiskInfo_8.17.14.exe` et `CrystalDiskMark_8.zip`.

---

## Fichiers non classés

Après exécution, ouvrir le log et chercher les lignes `WARN | NON CLASSE` :

```
14:32:05 | WARN  | NON CLASSE  --> MonLogiciel_v2.3.exe  [ajouter dans le JSON]
```

Pour chaque fichier non classé :
1. Identifier la catégorie appropriée dans le JSON
2. Ajouter un fragment du nom (`MonLogiciel`) dans le tableau `keywords` de cette catégorie
3. Relancer le script

Il n'est pas nécessaire de mettre le nom complet — un fragment suffisant pour être unique convient.

---

## Log

Un fichier log est créé automatiquement à chaque exécution à la racine du disque cible :

```
organise_REEL_2026-04-20_14h32m00s.log   ← exécution réelle
organise_SIMU_2026-04-20_14h30m00s.log   ← dry-run
```

### Format des entrées

```
14:32:05 | OK    | DEPLACE     --> CPU_Z_2.09.zip         =>  01_Outils_Systeme\
14:32:05 | INFO  | DRY-RUN     --> GPU-Z_v2.59.exe        =>  01_Outils_Systeme\
14:32:05 | WARN  | NON CLASSE  --> UnknownApp_v3.exe       [ajouter dans le JSON]
14:32:05 | WARN  | CONFLIT     --> AIDA64.zip              (existe deja dans 01_Outils_Systeme)
```

| Niveau  | Signification |
|---------|--------------|
| `OK`    | Fichier déplacé avec succès |
| `INFO`  | Information générale ou résultat dry-run |
| `WARN`  | Fichier non classé ou conflit de nom (fichier déjà présent dans la destination) |
| `ERROR` | Erreur lors du déplacement |

### Bilan final

Le log se termine toujours par un résumé :

```
14:32:10 | OK    | Deplaces    : 47
14:32:10 | WARN  | Conflits    : 2
14:32:10 | WARN  | Non classes : 5  --> ajoute-les dans le JSON !
```

---

## Compatibilité

- Windows 10 / Windows 11
- PowerShell 5.1 ou supérieur (inclus nativement dans Windows 10/11)
- Les noms de fichiers contenant des crochets `[ ]` sont gérés nativement via `-LiteralPath` — aucune action requise

---

## Licence

Usage personnel et libre. Aucune garantie fournie.  
Toujours tester avec `-DryRun` avant d'appliquer sur un disque de production.
---

## ⚠️ Avertissement antivirus

Microsoft Defender et d'autres antivirus peuvent signaler ce script comme suspect. Il s'agit d'un **faux positif** sans lien avec un quelconque logiciel malveillant.

Ce type de détection est courant pour les scripts PowerShell qui :

- Parcourent et déplacent des fichiers en masse sur un disque
- S'exécutent avec des droits utilisateur étendus
- Sont téléchargés depuis Internet (zone Mark-of-the-Web)

> Defender ne signale pas ce script au moment de la publication, mais ses systèmes de détection par apprentissage automatique peuvent le signaler dans les jours suivant une nouvelle release.

❗ **Si Defender ou un autre antivirus bloque le script :**

- L'exécution peut être interrompue en cours de traitement
- Des fichiers peuvent rester non déplacés sans message d'erreur visible

👉 Deux options pour éviter le blocage :

Ajouter une exclusion Defender sur le dossier du script :
```powershell
Add-MpPreference -ExclusionPath "$env:USERPROFILE\Downloads\DDorganizer\DDorganizer-main\DDorganizer"
```

Ou débloquer uniquement le fichier (inclus dans l'installation) :
```powershell
Unblock-File .\organise_F_*.ps1
```
