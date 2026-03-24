#!/bin/bash
set -e

# Keepalived
echo "[INFO] Generation config Keepalived..."
envsubst < /etc/keepalived/keepalived.conf.tpl > /etc/keepalived/keepalived.conf
echo "[INFO] Demarrage Keepalived..."
keepalived --dont-fork --log-console &

# Lancer entrypoint original
exec /entrypoint.sh "$@"
