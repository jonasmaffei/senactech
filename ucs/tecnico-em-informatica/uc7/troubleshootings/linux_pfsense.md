# Troubleshooting - Linux Server e pfSense

## 1. Ubuntu sem rede

### Verificar

```bash
ip -br address
ip route
resolvectl status
```

### Causas comuns

| Sintoma | Causa | Correção |
| :--- | :--- | :--- |
| Interface sem IP | Netplan com erro ou adaptador errado | Corrigir YAML e `sudo netplan apply` |
| `netplan apply` falha | Indentação/espaços no YAML | Validar com `sudo netplan try` |
| Nome da interface diferente | `enp0s3`, `enp0s8`, `ens33` etc. | Conferir com `ip -br link` |
| Sem internet | Gateway ou NAT ausente | Conferir rota default e adaptador NAT |
| DNS não resolve | Nameserver errado | Usar `192.168.10.2` ou `1.1.1.1` |

### Exemplo de Netplan

```yaml
network:
  version: 2
  ethernets:
    enp0s3:
      dhcp4: false
      addresses: [192.168.10.20/24]
      routes:
        - to: default
          via: 192.168.10.1
      nameservers:
        addresses: [192.168.10.2, 1.1.1.1]
```

```bash
sudo netplan try
sudo netplan apply
```

---

## 2. SSH recusado

| Sintoma | Causa | Correção |
| :--- | :--- | :--- |
| `Connection refused` | Serviço SSH parado | `sudo systemctl status ssh` e iniciar |
| `Connection timed out` | Rede/IP errado ou firewall | Testar `ping` e `ufw status` |
| `Permission denied (publickey)` | Chave não instalada | Conferir `~/.ssh/authorized_keys` |
| `Permission denied (password)` | Senha desabilitada | Ajustar `PasswordAuthentication` |
| `root` não loga | `PermitRootLogin no` | Usar usuário comum e `sudo` |
| Chave não funciona | Permissão incorreta | `chmod 700 ~/.ssh` e `chmod 600 authorized_keys` |

### Comandos

```bash
sudo systemctl status ssh
sudo systemctl restart ssh
sudo ufw status verbose
sudo ufw allow OpenSSH
ssh -v administrador@192.168.10.20
```

---

## 3. Apache/PHP não abre

| Sintoma | Causa | Correção |
| :--- | :--- | :--- |
| `403 Forbidden` | Permissão de arquivos/pasta | Ajustar dono e permissões |
| `404 Not Found` | DocumentRoot ou arquivo errado | Conferir VirtualHost |
| Página PHP aparece como texto | PHP não instalado/habilitado | Instalar `php` e reiniciar Apache |
| Site não abre pelo nome | DNS/hosts não resolve | Testar pelo IP e corrigir DNS/hosts |
| `502`/erro de banco | PHP não conecta ao MariaDB | Conferir host, usuário, senha e firewall |
| Porta 80 ocupada | Outro serviço usando a porta | `ss -lntp` e ajustar |

### Comandos

```bash
sudo systemctl status apache2
sudo apache2ctl -S
sudo tail -f /var/log/apache2/error.log
curl -I http://192.168.10.20/
```

---

## 4. MariaDB não conecta

| Sintoma | Causa | Correção |
| :--- | :--- | :--- |
| `Connection refused` | Serviço parado ou porta fechada | Iniciar e liberar 3306 |
| `Access denied` | Usuário/host errado | Criar usuário com host correto |
| `Can't connect` do APP01 | `bind-address` local ou firewall | Ajustar bind e ufw |
| Banco não existe | Nome errado | Conferir `nexatech_db`/`nexatech_app` |
| Aplicação não grava | Permissões do usuário | Conceder privilégios no banco |

### Comandos

```bash
sudo systemctl status mariadb
sudo ss -lntp | grep 3306
sudo mysql
sudo ufw status
```

```sql
SELECT User, Host FROM mysql.user;
SHOW DATABASES;
```

---

## 5. BIND9 não resolve

| Sintoma | Causa | Correção |
| :--- | :--- | :--- |
| Serviço não sobe | Erro de sintaxe | `named-checkconf` |
| Zona com erro | Serial/registro inválido | `named-checkzone` |
| Consulta externa falha | Forwarders ausentes | Configurar `8.8.8.8` e `1.1.1.1` |
| Porta 53 ocupada | `systemd-resolved` ativo | Desabilitar ou usar outra porta |
| Cliente não consulta o BIND | DNS do cliente aponta para outro | Testar com `dig @192.168.10.20` |
| Zona reversa não responde | PTR/zone ausente | Criar zona `10.168.192.in-addr.arpa` |

```bash
sudo named-checkconf
sudo named-checkzone senactech.edu.br /etc/bind/db.senactech
sudo systemctl status bind9
dig @192.168.10.20 app.senactech.edu.br
```

---

## 6. DHCP Linux não entrega IP

| Sintoma | Causa | Correção |
| :--- | :--- | :--- |
| Serviço não inicia | Erro no `dhcpd.conf` | Validar sintaxe e logs |
| Nenhum IP é entregue | Interface errada no serviço | Ajustar `INTERFACESv4` |
| Conflito com o DHCP do Windows | Dois DHCP na mesma rede | Desativar um deles |
| Cliente pega IP errado | Escopo/opções incorretas | Revisar faixa, gateway e DNS |
| Reserva não funciona | MAC errado | Conferir MAC e reiniciar serviço |

```bash
sudo systemctl status isc-dhcp-server
sudo journalctl -u isc-dhcp-server -n 50
sudo dhcpd -t -cf /etc/dhcp/dhcpd.conf
```

> No laboratório, o DHCP oficial do domínio é o do **DC01**. O DHCP Linux é para comparação e deve ser desativado ao final.

---

## 7. pfSense sem internet/NAT

| Sintoma | Causa | Correção |
| :--- | :--- | :--- |
| Cliente sem internet | Regra LAN ou NAT ausente | Criar regra e conferir NAT de saída |
| pfSense sem acesso web | IP/interface errada | Conferir WAN/LAN e cabo |
| LAN sem IP | DHCP do pfSense desligado | Configurar DHCP ou IP fixo |
| DNS não resolve | DNS não configurado | Apontar para DC01 ou DNS público |
| Bloqueio inesperado | Regra de firewall | Conferir ordem e logs |
| NAT não funciona | Interface WAN errada | Revisar associação WAN/LAN |

### Verificações

- **Interfaces → WAN/LAN**: IP e status.
- **Firewall → Rules → LAN**: regra permitindo a rede.
- **Firewall → NAT → Outbound**: NAT automático ou manual.
- **Services → DHCP Server**: faixa e DNS.
- **Status → System Logs → Firewall**: pacotes bloqueados.
- Teste no cliente:

```cmd
ping 192.168.10.1
ping 8.8.8.8
nslookup senac.br
```

---

## 8. Ordem de diagnóstico

1. Interface e IP.
2. Rota/gateway.
3. DNS.
4. Serviço específico (SSH, Apache, MariaDB, BIND, DHCP).
5. Firewall.
6. Logs do serviço.
