#!/usr/bin/env bash
# =============================================================================
# 04-configura-web.sh  --  rodar como root na VM app, de dentro deste diretorio
#
# O QUE FAZ
#   Instala o Nginx e publica a pagina interna, acessivel por www.cardeal.local.
#
# POR QUE Nginx E NAO Apache
#   O enunciado deixa a escolha a criterio do projeto. Para um unico site a
#   configuracao do Nginx e mais enxuta.
# =============================================================================
set -euo pipefail

apt-get update
apt-get install -y nginx

mkdir -p /var/www/cardeal
install -m 644 cardeal    /etc/nginx/sites-available/cardeal
install -m 644 index.html /var/www/cardeal/index.html

# No Nginx, sites-available guarda as configuracoes e sites-enabled guarda
# links para as que estao ativas. Habilitar e criar o link.
ln -sf /etc/nginx/sites-available/cardeal /etc/nginx/sites-enabled/cardeal
rm -f /etc/nginx/sites-enabled/default   # tira o site padrao, que responderia no lugar

nginx -t              # valida a sintaxe antes de aplicar
systemctl reload nginx # reload, nao restart: nao derruba conexoes abertas
curl -sI http://www.cardeal.local | head -1   # conferencia: deve dar 200 OK
