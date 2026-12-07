# Troubleshooting - Windows Server: AD, DNS e DHCP

## 1. Não ingressa no domínio

Siga a ordem abaixo.

### 1.1 Rede e IP

No cliente:

```cmd
ipconfig /all
ping 192.168.10.2
```

- IP do cliente na rede `192.168.10.0/24`;
- gateway `192.168.10.1`;
- **DNS preferencial `192.168.10.2`**.

### 1.2 DNS

```cmd
nslookup nexatech.local
nslookup -type=SRV _ldap._tcp.dc._msdcs.nexatech.local
```

- O primeiro deve responder com o IP do DC01.
- O segundo deve listar o controlador de domínio.

Se falhar, o problema é DNS ou rede — **não tente ingressar ainda**.

### 1.3 Data e hora

```cmd
w32tm /query /status
w32tm /resync
```

Diferença grande de horário quebra o Kerberos.

### 1.4 Credencial

Use uma conta com permissão:

```text
NEXATECH\Administrador
```

### 1.5 Ingresso

```cmd
sysdm.cpl
```

**Nome do Computador → Alterar → Domínio → `nexatech.local`**.

Ou:

```powershell
Add-Computer -DomainName "nexatech.local" -Credential (Get-Credential) -Restart -Force
```

---

## 2. Erros comuns de ingresso

| Mensagem/sintoma | Causa provável | Correção |
| :--- | :--- | :--- |
| “O domínio não foi encontrado” | DNS errado, rede interna diferente ou SRV ausente | Conferir DNS `192.168.10.2`, `nslookup` e rede |
| “Acesso negado” | Credencial sem permissão | Usar `NEXATECH\Administrador` |
| “Já existe uma conta com esse nome” | Conta de computador antiga | Remover a conta antiga no ADUC ou reingressar |
| “A relação de confiança falhou” | Canal seguro ou conta de computador | `Test-ComputerSecureChannel -Repair` |
| Ingresso funciona, login não | Conta desabilitada/bloqueada ou senha errada | Conferir no ADUC |
| Nome resolve IP errado | Registro DNS antigo | Corrigir registro e `ipconfig /flushdns` |

---

## 3. Login e autenticação

No cliente:

```cmd
whoami
whoami /fqdn
echo %USERDOMAIN%
whoami /groups
```

Esperado:

```text
usuario@nexatech.local
NEXATECH
```

### Login local × login de domínio

- Na tela de login, use **Outro usuário** e digite `NEXATECH\usuario`.
- Se entrar sem domínio, o Windows pode estar usando conta local/cache.

### Conta desabilitada ou bloqueada

No DC01:

```powershell
Get-ADUser -Identity "ana.financeiro" -Properties Enabled, LockedOut, LastLogonDate
Unlock-ADAccount -Identity "ana.financeiro"
Enable-ADAccount -Identity "ana.financeiro"
```

### Canal seguro

```powershell
Test-ComputerSecureChannel -Verbose
Test-ComputerSecureChannel -Repair -Credential "NEXATECH\Administrador"
```

---

## 4. DNS não resolve

### No DC01

```powershell
Get-Service DNS
Get-DnsServerZone
dcdiag /test:dns
```

### No cliente

```cmd
ipconfig /all
nslookup dc01.nexatech.local
nslookup -type=SRV _ldap._tcp.dc._msdcs.nexatech.local
ipconfig /flushdns
```

### Causas comuns

| Sintoma | Causa | Correção |
| :--- | :--- | :--- |
| `nslookup` timeout | Serviço DNS parado, firewall ou IP errado | Iniciar serviço e conferir IP/porta 53 |
| SRV não encontrado | Zona `_msdcs` ausente ou replicação | Conferir zona e `dcdiag` |
| Nome interno não resolve | Registro A/PTR ausente | Criar registro ou habilitar atualização dinâmica |
| Nome externo não resolve | Sem encaminhadores | Configurar `1.1.1.1` e `8.8.8.8` |
| Resolve IP antigo | Cache/registro obsoleto | `ipconfig /flushdns`, remover registro e scavenging |
| Zona reversa não responde | Zona `10.168.192.in-addr.arpa` ausente | Criar zona reversa e PTR |

---

## 5. DHCP não entrega IP

### No DC01

```powershell
Get-Service DHCPServer
Get-DhcpServerInDC
Get-DhcpServerv4Scope
Get-DhcpServerv4OptionValue
```

### No cliente

```cmd
ipconfig /release
ipconfig /renew
ipconfig /all
```

### Causas comuns

| Sintoma | Causa | Correção |
| :--- | :--- | :--- |
| Cliente com `169.254.x.x` | Não encontrou DHCP ou escopo esgotado | Conferir serviço, escopo ativo e rede |
| DHCP não entrega nada | Servidor não autorizado no AD | Autorizar no AD e ativar o escopo |
| IP de outra faixa | Outro DHCP na rede (rogue) | Localizar e desativar o servidor indevido |
| Sem internet | Gateway errado na opção 003 | Corrigir e renovar |
| Não resolve domínio | DNS errado na opção 006 | Apontar para `192.168.10.2` |
| Reserva não funciona | MAC errado ou IP fora do escopo | Conferir MAC e faixa |

### Opções do laboratório

| Opção | Valor |
| :--- | :--- |
| 003 — Gateway | `192.168.10.1` |
| 006 — DNS | `192.168.10.2` |
| 015 — Domínio | `nexatech.local` |

---

## 6. Comandos de diagnóstico

```cmd
ipconfig /all
ipconfig /flushdns
ipconfig /release
ipconfig /renew
nslookup nexatech.local
nslookup -type=SRV _ldap._tcp.dc._msdcs.nexatech.local
whoami /fqdn
echo %USERDOMAIN%
gpresult /r
```

```powershell
nltest /dsgetdc:nexatech.local
dcdiag /test:dns
Get-ADDomain
Get-ADDomainController
Test-ComputerSecureChannel -Verbose
Get-DhcpServerInDC
Get-DhcpServerv4Scope
```
