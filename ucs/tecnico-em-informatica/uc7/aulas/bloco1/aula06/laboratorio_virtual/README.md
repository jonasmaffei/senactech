# Laboratório VirtualBox - Aula 06: Laboratório de servidores - dimensionamento e criação das VMs

**Ambiente:** VirtualBox (criação manual das VMs)  
**Base comum:** [`laboratorio_virtual/`](../../../../laboratorio_virtual/README.md)  
**Entrega da aula:** Ficha das VMs DC01, APP01 e DB01 (CPU, memória, disco e redes) com prints do VirtualBox e teste de conectividade.

---

## Objetivo

Criar e dimensionar as VMs DC01, APP01 e DB01 no VirtualBox, preparando a base para a instalação dos serviços.

## VMs desta aula

DC01, APP01 e DB01 (as VMs clientes CLI01/CLI02 foram criadas na Aula 01 e a FS01 na Aula 02). Mantenha o snapshot da aula anterior.

> A instalação dos sistemas operacionais será feita nas Aulas 08 (Windows Server) e 20 (Ubuntu Server). Nesta aula, a VM deve estar criada, dimensionada, conectada e documentada.

## Antes de começar

1. Abra o VirtualBox e confirme que as VMs da UC estão desligadas ou com snapshot.
2. Verifique se a rede interna `intnet` existe e está ligada à VM correta.
3. Registre o estado atual antes de alterar qualquer configuração.


## Roteiro

1. Criar as VMs DC01, APP01 e DB01
2. Destinar 1 vCPU e a memória padrão: 2 GB para Windows e 1024 MB para Linux
3. Criar os discos virtuais: 40 GB para as VMs Windows e 12 GB para APP01/DB01
4. Adicionar adaptador NAT e adaptador de rede interna `intnet` em cada VM
5. Iniciar as VMs, testar a rede e tirar o snapshot baseline
6. Documentar nome, papel, vCPU, RAM, disco e redes de cada VM

## Testes e evidências

- Registre prints ou saídas de comando de cada etapa.
- Anote as decisões de configuração e os valores usados (IPs, nomes, escopos, permissões).
- Teste o serviço de um cliente ou de outra VM sempre que possível.
- Atualize o documento do projeto integrador com o que foi feito.

## Comandos úteis

```powershell
VBoxManage list vms
VBoxManage list runningvms
VBoxManage snapshot "NOME_DA_VM" take "baseline-aula06"
VBoxManage snapshot "NOME_DA_VM" restore "baseline-aula06"
```


## Observações

- Mantenha o snapshot da aula anterior antes de iniciar novas configurações.
- A rede interna não dá acesso à internet por si só; para isso use NAT/bridge ou o pfSense.


## Relação com o projeto

Cria a plataforma que hospedará todos os servidores da NexaTech.

**O que fica em aberto:** Definir quantas VMs o host suporta e como a rede interna será montada.

---

> Consulte também o [guia da aula](../README.md), a [apresentação](../apresentacao_aula06.html) e a [atividade](../atividade.md).
