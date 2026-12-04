#!/usr/bin/env bash
# =============================================================================
# 03-configura-dns.sh  --  rodar como root na VM gw, de dentro deste diretorio
#
# O QUE FAZ
#   Instala o BIND9 e o deixa autoritativo para cardeal.local e recursivo,
#   via forwarders, para todo o resto.
#
# POR QUE VEM DEPOIS DO DHCP
#   O endereco do servidor DNS e entregue aos clientes pela opcao
#   domain-name-servers do proprio DHCP. Faz sentido o DHCP existir antes.
# =============================================================================
set -euo pipefail

apt-get update
apt-get install -y bind9 bind9-utils bind9-dnsutils

install -m 644 named.conf.options /etc/bind/named.conf.options  # recursao e forwarders
install -m 644 named.conf.local   /etc/bind/named.conf.local    # declaracao das zonas
install -m 644 db.cardeal.local   /etc/bind/db.cardeal.local    # zona direta
install -m 644 db.192.168.10      /etc/bind/db.192.168.10       # zona reversa

# Validacao antes de reiniciar. named-checkconf le a configuracao e
# named-checkzone confere cada arquivo de zona - inclusive erros classicos
# como esquecer o ponto final no fim de um nome completo.
named-checkconf
named-checkzone cardeal.local /etc/bind/db.cardeal.local
named-checkzone 10.168.192.in-addr.arpa /etc/bind/db.192.168.10

systemctl restart named
systemctl is-active named
