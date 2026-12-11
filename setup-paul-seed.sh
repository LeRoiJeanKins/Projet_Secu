#!/usr/bin/env bash
# ============================================================
#  Prepare le seed des comptes Juice Shop pour y inclure
#  le compte "Paul Michel" (identifiants devinables via SocialBox).
#
#  A lancer UNE SEULE FOIS, avant le premier "docker compose up".
#  Prerequis : l'image bkimminich/juice-shop:v20.3.0 doit etre tiree
#  (docker compose pull).
#
#  Resultat : juice-shop-data/users.yml = comptes par defaut + Paul.
#  Ce fichier fait ensuite partie du projet : le compte est "deja la"
#  sur toute VM qui recoit le dossier, recree a chaque demarrage.
# ============================================================
set -euo pipefail

IMAGE="bkimminich/juice-shop:v20.3.0"
DIR="$(cd "$(dirname "$0")" && pwd)"
DEST="$DIR/juice-shop-data/users.yml"

mkdir -p "$DIR/juice-shop-data"

echo "[*] Extraction du fichier d'utilisateurs d'origine depuis l'image..."
cid="$(docker create "$IMAGE")"
docker cp "$cid:/juice-shop/data/static/users.yml" "$DEST"
docker rm "$cid" >/dev/null

if grep -q 'paul.michel@juice-sh.op' "$DEST"; then
  echo "[=] Paul est deja present dans $DEST, rien a faire."
  exit 0
fi

echo "[*] Ajout du compte Paul Michel..."
cat >> "$DEST" <<'YAML'

- username: 'Paul Michel'
  email: 'paul.michel@juice-sh.op'
  password: 'Caramel1998'
  role: 'customer'
  lastLoginIp: '0.0.0.0'
  profileImage: 'assets/public/images/uploads/default.svg'
  securityQuestion:
    id: 7
    answer: 'Caramel'
YAML

echo "[+] Termine. Compte seede : paul.michel@juice-sh.op / Caramel1998"
echo "    Lance maintenant :  docker compose up -d"
