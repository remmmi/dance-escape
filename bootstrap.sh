#!/usr/bin/env bash
#
# Dance Escape — bootstrap fresh instance.
#
# One-liner :
#   curl -fsSL https://raw.githubusercontent.com/remmmi/dance-escape/main/bootstrap.sh | bash
#
# Variables (overridable) :
#   TARGET  — répertoire de clone   (défaut $HOME/dance-escape)
#   PORT    — port HTTP du serveur  (défaut 3033)
#   REPO    — URL git du repo       (défaut https://github.com/remmmi/dance-escape.git)
#   START   — 1 pour démarrer le serveur en fin de bootstrap (défaut 0)
#
# Exemples :
#   bash <(curl -fsSL .../bootstrap.sh)                       # défauts
#   TARGET=/srv/dance PORT=3000 bash <(curl -fsSL .../bootstrap.sh)
#   START=1 bash <(curl -fsSL .../bootstrap.sh)               # clone + install + lance
#
# Après bootstrap :
#   1. Ouvrir http://localhost:$PORT/justmarried/  (admin Réglages)
#   2. Cliquer ⤒ « Restaurer un snapshot » si tu en as un d'une autre instance,
#      OU configurer publicBaseUrl, SMTP, emails à la main.

set -euo pipefail

TARGET="${TARGET:-$HOME/dance-escape}"
PORT="${PORT:-3033}"
REPO="${REPO:-https://github.com/remmmi/dance-escape.git}"
START="${START:-0}"

say()  { printf "\033[36m→\033[0m %s\n" "$*"; }
ok()   { printf "\033[32m✓\033[0m %s\n" "$*"; }
err()  { printf "\033[31m✗\033[0m %s\n" "$*" >&2; }

say "Dance Escape bootstrap"
echo "  target : $TARGET"
echo "  port   : $PORT"
echo "  repo   : $REPO"
echo

# Pre-flight checks — fail fast si manque quelque chose.
command -v git  >/dev/null 2>&1 || { err "git introuvable dans le PATH"; exit 1; }
command -v node >/dev/null 2>&1 || { err "node introuvable dans le PATH (>=18)"; exit 1; }
command -v npm  >/dev/null 2>&1 || { err "npm introuvable dans le PATH"; exit 1; }
NODE_MAJOR="$(node -p 'parseInt(process.versions.node, 10)')"
if [ "$NODE_MAJOR" -lt 18 ]; then
  err "node >=18 requis (trouvé $(node -v))"
  exit 1
fi

if [ -e "$TARGET" ]; then
  err "$TARGET existe déjà. Choisis un autre TARGET ou supprime-le d'abord."
  exit 1
fi

say "Clone $REPO → $TARGET"
git clone --depth=1 "$REPO" "$TARGET"

cd "$TARGET"

say "Install des dépendances (npm install --omit=dev)"
npm install --omit=dev --no-audit --no-fund --silent

ok "Instance prête dans $TARGET"
echo
echo "Étapes suivantes :"
echo "  cd $TARGET"
echo "  PORT=$PORT node server.js"
echo
echo "Puis dans le navigateur :"
echo "  Kiosk → http://localhost:$PORT/"
echo "  Admin → http://localhost:$PORT/justmarried/"
echo
echo "Pour cloner les settings d'une autre instance :"
echo "  Réglages → bouton ⤒ « Restaurer un snapshot » (top-right)"

if [ "$START" = "1" ]; then
  echo
  say "Lancement du serveur (START=1)"
  exec env PORT="$PORT" node server.js
fi
