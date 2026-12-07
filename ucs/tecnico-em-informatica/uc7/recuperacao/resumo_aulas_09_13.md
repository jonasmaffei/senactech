# Resumo - Aulas 09 a 13

**UC7 - Sistemas Operacionais de Redes Locais (Servidores)**  
**Tema central:** como a NexaTech sai de contas locais e chega a uma rede com autenticação, nomes e endereçamento centralizados.

---

## 1. Mapa do encadeamento

```text
Aula 09  AD DS e domínio
            ↓
Aula 10  Cliente ingressa e autentica
            ↓
Aula 11  OUs, grupos e usuários organizam o domínio
            ↓
Aula 12  DNS resolve nomes e localiza o DC
            ↓
Aula 13  DHCP entrega IP, gateway e DNS automaticamente
```

**Ideia-chave:** o AD não funciona sem DNS; o cliente não ingressa no domínio sem apontar para o DNS do DC; e o DHCP precisa entregar o DNS correto para manter o login funcionando.

---

## 2. Aula 09 - AD DS e criação do domínio

### Conceitos

| Conceito | O que é |
| :--- | :--- |
| **AD DS** | Serviço de diretório do Windows Server. Guarda usuários, grupos, computadores e políticas. |
| **Domínio** | Limite administrativo e de autenticação. No laboratório: `nexatech.local`. |
| **Floresta** | Conjunto de domínios que compartilham esquema e catálogo global. |
| **Controlador de domínio (DC)** | Servidor que autentica e responde às consultas do domínio. No laboratório: `DC01`. |
| **LDAP** | Protocolo de consulta ao diretório. |
| **Kerberos** | Protocolo de autenticação do domínio. |
| **DNS** | Traduz nomes em IPs e localiza os serviços do AD. |

### Padrão do laboratório

| Item | Valor |
| :--- | :--- |
| Nome do servidor | `DC01` |
| IP | `192.168.10.2/24` |
| Máscara | `255.255.255.0` |
| DNS preferencial | `127.0.0.1` |
| Domínio | `nexatech.local` |
| NetBIOS | `NEXATECH` |

### Passos essenciais

1. Renomear o servidor para `DC01` e reiniciar.
2. Configurar IP fixo `192.168.10.2` e DNS `127.0.0.1`.
3. Instalar a função **AD DS**:
   - **Gerenciador do Servidor → Adicionar Funções e Recursos → Active Directory Domain Services**.
4. Promover o servidor:
   - **bandeira de notificações → Promover este servidor a controlador de domínio**;
   - escolher **Adicionar uma nova floresta**;
   - domínio `nexatech.local`;
   - definir a senha de DSRM;
   - manter DNS e catálogo global marcados.
5. Após reiniciar, entrar como `NEXATECH\Administrador`.
6. Validar:
   ```powershell
   nltest /dsgetdc:nexatech.local
   dcdiag /test:dns
   Get-ADDomain
   ```

### Erros comuns

| Sintoma | Causa provável | Correção |
| :--- | :--- | :--- |
| Promoção falha por DNS | DNS do adaptador não aponta para o próprio servidor | Usar `127.0.0.1` ou `192.168.10.2` |
| Domínio não aparece no ADUC | Promoção não concluída ou reinício pendente | Reiniciar e repetir a validação |
| Servidor não encontra o domínio | IP errado, adaptador errado ou rede interna diferente | Conferir `ipconfig /all` e a rede `rede-nexatech` |

---

## 3. Aula 10 - Ingresso do cliente no domínio

### Pré-requisitos do cliente

| Item | Valor |
| :--- | :--- |
| Nome | `CLI01` (e `CLI02`) |
| IP | `192.168.10.100` (e `.101`) |
| Máscara | `255.255.255.0` |
| Gateway | `192.168.10.1` |
| **DNS preferencial** | **`192.168.10.2`** |
| Domínio | `nexatech.local` |

> **Regra de ouro:** o cliente precisa usar o **DC01 como DNS**. Se apontar para o roteador ou para `8.8.8.8`, não encontrará o domínio.

### Passos essenciais

1. Renomear o cliente para `CLI01` e reiniciar.
2. Configurar IP e **DNS preferencial `192.168.10.2`**.
3. Testar antes do ingresso:
   ```cmd
   ping 192.168.10.2
   nslookup nexatech.local
   nslookup -type=SRV _ldap._tcp.dc._msdcs.nexatech.local
   ```
4. Ingressar:
   - `sysdm.cpl` → **Nome do Computador → Alterar → Domínio**;
   - digitar `nexatech.local`;
   - autenticar com `NEXATECH\Administrador`.
5. Reiniciar e entrar com uma conta de domínio.
6. Validar:
   ```cmd
   whoami /fqdn
   echo %USERDOMAIN%
   ```
7. No DC01, conferir a conta de computador no **ADUC → Computers**.

### Conceitos importantes

