# Laboratório VirtualBox - Aula 17: Administração e operação do Linux

**Ambiente:** VirtualBox (criação manual das VMs)  
**Base comum:** [`laboratorio_virtual/`](../../../../laboratorio_virtual/README.md)  
**Entrega da aula:** Runbook de operação do Linux Server.

---

## Objetivo

Operar serviços, processos, armazenamento, logs e agendamentos em um servidor Linux.

## VMs desta aula

| VM | Sistema | RAM | vCPU | Disco |
| :--- | :--- | :---: | :---: | :---: |
| APP01 | Ubuntu Server 24.04 | 1024 MB | 1 | 12 GB |

## Antes de começar

1. Abra o VirtualBox e confirme que as VMs da UC estão desligadas ou com snapshot.
2. Verifique se a rede interna `intnet` existe e está ligada à VM correta.
3. Registre o estado atual antes de alterar qualquer configuração.


## Roteiro

1. Configurar os repositórios e atualizar o sistema com APT
2. Criar um serviço systemd simples
3. Agendar rotinas com cron (backup, limpeza e relatório de disco)
4. Criar o equivalente de backup com systemd timer
5. Analisar logs e identificar um erro
6. Verificar uso de disco e permissões de arquivos
7. Registrar as rotinas e evidências no runbook

> O detalhamento dos comandos, os desafios de cron e o modelo de runbook estão na
> [atividade da aula](../atividade.md).

## Testes e evidências

- Registre prints ou saídas de comando de cada etapa.
- Anote as decisões de configuração e os valores usados (IPs, nomes, escopos, permissões).
- Teste o serviço de um cliente ou de outra VM sempre que possível.
- Atualize o documento do projeto integrador com o que foi feito.

## Comandos úteis

No host:

```powershell
VBoxManage list runningvms
VBoxManage snapshot "APP01" take "baseline-aula17"
```

No Ubuntu Server:

```bash
sudo apt update && sudo apt upgrade -y
systemctl list-units --failed
systemctl list-timers --all
sudo journalctl -b -p err --no-pager
df -h
sudo crontab -l
```


## Observações

- Mantenha o snapshot da aula anterior antes de iniciar novas configurações.
- A rede interna não dá acesso à internet por si só; para isso use NAT/bridge ou o pfSense.


## Relação com o projeto

Transforma a instalação da Aula 16 em operação repetível e auditável.

**O que fica em aberto:** Com a operação sob controle, é hora de publicar os serviços de rede no Linux.

---

> Consulte também o [guia da aula](../README.md), a [apresentação](../apresentacao_aula17.html) e a [atividade](../atividade.md).
