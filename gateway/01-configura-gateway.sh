#!/usr/bin/env bash
# 01-configura-gateway.sh - rodar como root na VM gw, de dentro deste diretorio
# Configura as interfaces WAN/LAN, o encaminhamento de pacotes e o NAT.
set -euo pipefail

apt-get update
apt-get install -y nftables

install -m 644 interfaces      /etc/network/interfaces
install -m 644 99-cardeal.conf /etc/sysctl.d/99-cardeal.conf
install -m 755 nftables.conf   /etc/nftables.conf

sysctl --system
systemctl enable --now nftables

echo "ip_forward = $(cat /proc/sys/net/ipv4/ip_forward)"
nft list ruleset | grep masquerade
echo "AVISO: reinicie a rede com 'systemctl restart networking' ou reinicie a VM."
