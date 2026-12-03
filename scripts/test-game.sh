#!/usr/bin/env bash
# Lance un jeu RPG Maker XP dans RetroArch (core mkxp-z Linux) sans écran,
# appuie sur des touches pour passer les écrans titre et prend des captures.
#
# Usage : test-game.sh <core.so> <dossier_du_jeu> <dossier_sortie> [durée_s]
set -uo pipefail

CORE=$(realpath "$1"); GAME=$(realpath "$2"); OUT=$(mkdir -p "$3" && realpath "$3"); DUR=${4:-90}

INI=$(find "$GAME" -maxdepth 4 -iname 'game.ini' -print | head -n 1)
[ -n "$INI" ] || { echo "Game.ini introuvable dans $GAME" | tee "$OUT/ERREUR.txt"; exit 1; }
ROOT=$(dirname "$INI")
{
  echo "Racine : $ROOT"
  echo "--- Game.ini"; cat "$INI"
  echo; echo "--- mkxp.json"; cat "$ROOT/mkxp.json" 2>/dev/null || echo "(absent)"
  echo; echo "--- Contenu"; ls -la "$ROOT"
  echo; echo "--- Scripts"; ls -la "$ROOT/Data/" | grep -i script
} > "$OUT/infos.txt" 2>&1

CFG=$(mktemp -d)
mkdir -p "$CFG/saves" "$CFG/states" "$CFG/system"
cat > "$CFG/retroarch.cfg" <<EOF
video_driver = "gl"
video_fullscreen = "false"
video_windowed_width = "1280"
video_windowed_height = "720"
audio_driver = "null"
input_driver = "x"
menu_driver = "rgui"
pause_nonactive = "false"
config_save_on_exit = "false"
savefile_directory = "$CFG/saves"
savestate_directory = "$CFG/states"
system_directory = "$CFG/system"
screenshot_directory = "$OUT"
log_verbosity = "true"
gamemode_enable = "false"
video_threaded = "false"
libretro_log_level = "0"
EOF

export DISPLAY=:99
Xvfb :99 -screen 0 1280x720x24 >/dev/null 2>&1 &
XPID=$!
sleep 2

START=$(date +%s)
WRAP=""; command -v dbus-run-session >/dev/null && WRAP="dbus-run-session --"
$WRAP retroarch --config "$CFG/retroarch.cfg" --verbose --log-file="$OUT/retroarch.log" \
  -L "$CORE" "$INI" > "$OUT/stdout.log" 2>&1 &
RPID=$!

shot=0
while kill -0 "$RPID" 2>/dev/null; do
  t=$(( $(date +%s) - START ))
  [ "$t" -ge "$DUR" ] && break
  sleep 5
  shot=$((shot + 1))
  import -window root "$OUT/$(printf '%02d' "$shot")_${t}s.png" 2>/dev/null
  # Après 20 s : appuyer sur Entrée / X (Start / A) pour avancer dans les menus
  if [ "$t" -ge 20 ]; then
    win=$(xdotool search --name RetroArch 2>/dev/null | head -n 1)
    [ -n "$win" ] && xdotool windowactivate --sync "$win" 2>/dev/null
    xdotool key --delay 150 Return x 2>/dev/null
  fi
done

if kill -0 "$RPID" 2>/dev/null; then
  echo "OK : le jeu tournait encore après ${DUR}s" > "$OUT/RESULTAT.txt"
  kill "$RPID"; sleep 2; kill -9 "$RPID" 2>/dev/null
else
  wait "$RPID"; code=$?
  echo "ECHEC : RetroArch s'est arrêté au bout de $(( $(date +%s) - START ))s (code $code)" > "$OUT/RESULTAT.txt"
fi
kill "$XPID" 2>/dev/null
grep -iE "error|exception|\[libretro\]|mkxp" "$OUT/retroarch.log" | head -n 200 > "$OUT/erreurs.txt" || true
cat "$OUT/RESULTAT.txt"
