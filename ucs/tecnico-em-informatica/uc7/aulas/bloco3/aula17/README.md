# Aula 17 - Redes e configuração de redes no Linux

**Data sugerida:** 09/12/2026 (quarta-feira)
**Bloco:** 3 - Linux Server e Segurança
**Carga:** 3 horas

---

## Objetivo

Diagnosticar a conectividade do Ubuntu Server e configurar as interfaces de rede com Netplan, usando DHCP no adaptador NAT e IP fixo na rede interna, com rotas e DNS validados.

---

## Situação de aprendizagem

A instalação da Aula 16 terminou sem rede no APP01: o **Adaptador 1 (NAT)** estava com o **cabo desconectado** no VirtualBox. Por isso o instalador não ativou o cliente DHCP e o arquivo do Netplan não foi criado. A equipe precisa recuperar a rede antes de publicar qualquer serviço.

## Dor da NexaTech e solução

| Dor | Impacto | Exemplo de solução | Prioridade |
| :--- | :--- | :--- | :--- |
| O servidor Linux foi instalado, mas está sem rede e sem arquivo de configuração do Netplan. | Sem rede não há atualizações, SSH, DNS, acesso aos clientes nem publicação de serviços. | Reconectar o cabo no VirtualBox, criar o arquivo do Netplan e validar DHCP, IP fixo, rota e DNS. | Essencial |

---

## Conteúdo

| Item | O que é |
| :--- | :--- |
| [`atividade.md`](atividade.md) | Entrega da aula: Relatório de diagnóstico e configuração de rede do APP01 e do DB01. |
| [`apresentacao_aula17.html`](apresentacao_aula17.html) | Slides de conceito (abra no navegador) |
| [`laboratorio_virtual/`](laboratorio_virtual/README.md) | Roteiro prático de recuperação e configuração da rede no VirtualBox |
| `scripts/` | Automação e apoio (a produzir, quando necessário) |

### Tópicos

| Tópico |
| :--- |
| Endereçamento IPv4: IP, máscara, CIDR, gateway e DNS |
| DHCP e IP fixo: quando usar cada um |
| Modos de rede do VirtualBox: NAT, Rede Interna e Bridge |
| Adaptadores, cabo conectado e nomes `intnet` |
| Interfaces previsíveis no Linux (`enp0s3`, `enp0s8`) |
| Netplan: estrutura YAML, `dhcp4`, `addresses`, `routes` e `nameservers` |
| Diagnóstico com `ip`, `networkctl`, `resolvectl`, `ss`, `ping` e `dig` |
| Rota padrão única, conflito de gateway e falhas de DNS |
| Persistência da configuração e validação após reinício |

### Ferramentas

VirtualBox, Netplan, systemd-networkd, systemd-resolved, iproute2, `dig` e `ping`

---

## Prática em laboratório

Recuperação da rede do APP01 e repetição no DB01.

1. Conferir no VirtualBox os dois adaptadores e o estado do cabo
2. Coletar o estado atual com `ip -br a`, `ip route` e `ls /etc/netplan/`
3. Identificar que o arquivo do Netplan não existe e criar `50-cloud-init.yaml`
4. Manter `dhcp4: true` no adaptador NAT e IP fixo `192.168.10.20/24` na rede interna
5. Aplicar com `netplan try` e `netplan apply` e conferir o endereço e a rota
6. Testar internet, DNS e comunicação com as outras VMs
7. Repetir no DB01 com `192.168.10.30/24`
8. Registrar o antes e o depois no relatório de rede

> Registre evidências: prints, saídas de comando, configurações e testes. Elas serão exigidas no projeto integrador.

---

## Atividade

- **Entrega:** Relatório de diagnóstico e configuração de rede do APP01 e do DB01.
- **Enunciado:** [`atividade.md`](atividade.md)
- **Pergunta de reflexão:** Por que uma VM pode estar ligada e mesmo assim não ter rede? Cite duas camadas diferentes envolvidas no problema.

---

## Relação com o projeto

Recupera a rede deixada pela instalação da Aula 16 e prepara o servidor para SSH, DHCP, DNS e servidor web.

**O que fica em aberto:** Com a rede estável, é preciso separar contas, grupos e permissões no servidor.

**Impacto de negócio:** Uma rede documentada e testada evita que serviços fiquem indisponíveis por causa de uma configuração ausente ou de um cabo desconectado.

---

## Próxima aula

**Aula 18 - Usuários, grupos e permissões no Linux.** Gerenciar usuários, grupos, permissões e sudo no Ubuntu Server.

---

> Voltar para o [índice do Bloco 3](../README.md).
