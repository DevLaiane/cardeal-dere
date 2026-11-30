#!/usr/bin/env bash
# 05-configura-smb.sh - rodar como root na VM app, de dentro deste diretorio
# Cria os usuarios da empresa e publica o compartilhamento SMB.
set -euo pipefail

SENHA="cardeal2026"   # senha de laboratorio; em producao viria de outro lugar
USUARIOS="laiane joao"

apt-get update
apt-get install -y samba smbclient

groupadd -f cardeal
for u in $USUARIOS; do
    id "$u" >/dev/null 2>&1 || useradd -m -s /bin/bash "$u"
    usermod -aG cardeal "$u"
    echo "$u:$SENHA" | chpasswd
done

mkdir -p /srv/samba/producao
chgrp -R cardeal /srv/samba/producao
chmod -R 2770 /srv/samba/producao

install -m 644 smb.conf /etc/samba/smb.conf

for u in $USUARIOS; do
    printf '%s\n%s\n' "$SENHA" "$SENHA" | smbpasswd -a -s "$u"
    smbpasswd -e "$u"
done

testparm -s >/dev/null
systemctl restart smbd nmbd
systemctl is-active smbd