- **Conta de computador:** o cliente ganha uma conta no AD ao ingressar.
- **Login local × login de domínio:** o login de domínio é validado pelo DC.
- **GPO padrão:** todo cliente no domínio recebe a política padrão do domínio.
- **Canal seguro:** relação entre a conta de computador e o domínio; se quebrar, o login pode falhar.

### Erros comuns

| Sintoma | Causa provável | Correção |
| :--- | :--- | :--- |
| “Domínio não encontrado” | DNS do cliente errado | Apontar DNS para `192.168.10.2` |
| Acesso negado ao ingressar | Credencial sem permissão | Usar `NEXATECH\Administrador` |
| Login falha com erro de confiança | Conta de computador, canal seguro ou relógio | Reingressar ou sincronizar data/hora |
| Cliente não aparece no AD | Ingresso não concluído | Repetir o ingresso e conferir eventos |

---

## 4. Aula 11 - OUs, grupos e usuários

### Conceitos

| Conceito | O que é |
| :--- | :--- |
| **OU** | Unidade Organizacional. Organiza objetos e permite aplicar GPOs e delegação. |
| **Grupo global** | Agrupa usuários do domínio para atribuir permissões. Ex.: `GG_Financeiro`. |
| **UPN** | Nome de logon no formato `usuario@nexatech.local`. |
| **AGDLP** | Contas → Grupos Globais → Grupos Locais de Domínio → Permissões. |
| **Delegação** | Concede uma tarefa específica em uma OU sem dar Administrador do domínio. |

### Estrutura do laboratório

```text
nexatech.local
└── NexaTech
    ├── Diretoria
    ├── Financeiro
    ├── Gerencia
    ├── Secretaria
    ├── TI
    └── Computadores
```

### Grupos e usuários

| OU | Grupo | Usuário |
| :--- | :--- | :--- |
| Financeiro | `GG_Financeiro` | `ana.financeiro` |
| Gerencia | `GG_Gerencia` | `helena.gerencia` |
| Secretaria | `GG_Secretaria` | `carlos.secretaria` |
| TI | `GG_TI` | `marcos.suporte` |

- Senha de laboratório: `Senha@2026`.
- UPN: `usuario@nexatech.local`.
- Mover a conta do computador para `NexaTech/Computadores`.
- Delegar a `marcos.suporte` a redefinição de senha na OU Secretaria.

### Boas práticas

- Criar usuários dentro da OU do setor, não no container padrão `Users`.
- Atribuir permissões a **grupos**, não a pessoas.
- Usar nomes padronizados e documentar a estrutura.
- Aplicar o menor privilégio na delegação.

---

## 5. Aula 12 - DNS no Windows Server

### Conceitos

| Conceito | O que é |
| :--- | :--- |
| **Zona direta** | Nome → IP. Ex.: `dc01.nexatech.local` → `192.168.10.2`. |
| **Zona reversa** | IP → nome. Usa registros PTR. |
| **Zona integrada ao AD** | Dados replicados pelo Active Directory. |
| **Encaminhador** | Repassa consultas externas para outro DNS. |
| **Root hints** | Consulta direta aos servidores-raiz da internet. |
| **Cache/TTL** | Guarda respostas por um tempo para acelerar consultas. |
| **Scavenging** | Remove registros antigos. |

### Registros principais

| Tipo | Função | Exemplo |
| :--- | :--- | :--- |
| **A** | Nome → IPv4 | `dc01` → `192.168.10.2` |
| **AAAA** | Nome → IPv6 | `dc01` → IPv6 |
| **CNAME** | Apelido | `portal` → `app.nexatech.local` |
| **PTR** | IP → nome | `192.168.10.2` → `dc01.nexatech.local` |
| **MX** | Servidor de e-mail | `mail.nexatech.local` |
| **NS** | Servidor autoritativo | `dc01.nexatech.local` |
| **SOA** | Administração da zona | serial, refresh, retry |
| **SRV** | Localiza serviços | `_ldap._tcp.dc._msdcs.nexatech.local` |
| **TXT** | Texto/validação | SPF, verificação de domínio |

### DNS e Active Directory

- O AD usa registros **SRV** para o cliente encontrar LDAP e Kerberos.
- A zona **`_msdcs.nexatech.local`** é criada na promoção do domínio.
- Use **atualizações dinâmicas seguras** em zona integrada ao AD.
- O DC01 deve usar a si mesmo como DNS; os clientes usam o DC01.
- Nunca use `8.8.8.8` como DNS primário de uma máquina do domínio.

### Zona reversa do laboratório

Para a rede `192.168.10.0/24`, a zona reversa é:

```text
10.168.192.in-addr.arpa
```

O PTR do DC01 em `192.168.10.2` aparece como:

```text
2.10.168.192.in-addr.arpa
```

### Testes

```cmd
nslookup dc01.nexatech.local
nslookup 192.168.10.2
nslookup -type=SRV _ldap._tcp.dc._msdcs.nexatech.local
```

