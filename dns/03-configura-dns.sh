#!/usr/bin/env bash
# 03-configura-dns.sh - rodar como root na VM gw, de dentro deste diretorio
# Instala o BIND9 como autoritativo para cardeal.local e recursivo para o resto.
set -euo pipefail

apt-get update
apt-get install -y bind9 bind9-utils bind9-dnsutils

install -m 644 named.conf.options /etc/bind/named.conf.options
install -m 644 named.conf.local   /etc/bind/named.conf.local
install -m 644 db.cardeal.local   /etc/bind/db.cardeal.local
install -m 644 db.192.168.10      /etc/bind/db.192.168.10

named-checkconf
named-checkzone cardeal.local /etc/bind/db.cardeal.local
named-checkzone 10.168.192.in-addr.arpa /etc/bind/db.192.168.10

systemctl restart named
systemctl is-active named
