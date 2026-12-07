# Troubleshooting - VirtualBox e rede interna

## 1. Primeiro teste: as VMs se enxergam?

No `DC01`:

```cmd
ipconfig /all
ping 192.168.10.100
```

No `CLI01`:

```cmd
ipconfig /all
ping 192.168.10.2
```

Se o `ping` falhar pelo IP, o problema é de **rede/VirtualBox**, não de AD ou DNS.

---

## 2. Configuração correta do adaptador

Em cada VM:

1. Desligue a VM.
2. Abra **Configurações → Rede**.
3. **Adaptador 1**:
   - marque **Habilitar Placa de Rede**;
   - conecte em **Rede Interna**;
   - nome: `intnet` (padrão do VirtualBox) **ou** o nome adotado pela turma, como `rede-nexatech`;
   - tipo: **Intel PRO/1000 MT Desktop** (ou padrão);
   - marque **Cabo Conectado**.
4. Repita **exatamente o mesmo nome** na outra VM.

> **Erro clássico:** `DC01` em `intnet` e `CLI01` em `rede-nexatech`. As VMs ficam isoladas, mesmo com IP correto.

> **NAT não serve para o domínio:** o adaptador em NAT dá internet, mas não coloca as VMs na mesma LAN. Para AD, use **Rede Interna**. Se precisar de internet, adicione um segundo adaptador em NAT.

---

## 3. Endereçamento

| VM | IP | Máscara | Gateway | DNS |
| :--- | :--- | :--- | :--- | :--- |
| `DC01` | `192.168.10.2` | `255.255.255.0` | `192.168.10.1` | `127.0.0.1` |
| `CLI01` | `192.168.10.100` | `255.255.255.0` | `192.168.10.1` | `192.168.10.2` |

Verifique:

- IPs na **mesma sub-rede** (`192.168.10.0/24`);
- nenhum IP duplicado;
- cliente com **DNS preferencial `192.168.10.2`**;
- servidor com DNS `127.0.0.1` ou o próprio IP.

---

## 4. Sintomas e correções

| Sintoma | Causa provável | Correção |
| :--- | :--- | :--- |
| `ping` entre VMs falha | Adaptadores em redes internas diferentes | Usar o mesmo nome nos dois adaptadores |
| VM pega `169.254.x.x` | Sem DHCP ou rede interna errada | Configurar IP fixo ou conferir rede/DHCP |
| IP duplicado | Duas VMs com o mesmo endereço | Alterar o IP de uma delas |
| Cliente não vê o DC | Adaptador em NAT/Bridge | Mudar para **Rede Interna** |
| Internet não funciona, mas a LAN sim | Sem NAT/pfSense | Adicionar adaptador NAT ou configurar o FW01 |
| `ping` por IP funciona, por nome não | DNS errado | Apontar DNS para `192.168.10.2` |
| Rede para de funcionar após trocar nome da VM | Adaptador desconectado | Reconectar o cabo/adaptador |

---

## 5. Comandos úteis

### Windows

```cmd
ipconfig /all
ipconfig /release
ipconfig /renew
ipconfig /flushdns
ping 192.168.10.2
ping 192.168.10.100
arp -a
nslookup nexatech.local
```

### Linux

```bash
ip -br address
ip route
ping -c 3 192.168.10.2
resolvectl status
```

### VirtualBox (host)

```bash
VBoxManage list vms
VBoxManage showvminfo "DC01" | grep -i network
VBoxManage showvminfo "CLI01" | grep -i network
```

> O nome da rede interna deve aparecer igual nos dois `showvminfo`.

---

## 6. Ordem de diagnóstico

1. Cabo/adaptador habilitado.
2. Mesmo nome de rede interna nas duas VMs.
3. IP e máscara na mesma rede.
4. `ping` por IP.
5. DNS apontando para o DC01.
6. `ping`/`nslookup` por nome.
7. Só então testar domínio, DHCP ou compartilhamento.
