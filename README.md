# Infraestrutura de rede — Cardeal Ltda

Projeto da disciplina de Redes de Computadores (UFPel). Implementa a rede
interna da empresa ficticia Cardeal Ltda em tres maquinas virtuais Debian 13
sobre VirtualBox.

## Topologia

Segmento unico 192.168.10.0/24, em Rede Interna do VirtualBox chamada `cardeal`.
Diagrama em `topologia/topologia.png`.

| VM | Papel | Enderecamento |
| --- | --- | --- |
| `gw` | Gateway, NAT, DHCP, DNS | WAN: NAT do VirtualBox · LAN: 192.168.10.1/24 |
| `app` | Web, SMB, e-mail | 192.168.10.10/24 estatico |
| `cli` | Estacao e ponto de captura | DHCP, faixa .100 a .200 |

## Ordem de execucao

Cada script roda como root, de dentro do proprio diretorio, na VM indicada.

| Ordem | Script | VM |
| --- | --- | --- |
| 1 | `gateway/01-configura-gateway.sh` | gw |
| 2 | `dhcp/02-configura-dhcp.sh` | gw |
| 3 | `dns/03-configura-dns.sh` | gw |
| 4 | `web/04-configura-web.sh` | app |
| 5 | `smb/05-configura-smb.sh` | app |
| 6 | `email/06-configura-email.sh` | app |
| 7 | `cliente/07-configura-cliente.sh` | cli |

A ordem importa: DNS e DHCP precisam estar no ar antes dos servicos da `app`,
que dependem de resolucao de nomes e de rota para a internet.

## Validacao

`testes/testes-cli.txt` traz a bateria de testes executada a partir da `cli`,
cobrindo os quatro servicos exigidos pelo enunciado.
`testes/testes-pos-reboot.txt` repete a bateria apos reiniciar as tres VMs,
comprovando que a configuracao e persistente.

## Capturas

Quatro arquivos em `wireshark/`, gravados com `dumpcap`:

| Arquivo | Conteudo |
| --- | --- |
| `dhcp.pcapng` | Release, Discover, Offer, Request e ACK |
| `dns.pcapng` | Consultas e respostas para www e mail |
| `http.pcapng` | Handshake TCP, GET e 200 OK |
| `email.pcapng` | Dialogo SMTP completo |
