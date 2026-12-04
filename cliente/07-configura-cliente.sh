#!/usr/bin/env bash
# =============================================================================
# 07-configura-cliente.sh  --  rodar como root na VM cli, de dentro deste diretorio
#
# O QUE FAZ
#   Instala as ferramentas de teste e deixa a estacao recebendo todos os
#   parametros de rede via DHCP.
#
# E O ULTIMO DOS SETE
#   A cli nao executa nenhum servidor. Ela representa o computador de um
#   funcionario e foi o ponto de observacao de todas as capturas, de modo
#   que o trafego registrado e exatamente o que uma maquina comum da
#   empresa veria.
# =============================================================================
set -euo pipefail

apt-get update
# smbclient: testar o compartilhamento        swaks: testar o envio de e-mail
# wireshark-common: traz o dumpcap            tcpdump: captura alternativa
# dnsutils: traz o dig                        curl: testar HTTP
apt-get install -y smbclient swaks wireshark-common tcpdump dnsutils curl

install -m 644 interfaces /etc/network/interfaces

echo "AVISO: reinicie a VM para a interface subir em DHCP."
