#!/usr/bin/env bash
# 04-configura-web.sh - rodar como root na VM app, de dentro deste diretorio
# Instala o Nginx e publica o site interno em www.cardeal.local.
set -euo pipefail

apt-get update
apt-get install -y nginx

mkdir -p /var/www/cardeal
install -m 644 cardeal    /etc/nginx/sites-available/cardeal
install -m 644 index.html /var/www/cardeal/index.html

ln -sf /etc/nginx/sites-available/cardeal /etc/nginx/sites-enabled/cardeal
rm -f /etc/nginx/sites-enabled/default

nginx -t
systemctl reload nginx
curl -sI http://www.cardeal.local | head -1
