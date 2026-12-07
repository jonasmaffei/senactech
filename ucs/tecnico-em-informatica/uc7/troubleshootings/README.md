# Troubleshootings - UC7

Guias rápidos para diagnosticar os problemas mais comuns do laboratório e das aulas.

## Como usar

1. Identifique o sintoma.
2. Abra o guia da área correspondente.
3. Siga a ordem: **rede → IP/DNS → serviço → configuração → credencial**.
4. Registre o teste que confirmou a causa e a correção aplicada.

## Checklist rápido

- [ ] As duas VMs estão na **mesma rede interna** do VirtualBox?
- [ ] O nome da rede interna é **exatamente o mesmo** nas duas VMs (`intnet` ou o nome adotado pela turma)?
- [ ] O `DC01` está com IP `192.168.10.2` e DNS `127.0.0.1`?
- [ ] O cliente está com IP `192.168.10.100` e **DNS `192.168.10.2`**?
- [ ] O cliente consegue `ping 192.168.10.2`?
- [ ] O cliente resolve `nslookup nexatech.local`?
- [ ] O serviço DNS está rodando no DC01?
- [ ] A data/hora do cliente e do DC estão próximas?
- [ ] A credencial usada no ingresso tem permissão?
- [ ] O escopo DHCP está ativo e autorizado no AD?

## Guias

| Arquivo | Quando usar |
| :--- | :--- |
| [`virtualbox_rede.md`](virtualbox_rede.md) | VM não comunica, adaptador errado, rede interna com nomes diferentes, IP duplicado. |
| [`windows_ad_dns_dhcp.md`](windows_ad_dns_dhcp.md) | Não ingressa no domínio, login falha, DNS não resolve, DHCP não entrega IP. |
| [`arquivos_fsrm_gpo.md`](arquivos_fsrm_gpo.md) | Pasta compartilhada nega acesso, cota não funciona, triagem não bloqueia, VSS não restaura, GPO não aplica. |
| [`linux_pfsense.md`](linux_pfsense.md) | Ubuntu sem rede, SSH recusado, Apache/MariaDB fora, BIND/DHCP com erro, pfSense sem NAT. |

## Padrão de rede da UC

| Item | Valor |
| :--- | :--- |
| Domínio | `nexatech.local` |
| DC01 | `192.168.10.2` |
| DNS do DC01 | `127.0.0.1` |
| Gateway | `192.168.10.1` |
| Clientes | `192.168.10.100` e `192.168.10.101` |
| Rede interna | `intnet` (ou o nome definido pelo professor, como `rede-nexatech`) |

> O mais importante não é o nome escolhido, mas que **as duas VMs usem exatamente o mesmo nome de rede interna**.
