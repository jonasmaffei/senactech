# Laboratório VirtualBox - Aula 17: Redes e configuração de redes no Linux

**Ambiente:** VirtualBox (VMs criadas manualmente)
**Base comum:** [`laboratorio_virtual/`](../../../../laboratorio_virtual/README.md)
**Entrega da aula:** Relatório de diagnóstico e configuração de rede do APP01 e do DB01.

---

## Objetivo

Recuperar a rede do Ubuntu Server depois de uma instalação em que o Adaptador 1 (NAT) ficou com o cabo desconectado, criar o arquivo do Netplan e validar DHCP, IP fixo, rota padrão e DNS.

> **Cenário desta aula:** durante a instalação da Aula 16, o **Adaptador 1 (NAT)** estava com o **cabo desconectado**. O instalador não recebeu configuração por DHCP e o arquivo `/etc/netplan/50-cloud-init.yaml` **não foi criado**. A VM liga, mas fica sem IP utilizável, sem internet e sem acesso à rede interna.

## VMs desta aula

| VM | Sistema | RAM | vCPU | Disco |
| :--- | :--- | :---: | :---: | :---: |
| APP01 | Ubuntu Server 24.04 | 1024 MB | 1 | 12 GB |
| DB01 | Ubuntu Server 24.04 | 1024 MB | 1 | 12 GB |

### Endereçamento

| VM | Adaptador 1 (NAT) | Adaptador 2 (`intnet`) | Hostname |
| :--- | :--- | :--- | :--- |
| APP01 | DHCP | `192.168.10.20/24` | `app01` |
| DB01 | DHCP | `192.168.10.30/24` | `db01` |

O gateway da rede interna será `192.168.10.1` quando o FW01 existir. Nesta aula, a rota padrão deve continuar vindo do NAT.

---

## Antes de começar

1. Desligue a VM de forma limpa, se possível.
2. Confira no host se o VirtualBox está instalado:

   ```powershell
   VBoxManage --version
   ```

3. Tire um snapshot do estado atual. Mesmo com a rede quebrada, ele serve de referência:

   ```powershell
   VBoxManage snapshot "APP01" take "antes-aula17-rede"
   ```

4. Tenha em mãos o nome exato das interfaces que aparecerem na VM. Neste roteiro usamos `enp0s3` (NAT) e `enp0s8` (`intnet`), mas os nomes podem variar.

---

## 1. Conferir os adaptadores e o cabo no VirtualBox

### 1.1 Pela interface gráfica

1. Selecione a VM `APP01` e abra **Configurações → Rede**.
2. **Adaptador 1:**
   - **Habilitar placa de rede:** marcado;
   - **Conectado a:** `NAT`;
   - **Cabo conectado:** **marcado**.
3. **Adaptador 2:**
   - **Habilitar placa de rede:** marcado;
   - **Conectado a:** `Rede Interna`;
   - **Nome:** `intnet`;
   - **Cabo conectado:** **marcado**.
4. Clique em **OK**.

> Se a VM já estiver ligada, use **Dispositivos → Rede → Conectar adaptador de rede** ou o menu equivalente para reconectar o cabo do Adaptador 1.

### 1.2 Pelo terminal do host

Com a VM desligada:

```powershell
VBoxManage modifyvm "APP01" --nic1 nat --cableconnected1 on
VBoxManage modifyvm "APP01" --nic2 intnet --intnet2 intnet --cableconnected2 on
VBoxManage showvminfo "APP01" | Select-String "NIC 1|NIC 2"
```

Com a VM ligada, o equivalente para reconectar o cabo é:

```powershell
VBoxManage controlvm "APP01" setlinkstate1 on
```

> O comando `modifyvm` só funciona com a VM desligada. O `controlvm` atua na VM em execução.

---

## 2. Coletar o estado atual antes de alterar

Ligue o APP01 e faça login com `suporte` / `Senha@2026`. No console da VM, execute:

```bash
ip -br link
ip -br address
ip route
ls -l /etc/netplan/
resolvectl status
```

O que observar:

| Sintoma | Significado |
| :--- | :--- |
| `enp0s3` com `NO-CARRIER` ou sem endereço | O cabo do NAT pode estar desconectado. |
| `enp0s8` sem endereço | A rede interna ainda não foi configurada. |
| `ls /etc/netplan/` vazio ou sem arquivo `.yaml` | O instalador não criou a configuração de rede. |
| `ip route` sem `default via 10.0.2.2` | Não há rota para a internet pela NAT. |
| `resolvectl status` sem servidor DNS | O DHCP não entregou DNS ou o `systemd-resolved` não recebeu configuração. |

