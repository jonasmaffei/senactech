# Aula 16 - Instalação e configuração inicial do Ubuntu Server

**Data sugerida:** 07/12/2026 (segunda-feira)
**Bloco:** 3 - Linux Server e Segurança
**Carga:** 3 horas

---

## Objetivo

Instalar o Ubuntu Server sem interface gráfica nas VMs APP01 e DB01, particionar o disco e configurar rede, SSH e atualizações.

---

## Situação de aprendizagem

A NexaTech vai usar um servidor Linux de baixo custo para DNS, web e banco de dados; a instalação precisa nascer documentada e segura.

## Dor da NexaTech e solução

| Dor | Impacto | Exemplo de solução | Prioridade |
| :--- | :--- | :--- | :--- |
| A NexaTech vai usar um servidor Linux de baixo custo para DNS, web e banco de dados. | Uma instalação sem documentação e sem rede configurada compromete todos os serviços. | Instalar o Ubuntu Server sem interface gráfica, com particionamento, IP fixo, SSH e atualizações. | Importante |

---

## Conteúdo

| Item | O que é |
| :--- | :--- |
| [`atividade.md`](atividade.md) | Entrega da aula: Checklist de instalação do Ubuntu (APP01 e DB01) com particionamento, rede, SSH e evidências. |
| [`apresentacao_aula16.html`](apresentacao_aula16.html) | Slides de conceito (abra no navegador) |
| [`laboratorio_virtual/`](laboratorio_virtual/README.md) | Roteiro prático com VirtualBox |
| `scripts/` | Automação e apoio (a produzir, quando necessário) |

### Tópicos

| Tópico |
| :--- |
| Ubuntu Server 24.04 LTS sem ambiente gráfico |
| Particionamento guiado do APP01 (disco inteiro sem LVM) e manual do DB01 (EFI, /, /home e swap) |
| Usuários, root e sudo |
| Rede estática em /etc/netplan/50-cloud-init.yaml |
| Hostname, SSH e NTP |
| apt update/upgrade e firewall básico |

### Ferramentas

VirtualBox, ISO do Ubuntu, SSH e ufw

---

## Prática em laboratório

Instalação do Ubuntu Server nas VMs APP01 e DB01.

1. Criar as VMs com 1 vCPU, 1024 MB de RAM e dois adaptadores (NAT e rede interna)
2. Instalar o **APP01** com **Use an entire disk** e **LVM desmarcado** (ESP + raiz ext4, sem `/home` separado)
3. Instalar o **DB01** com **Custom storage layout**: ESP automática, swap 1 GB, `/` 8 GB e `/home` com o restante (detalhes no roteiro do laboratório)
4. Criar o usuário `suporte` com `sudo` e a senha `Senha@2026` nas duas VMs
5. Configurar IP estático 192.168.10.20 no APP01 e 192.168.10.30 no DB01, com hostname
6. Instalar SSH, atualizar o sistema e configurar o ufw

> Registre evidências: prints, saídas de comando, configurações e testes. Elas serão exigidas no projeto integrador.

---

## Atividade

- **Entrega:** Checklist de instalação do Ubuntu (APP01 e DB01) com particionamento, rede, SSH e evidências.
- **Enunciado:** [`atividade.md`](atividade.md)
- **Pergunta de reflexão:** Por que separar /home e usar ext4 pode facilitar a operação do servidor?

---

## Relação com o projeto

Entrega o servidor Linux base da NexaTech.

**O que fica em aberto:** Diagnosticar e configurar a rede do servidor Linux.

**Impacto de negócio:** Padroniza a instalação e reduz erros na operação do servidor Linux.


## Próxima aula

**Aula 17 - Redes e configuração de redes no Linux.** Diagnosticar a conectividade, criar o Netplan e configurar DHCP no NAT e IP fixo na rede interna.

---

> Voltar para o [índice do Bloco 3](../README.md).
