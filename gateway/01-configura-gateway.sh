#!/usr/bin/env bash
# =============================================================================
# 01-configura-gateway.sh  --  rodar como root na VM gw, de dentro deste diretorio
#
# O QUE FAZ
#   Transforma a gw no roteador da rede: define as duas interfaces (WAN e LAN),
#   liga o encaminhamento de pacotes e instala a regra de NAT.
#
# POR QUE E O PRIMEIRO DOS SETE
#   Sem endereco, sem nome e sem rota, nenhum servico da app seria alcancavel.
#   A gw precisa estar de pe antes da app, e a app antes da cli.
# =============================================================================
set -euo pipefail
# -e            aborta no primeiro comando que falhar
# -u            aborta se uma variavel nao definida for usada
# -o pipefail   um erro no meio de um pipe nao passa despercebido
# Em script de configuracao isso importa: parar e melhor do que seguir
# com o servico meio configurado.

apt-get update
apt-get install -y nftables

# install em vez de cp: define dono e permissao do destino na mesma operacao.
install -m 644 interfaces      /etc/network/interfaces       # WAN em DHCP, LAN fixa
install -m 644 99-cardeal.conf /etc/sysctl.d/99-cardeal.conf # liga o ip_forward
install -m 755 nftables.conf   /etc/nftables.conf            # regra de masquerade

sysctl --system                  # aplica o ip_forward sem reiniciar a VM
systemctl enable --now nftables  # carrega as regras agora e tambem a cada boot

# As duas linhas abaixo sao a conferencia: provam que roteamento e NAT ficaram ativos.
echo "ip_forward = $(cat /proc/sys/net/ipv4/ip_forward)"
nft list ruleset | grep masquerade
echo "AVISO: reinicie a rede com 'systemctl restart networking' ou reinicie a VM."