Salve as saídas. Elas serão o **antes** do relatório.

> Se o comando `ip` não existir, instale o pacote `iproute2` pelo console. Se a VM não tiver internet nem ISO, use o snapshot da aula anterior e repita a configuração.

---

## 3. Descobrir o nome correto das interfaces

Execute:

```bash
ip -br link
```

Exemplo de saída:

```text
lo               UNKNOWN        00:00:00:00:00:00 <LOOPBACK,UP,LOWER_UP>
enp0s3           UP             08:00:27:12:34:56 <BROADCAST,MULTICAST,UP,LOWER_UP>
enp0s8           UP             08:00:27:65:43:21 <BROADCAST,MULTICAST,UP,LOWER_UP>
```

- `enp0s3` normalmente é o **Adaptador 1 (NAT)**.
- `enp0s8` normalmente é o **Adaptador 2 (`intnet`)**.

Confirme qual interface recebe tráfego de cada adaptador. Se os nomes forem diferentes, use os nomes reais no arquivo do Netplan.

---

## 4. Criar ou corrigir o arquivo do Netplan

### 4.1 Fazer backup, se o arquivo existir

```bash
sudo ls -l /etc/netplan/
```

Se existir um arquivo, por exemplo `50-cloud-init.yaml` ou `00-installer-config.yaml`, faça backup:

```bash
sudo cp /etc/netplan/50-cloud-init.yaml /etc/netplan/50-cloud-init.yaml.bak
```

Se o diretório estiver vazio, o arquivo será criado do zero.

### 4.2 Criar o arquivo do APP01

```bash
sudo install -m 600 /dev/null /etc/netplan/50-cloud-init.yaml
sudo nano /etc/netplan/50-cloud-init.yaml
```

Conteúdo para o **APP01**:

```yaml
network:
  version: 2
  renderer: networkd
  ethernets:
    enp0s3:
      dhcp4: true
    enp0s8:
      dhcp4: false
      addresses:
        - 192.168.10.20/24
      nameservers:
        addresses: [192.168.10.2, 1.1.1.1]
```

Regras importantes:

- Use **2 espaços** por nível. Nunca use TAB.
- `enp0s3` mantém `dhcp4: true` para receber IP, rota e DNS do NAT.
- `enp0s8` recebe o IP fixo `192.168.10.20/24`.
- **Não** declare `routes: via: 192.168.10.1` enquanto o FW01 não existir. Duas rotas padrão podem deixar a VM sem internet.
- O arquivo deve pertencer ao root e ter permissão `600`.

### 4.3 Aplicar com segurança

```bash
sudo netplan generate
sudo netplan try
```

O `netplan try` aplica a configuração por tempo limitado e pergunta se ela deve ser mantida. Se você perder o acesso, ele reverte sozinho.

Se estiver tudo certo:

```bash
sudo netplan apply
```

### 4.4 Validar endereço, rota e DNS

```bash
ip -br address
ip route
resolvectl status
networkctl status
```

Resultado esperado:

| Item | Resultado esperado |
| :--- | :--- |
| `enp0s3` | Endereço DHCP, normalmente `10.0.2.15/24` |
| `enp0s8` | `192.168.10.20/24` |
| Rota padrão | `default via 10.0.2.2 dev enp0s3` |
| DNS | Servidores fornecidos pelo DHCP ou `192.168.10.2` e `1.1.1.1` |
| `networkctl status` | Interfaces `routable` ou `degraded` sem erro de configuração |

> Se a configuração anterior tiver sido aplicada com outro renderer, confira `systemctl status systemd-networkd` e `nmcli device status`. No Ubuntu Server padrão, o renderer é o `networkd`.

---

## 5. Testar a conectividade em camadas

### 5.1 Testar o link e a rede local

```bash
ping -c 3 10.0.2.2
ping -c 3 192.168.10.30
```

- `10.0.2.2` é o gateway do NAT do VirtualBox.
- `192.168.10.30` é o DB01. Se ele estiver desligado, o teste pode falhar; registre isso.

### 5.2 Testar a saída para a internet

```bash
ping -c 3 1.1.1.1
```

Se o ping para `1.1.1.1` funcionar, a rota e o NAT estão corretos.

### 5.3 Testar a resolução de nomes

```bash
getent hosts archive.ubuntu.com
dig +short archive.ubuntu.com
ping -c 3 archive.ubuntu.com
```

Se o IP responde, mas o nome não resolve, o problema é **DNS**, não rota.

