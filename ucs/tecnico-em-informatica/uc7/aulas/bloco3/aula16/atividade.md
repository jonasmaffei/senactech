# Atividade - Aula 16: Instalação e configuração inicial do Ubuntu Server

**Entrega:** Checklist de instalação do Ubuntu (APP01 e DB01) com particionamento, rede, SSH e evidências.  
**Formato:** individual ou em dupla, conforme orientação do docente  
**Peso sugerido:** atividade do bloco

---

## Objetivo

Instalar o Ubuntu Server sem interface gráfica nas VMs APP01 e DB01, particionar o disco e configurar rede, SSH e atualizações.

## Contexto

A NexaTech vai usar um servidor Linux de baixo custo para DNS, web e banco de dados; a instalação precisa nascer documentada e segura.

## Dor e solução

**Dor:** A NexaTech vai usar um servidor Linux de baixo custo para DNS, web e banco de dados.  
**Impacto:** Uma instalação sem documentação e sem rede configurada compromete todos os serviços.  
**Exemplo de solução:** Instalar o Ubuntu Server sem interface gráfica, com particionamento, IP fixo, SSH e atualizações.  
**Prioridade:** Importante

## O que deve ser entregue

Checklist de instalação do Ubuntu (APP01 e DB01) com particionamento, rede, SSH e evidências.

## Etapas

1. Criar as VMs com 1 vCPU, 1024 MB de RAM e dois adaptadores (NAT e rede interna), com o **cabo conectado** no Adaptador 1
2. Instalar o **APP01** com **Use an entire disk** e **LVM desmarcado** (ESP + raiz ext4, sem `/home` separado)
3. Instalar o **DB01** com **Custom storage layout**: ESP automática, swap 1 GB, `/` 8 GB e `/home` com o restante
4. Criar o usuário `suporte` com `sudo` e a senha `Senha@2026` nas duas VMs
5. Configurar IP estático 192.168.10.20 no APP01 e 192.168.10.30 no DB01, com hostname, confirmando antes que o arquivo do Netplan foi criado
6. Instalar SSH, atualizar o sistema e configurar o ufw

## Evidências esperadas

- Documento ou planilha com as decisões e justificativas.
- Print dos adaptadores de rede, com **NAT + Cabo conectado**.
- Print de `ls -l /etc/netplan/` antes de editar o arquivo.
- Capturas de tela ou saídas de comando que comprovem a execução.
- Registro das dificuldades encontradas e como foram resolvidas.

## Para refletir

Por que separar /home e usar ext4 pode facilitar a operação do servidor?

---

> Consulte o [guia da aula](README.md) e o [plano de aulas](../../../docs/04_plano-de-aulas.md).
