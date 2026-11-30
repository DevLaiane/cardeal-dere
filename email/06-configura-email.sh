#!/usr/bin/env bash
# 06-configura-email.sh - rodar como root na VM app, de dentro deste diretorio
# Instala Postfix (SMTP) e Dovecot (IMAP) para o dominio cardeal.local.
set -euo pipefail

debconf-set-selections <<'DEBCONF'
postfix postfix/main_mailer_type select Internet Site
postfix postfix/mailname string cardeal.local
DEBCONF

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y postfix swaks dovecot-imapd dovecot-pop3d

install -m 644 main.cf /etc/postfix/main.cf
install -m 644 dovecot-99-cardeal.conf /etc/dovecot/conf.d/99-cardeal.conf

postfix check
systemctl restart postfix
systemctl restart dovecot
systemctl is-active postfix dovecot