### 5.4 Testar portas e serviços

```bash
ss -tulpn
```

Use `ss` para confirmar se o SSH e outros serviços estão escutando. Nesta aula o foco é a rede; o endurecimento do SSH fica para a Aula 19.

---

## 6. Repetir no DB01

Ligue o DB01 e repita as seções 1 a 5, alterando apenas o endereço da rede interna:

```yaml
network:
  version: 2
  renderer: networkd
  ethernets:
    enp0s3:
      dhcp4: true
    enp0s8:
      dhcp4: false
      addresses:
        - 192.168.10.30/24
      nameservers:
        addresses: [192.168.10.2, 1.1.1.1]
```

Aplique e valide:

```bash
sudo chmod 600 /etc/netplan/50-cloud-init.yaml
sudo netplan generate
sudo netplan try
sudo netplan apply
ip -br address
ip route
ping -c 3 10.0.2.2
ping -c 3 192.168.10.20
```

> Só mantenha APP01 e DB01 ligados ao mesmo tempo se o host tiver memória suficiente. Se necessário, configure uma VM por vez.

---

## 7. Persistência e reinício

Confirme que a configuração sobrevive a um reinício:

```bash
sudo reboot
```

Depois do boot, execute novamente:

```bash
ip -br address
ip route
resolvectl status
```

As interfaces devem voltar com os mesmos endereços. Se algo se perder, o arquivo do Netplan pode não estar no diretório correto, pode ter permissão inadequada ou pode conter erro de YAML.

---

## 8. Problemas comuns

| Problema | Causa provável | Solução |
| :--- | :--- | :--- |
| `enp0s3` sem endereço e `NO-CARRIER` | Cabo do Adaptador 1 desconectado | Marcar **Cabo conectado** ou rodar `VBoxManage controlvm "APP01" setlinkstate1 on` |
| `/etc/netplan/` vazio | Instalação sem rede e sem DHCP | Criar `50-cloud-init.yaml` manualmente |
| `netplan apply` falha | Indentação com TAB, nome de interface errado ou YAML inválido | Dois espaços por nível; conferir `ip -br link`; rodar `sudo netplan --debug apply` |
| Sem internet, mas `enp0s8` tem IP | Rota padrão ausente ou apontando para a rede interna | Conferir `ip route`; deixar o DHCP do NAT fornecer a rota padrão |
| Duas rotas padrão | Rota declarada no `enp0s8` antes do FW01 existir | Remover a rota da rede interna e reaplicar |
| IP responde, nome não resolve | DNS ausente ou incorreto | Conferir `resolvectl status` e `nameservers` |
| `intnet` não comunica | Nome da rede interna diferente entre as VMs | Usar exatamente `intnet` em todas |
| SSH não responde | Serviço parado ou `ufw` bloqueando | `systemctl status ssh` e `ufw allow OpenSSH` |
| Configuração volta ao estado antigo | Arquivo com outro nome/renderer ou cloud-init reaplicando | Conferir todos os arquivos em `/etc/netplan/` e o renderer ativo |

---

## 9. Evidências da aula

Registre no relatório:

- Print dos dois adaptadores no VirtualBox, com **NAT + cabo conectado** e **Rede Interna `intnet`**.
- Saída de `ip -br link` e `ip -br address` **antes** da correção.
- Saída de `ls -l /etc/netplan/` mostrando que o arquivo não existia.
- Conteúdo final de `/etc/netplan/50-cloud-init.yaml` do APP01 e do DB01.
- Saída de `netplan try`, `netplan apply` e `networkctl status`.
- Saída de `ip route` com a rota padrão pelo NAT.
- Resultado de `ping 10.0.2.2`, `ping 1.1.1.1`, `getent hosts` e `dig`.
- Teste de comunicação entre APP01 e DB01.
- Saída após reinício, comprovando a persistência.
- Tabela de antes e depois no relatório.

---

## 10. Relação com o projeto

Esta aula recupera a rede da Aula 16 e entrega o APP01 e o DB01 prontos para receber SSH, DHCP, DNS e serviços web. A configuração documentada também evita que o mesmo problema de cabo desconectado se repita nas próximas etapas.

**O que fica em aberto:** separar contas, grupos e permissões no servidor.

**Impacto de negócio:** uma rede validada e documentada diminui o tempo de diagnóstico e evita indisponibilidade de serviços.

---

> Consulte também o [guia da aula](../README.md), a [apresentação](../apresentacao_aula17.html) e a [atividade](../atividade.md).
