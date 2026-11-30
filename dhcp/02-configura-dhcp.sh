#!/usr/bin/env bash
# 02-configura-dhcp.sh - rodar como root na VM gw, de dentro deste diretorio
# Instala e configura o servidor DHCP para a faixa 192.168.10.100-200.
set -euo pipefail

apt-get update
apt-get install -y isc-dhcp-server

install -m 644 isc-dhcp-server /etc/default/isc-dhcp-server
install -m 644 dhcpd.conf      /etc/dhcp/dhcpd.conf

dhcpd -t -cf /etc/dhcp/dhcpd.conf
systemctl enable isc-dhcp-server
systemctl restart isc-dhcp-server
systemctl is-active isc-dhcp-server