```powershell
Resolve-DnsName dc01.nexatech.local
Get-DnsServerZone
dcdiag /test:dns
```

### Erros comuns

| Sintoma | Causa provável | Correção |
| :--- | :--- | :--- |
| Cliente não ingressa no domínio | DNS aponta para roteador/Internet | Configurar DNS `192.168.10.2` |
| SRV não encontrado | Zona `_msdcs`, replicação ou atualização dinâmica | Verificar zona e executar `dcdiag /test:dns` |
| Nome resolve IP antigo | Registro obsoleto ou cache | Remover registro e executar `ipconfig /flushdns` |
| Sites externos não abrem | Encaminhadores ausentes/incorretos | Configurar `1.1.1.1` e `8.8.8.8` |
| Zona reversa não responde | Zona não criada ou PTR ausente | Criar a zona `10.168.192.in-addr.arpa` e o PTR |

---

## 6. Aula 13 - DHCP no Windows Server

### Conceitos

| Conceito | O que é |
| :--- | :--- |
| **DHCP** | Entrega configuração de rede automaticamente. |
| **DORA** | Discover → Offer → Request → Acknowledge. |
| **Escopo** | Faixa de IPs que o servidor pode distribuir. |
| **Exclusão** | Faixa que o DHCP não pode entregar. |
| **Reserva** | IP fixo vinculado ao MAC de um equipamento. |
| **Lease** | Tempo de concessão do IP. |
| **Autorização no AD** | Impede servidores DHCP piratas no domínio. |

### Opções essenciais

| Código | Opção | Valor no laboratório |
| :--- | :--- | :--- |
| **003** | Gateway | `192.168.10.1` |
| **006** | DNS | `192.168.10.2` |
| **015** | Nome do domínio | `nexatech.local` |

### Padrão do laboratório da Aula 13

| Item | Valor |
| :--- | :--- |
| Escopo | `192.168.10.1` a `192.168.10.254` |
| Exclusão | `192.168.10.1` a `192.168.10.50` |
| Faixa entregue | `192.168.10.51` a `192.168.10.254` |
| Lease | 8 dias |
| Reserva | `192.168.10.99` (`Diretoria-Notebook`) |

> Na **atividade de recuperação**, usamos um escopo menor (`192.168.10.150` a `.200`) para não conflitar com os clientes fixos `.100` e `.101`. O conceito é o mesmo.

### Passos essenciais

1. Instalar a função **DHCP Server** no DC01.
2. Autorizar o servidor no Active Directory.
3. Criar o escopo com faixa, exclusões e lease.
4. Configurar as opções 003, 006 e 015.
5. Criar reservas, se necessário.
6. Ativar o escopo.
7. No cliente, mudar para IP e DNS automáticos e testar:
   ```cmd
   ipconfig /release
   ipconfig /renew
   ipconfig /all
   ```

### Erros comuns

| Sintoma | Causa provável | Correção |
| :--- | :--- | :--- |
| Cliente recebe `169.254.x.x` | Não encontrou DHCP ou escopo esgotado | Conferir serviço, escopo ativo e rede |
| Cliente recebe IP de outra rede | Outro DHCP ativo (rogue) | Localizar e desativar o servidor indevido |
| Sem internet, mas com IP | Gateway errado na opção 003 | Corrigir a opção e renovar |
| Não resolve nomes do domínio | DNS errado na opção 006 | Apontar para `192.168.10.2` |
| DHCP não entrega IPs | Função não autorizada no AD | Autorizar o servidor e ativar o escopo |

---

## 7. Resumo em uma frase por aula

| Aula | Em uma frase |
| :---: | :--- |
| **09** | Instalar o AD DS e criar o domínio `nexatech.local` no DC01. |
| **10** | Apontar o cliente para o DNS do DC e ingressá-lo no domínio. |
| **11** | Organizar o domínio em OUs, grupos e usuários. |
| **12** | Configurar zonas, registros e encaminhadores para resolver nomes. |
| **13** | Entregar IP, gateway e DNS automaticamente com DHCP autorizado. |

---

## 8. Checklist de domínio do conteúdo

- [ ] Sei explicar a diferença entre domínio, floresta e controlador de domínio.
- [ ] Sei instalar e promover o AD DS.
- [ ] Sei por que o cliente precisa usar o DC como DNS.
- [ ] Sei ingressar um cliente no domínio e validar o login.
- [ ] Sei criar OUs, grupos e usuários no local correto.
- [ ] Sei a diferença entre zona direta e reversa.
- [ ] Sei criar registros A, CNAME e PTR.
- [ ] Sei testar a resolução com `nslookup`.
- [ ] Sei configurar um escopo DHCP com opções 003, 006 e 015.
- [ ] Sei autorizar o DHCP no AD e testar a concessão no cliente.

---

> Para praticar, use a [atividade de recuperação](atividade_recuperacao-julio.md).
