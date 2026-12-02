#!/usr/bin/env bash
# Crée un .nro autonome pour un fangame RPG Maker XP / Pokémon Essentials.
#
# Usage :
#   pack-game.sh <dossier_du_jeu | archive.zip/.7z> "<Titre>" "<Auteur>" <dossier_bootstrap> [dossier_sortie] [icone.jpg]
#
# <dossier_bootstrap> = contenu de l'artefact "switch-bootstrap" du workflow
#                       (mkxp-z_bootstrap.elf + romfs/).
# Nécessite nacptool et elf2nro (paquet switch-tools de devkitPro), zip, unzip/7z.
set -euo pipefail

SRC=${1:?jeu manquant}
TITLE=${2:?titre manquant}
AUTHOR=${3:-Fangame}
BOOT=${4:?dossier bootstrap manquant}
OUT=${5:-./out}
ICON=${6:-}
VERSION=${GAME_VERSION:-1.0.0}

for t in nacptool elf2nro zip; do
  command -v "$t" >/dev/null || { echo "Outil manquant : $t" >&2; exit 1; }
done

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

# 1) Extraire le jeu si c'est une archive
if [ -d "$SRC" ]; then
  GAMEROOT_SEARCH=$SRC
else
  mkdir -p "$WORK/extract"
  case "$(file -b --mime-type "$SRC" 2>/dev/null || echo unknown)" in
    application/zip) unzip -q "$SRC" -d "$WORK/extract" ;;
    *) 7z x -y -o"$WORK/extract" "$SRC" >/dev/null ;;
  esac
  GAMEROOT_SEARCH=$WORK/extract
fi

# 2) Trouver le dossier racine du jeu (celui qui contient Game.ini)
INI=$(find "$GAMEROOT_SEARCH" -maxdepth 4 -iname 'game.ini' -print | head -n 1)
[ -n "$INI" ] || { echo "Game.ini introuvable : ce n'est pas un jeu RPG Maker XP ?" >&2; exit 1; }
GAMEROOT=$(dirname "$INI")
echo "Racine du jeu : $GAMEROOT"

# 3) Préparer la RomFS : copie du romfs bootstrap + Game.mkxpz (zip SANS compression)
cp -r "$BOOT/romfs" "$WORK/romfs"
rm -f "$WORK/romfs/Game.mkxpz"
# Fichiers Windows inutiles sur Switch
( cd "$GAMEROOT" && zip -q -r0 "$WORK/romfs/Game.mkxpz" . \
    -x '*.exe' -x '*.dll' -x 'Saves/*' -x '*.log' )

# 4) Métadonnées + NRO
mkdir -p "$OUT"
SAFE=$(echo "$TITLE" | { iconv -f UTF-8 -t ASCII//TRANSLIT 2>/dev/null || cat; } | tr -c 'A-Za-z0-9._-' '_' | sed 's/_*$//')
nacptool --create "$TITLE" "$AUTHOR" "$VERSION" "$WORK/control.nacp"
ICON_ARGS=()
[ -n "$ICON" ] && ICON_ARGS=(--icon="$ICON")
elf2nro "$BOOT/mkxp-z_bootstrap.elf" "$OUT/$SAFE.nro" \
  --romfsdir="$WORK/romfs" --nacp="$WORK/control.nacp" "${ICON_ARGS[@]}"

echo "OK : $OUT/$SAFE.nro"
echo "Copie-le dans /switch/$SAFE/$SAFE.nro sur la carte SD."
