# Pokémon XP Switch

Lecteur de fangames **RPG Maker XP / Pokémon Essentials** pour **Nintendo Switch 1** (homebrew, Atmosphère).
Basé sur [mkxp-z](https://github.com/mkxp-z/mkxp-z), branche `libretro` de [white-axe/mkxp-z](https://github.com/white-axe/mkxp-z), empaqueté avec RetroArch.

Jeux de test : **Pokémon Fire Ash** (Essentials v19.1, mkxp-z) et **Pokémon Re:Union**.

## Compiler

La compilation se fait sur GitHub Actions (devkitPro + conteneur libretro) :

1. Onglet **Actions** → **Build Switch** → **Run workflow**.
2. Attendre la fin (compter environ une heure la première fois).
3. Télécharger les artefacts :
   - `switch-standard` → `mkxp-z_switch.nro` (lecteur universel)
   - `switch-bootstrap` → base pour un `.nro` autonome par jeu
   - `jeu-nro` → seulement si `game_url` a été rempli

## Télécharger

Dernière version : onglet **Releases** du dépôt → `kit-sd-pokemon-xp.zip`, à extraire à la racine de la carte SD.
Il contient le core (`retroarch/cores/mkxp-z_libretro_libnx.nro`), son fichier `retroarch/info/mkxp-z_libretro.info`
(sans lui RetroArch affiche « No core available ») et un raccourci pour le menu Homebrew.
Dans le menu Homebrew il s'affiche sous le nom **Pokemon XP Player**.

## Installer (lecteur universel)

```
SD:/
├── switch/mkxp-z/mkxp-z_switch.nro
└── pokemon-xp/
    ├── FireAsh/      ← dossier du jeu tel quel (Game.ini, Data/, Graphics/, Audio/, Fonts/…)
    └── ReUnion/
```

Lancer le `.nro` depuis le menu Homebrew (**en mode titre**, en maintenant R sur un jeu, pas via l'album, pour avoir toute la RAM) →
**Load Content** → `pokemon-xp/FireAsh/Game.ini`.

Les fichiers `.exe` / `.dll` Windows sont ignorés. Les archives `Game.rgssad` chiffrées sont supportées.

## .nro autonome (une icône par jeu)

Avec devkitPro installé sur PC (paquet `switch-tools`) :

```bash
bash scripts/pack-game.sh "Pokemon Fire Ash/" "Pokémon Fire Ash" "Fire Ash Team" switch-bootstrap/ out/ icone.jpg
```

Ou directement sur GitHub : remplir `game_url` (lien **direct** vers le .zip du jeu) au lancement du workflow.
Pour avoir l'icône sur l'écran d'accueil : créer un forwarder (NTON, Switch-NSP-Forwarder).

## Overclocking

Indispensable pour les combats Essentials. Utiliser **sys-clk** avec un profil pour ce titre
(ex. CPU 1785 MHz, GPU 921 MHz en portable). RetroArch : laisser *Threaded Video* désactivé.

## Compatibilité

| Version Essentials | Moteur d'origine | Attendu |
|---|---|---|
| v19 / v20 / v21 | mkxp-z | ✅ conçu pour |
| ≤ v18 | RGSS Windows (Game.exe) | ⚠️ selon les scripts Win32API |

Tests automatiques (workflow *Game test*, même moteur compilé pour PC) :

| Jeu | Moteur | Résultat |
|---|---|---|
| Pokémon Fire Ash 3.6 Part 1.2 | Essentials v19.1 (mkxp-z, Ruby 3.0) | ✅ intro, écran titre, carte, menu équipe |
| Pokémon Re:Union 2.1 | Essentials récent (mkxp-z, Ruby 3.1) | ✅ choix de langue, intro, écran titre |

Pour tester un autre jeu : Actions → **Game test** → nom + lien Mega/direct.

## Licence

mkxp-z : GPLv2+ (binaires GPLv3 si OpenSSL). RetroArch : GPLv3.
Les jeux ne sont pas inclus : à télécharger depuis leurs sites officiels.
