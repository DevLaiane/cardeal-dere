#!/usr/bin/env bash
# =============================================================================
# 05-configura-smb.sh  --  rodar como root na VM app, de dentro deste diretorio
#
# O QUE FAZ
#   Cria os usuarios da empresa e publica o compartilhamento SMB.
#
# OS USUARIOS CRIADOS AQUI SERVEM PARA DUAS COISAS
#   Para o Samba, por causa do "valid users = @cardeal" no smb.conf, e para
#   o correio, porque o Postfix entrega em ~/Maildir de cada usuario do
#   sistema. Por isso este script vem antes do 06.
# =============================================================================
set -euo pipefail

# Senha de laboratorio, declarada no topo em vez de embutida no meio do
# codigo. Em producao viria de um cofre de segredos ou de um diretorio LDAP;
# num trabalho de disciplina o importante e que seja explicita e auditavel.
SENHA="cardeal2026"
USUARIOS="laiane joao"

apt-get update
apt-get install -y samba smbclient

# -f: nao reclama se o grupo ja existir. E o grupo que o smb.conf usa
# para decidir quem acessa o compartilhamento.
groupadd -f cardeal

for u in $USUARIOS; do
    # Cria o usuario SO se ele ainda nao existir. E o que torna este script
    # idempotente: rodar de novo nao quebra nada e recria quem foi apagado.
    # O -m cria a pasta pessoal, que e tambem onde o Maildir vai nascer.
    id "$u" >/dev/null 2>&1 || useradd -m -s /bin/bash "$u"

    usermod -aG cardeal "$u"      # entra no grupo que o smb.conf autoriza
    echo "$u:$SENHA" | chpasswd   # senha do sistema (login e SSH)
done

# Pasta compartilhada. O 2 do 2770 e o bit setgid: arquivo criado dentro
# herda o grupo cardeal, em vez do grupo pessoal de quem criou.
mkdir -p /srv/samba/producao
chgrp -R cardeal /srv/samba/producao
chmod -R 2770 /srv/samba/producao

install -m 644 smb.conf /etc/samba/smb.conf

for u in $USUARIOS; do
    # O Samba tem base de senhas PROPRIA, separada da do sistema. Mesmo
    # usuario, mesma senha, dois lugares diferentes - e por isso que criar
    # um usuario para o compartilhamento tem este passo a mais.
    # -s le a senha da entrada padrao, para o script nao ficar interativo.
    printf '%s\n%s\n' "$SENHA" "$SENHA" | smbpasswd -a -s "$u"
    smbpasswd -e "$u"   # habilita a conta
done

testparm -s >/dev/null        # valida o smb.conf antes de reiniciar
systemctl restart smbd nmbd
systemctl is-active smbd      # conferencia
