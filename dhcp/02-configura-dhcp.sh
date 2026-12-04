#!/usr/bin/env bash
# =============================================================================
# 02-configura-dhcp.sh  --  rodar como root na VM gw, de dentro deste diretorio
#
# O QUE FAZ
#   Instala o servidor DHCP e o configura para distribuir a faixa
#   192.168.10.100 a .200, junto com mascara, gateway padrao e servidor DNS.
#
# POR QUE isc-dhcp-server E NAO Kea
#   Esta marcado como deprecated, mas continua empacotado no Debian 13 e e a
#   sintaxe de referencia na literatura da disciplina.
# =============================================================================
set -euo pipefail

apt-get update
apt-get install -y isc-dhcp-server

install -m 644 isc-dhcp-server /etc/default/isc-dhcp-server  # em qual interface escutar
install -m 644 dhcpd.conf      /etc/dhcp/dhcpd.conf          # faixa e opcoes

# Valida a sintaxe ANTES de reiniciar. Um erro no dhcpd.conf derruba o
# servico, e o -t pega isso enquanto o servidor antigo ainda esta de pe.
dhcpd -t -cf /etc/dhcp/dhcpd.conf

systemctl enable isc-dhcp-server    # volta a subir sozinho no boot
systemctl restart isc-dhcp-server
systemctl is-active isc-dhcp-server # conferencia
