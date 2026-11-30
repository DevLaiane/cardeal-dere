#!/usr/bin/env bash
# 07-configura-cliente.sh - rodar como root na VM cli, de dentro deste diretorio
# Deixa a estacao recebendo todos os parametros de rede via DHCP.
set -euo pipefail

apt-get update
apt-get install -y smbclient swaks wireshark-common tcpdump dnsutils curl

install -m 644 interfaces /etc/network/interfaces

echo "AVISO: reinicie a VM para a interface subir em DHCP."
