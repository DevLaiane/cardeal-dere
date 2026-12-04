#!/usr/bin/env bash
# =============================================================================
# 06-configura-email.sh  --  rodar como root na VM app, de dentro deste diretorio
#
# O QUE FAZ
#   Instala o Postfix (SMTP) e o Dovecot (IMAP) para o dominio cardeal.local.
#
# SAO DOIS PROGRAMAS PORQUE SAO DOIS PAPEIS
#   O SMTP e o carteiro: leva a mensagem de quem envia ate a caixa de quem
#   recebe. O IMAP e a chave da caixa: deixa o destinatario ler o que chegou.
#
# POR QUE DEPOIS DO 05
#   As caixas postais sao as pastas pessoais dos usuarios criados la.
# =============================================================================
set -euo pipefail

# O Postfix faz perguntas durante a instalacao. Respondemos antes, para o
# script rodar sozinho do inicio ao fim.
debconf-set-selections <<'DEBCONF'
postfix postfix/main_mailer_type select Internet Site
postfix postfix/mailname string cardeal.local
DEBCONF

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y postfix swaks dovecot-imapd dovecot-pop3d
# swaks e o cliente de linha de comando usado nos testes de envio.

install -m 644 main.cf /etc/postfix/main.cf
install -m 644 dovecot-99-cardeal.conf /etc/dovecot/conf.d/99-cardeal.conf

postfix check     # valida a configuracao antes de reiniciar
systemctl restart postfix
systemctl restart dovecot
systemctl is-active postfix dovecot   # conferencia
