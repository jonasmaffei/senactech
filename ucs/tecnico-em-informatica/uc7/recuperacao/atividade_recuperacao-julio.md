# Atividade de Recuperação - Aulas 09 a 13

**Entrega:** relatório individual com prints e testes do domínio, do DNS e do DHCP funcionando.  
**Formato:** individual  
**Ponto de partida:** VMs `DC01` (Windows Server) e `CLI01` (Windows 10) limpas, na rede interna `rede-nexatech`.

> Se o professor já fornecer um snapshot com o Windows Server instalado, comece pela Fase 1. Se o domínio já existir, valide a Fase 2 e siga para as próximas.

---

## Cenário

A NexaTech precisa colocar a filial novamente no ar depois de uma falha no laboratório. Sua missão é refazer o caminho completo:

1. criar o domínio `nexatech.local`;
2. organizar usuários, grupos e OUs;
3. configurar o DNS do domínio;
4. ingressar o cliente `CLI01`;
5. configurar o DHCP e provar que o cliente recebe IP e DNS corretamente;
6. autenticar com um usuário de domínio.

---

## Padrão de rede

| Item | Valor |
| :--- | :--- |
| Domínio | `nexatech.local` |
| NetBIOS | `NEXATECH` |
| Controlador | `DC01` |
| IP do DC01 | `192.168.10.2/24` |
| DNS do DC01 | `127.0.0.1` |
| Gateway | `192.168.10.1` |
| Cliente | `CLI01` — `192.168.10.100/24` |
| DNS do cliente | `192.168.10.2` |
| Rede interna | `rede-nexatech` |
| Senha dos usuários | `Senha@2026` |

---

## Fase 1 - Preparar o DC01

No `DC01`:

1. Renomeie o computador para `DC01` e reinicie.
2. Em `ncpa.cpl` → IPv4, configure:
   - IP `192.168.10.2`
   - Máscara `255.255.255.0`
   - **DNS preferencial `127.0.0.1`**
3. Confira no **Gerenciador do Servidor → Servidor Local**.

**Print 1:** nome `DC01` e IP `192.168.10.2`.

---

## Fase 2 - Criar o domínio

No `DC01`:

1. **Gerenciador do Servidor → Adicionar Funções e Recursos**.
2. Marque **Active Directory Domain Services** e conclua.
3. Na bandeira de notificações, escolha **Promover este servidor a controlador de domínio**.
4. Selecione **Adicionar uma nova floresta** e use o domínio `nexatech.local`.
5. Defina a senha de DSRM, mantenha **DNS** e **Catálogo Global** marcados e conclua.
6. Após reiniciar, entre como `NEXATECH\Administrador`.
7. Abra **Ferramentas → Active Directory Users and Computers** e confirme o domínio.

Valide:

```powershell
nltest /dsgetdc:nexatech.local
dcdiag /test:dns
Get-ADDomain
```

**Print 2:** ADUC com `nexatech.local` e saída do `nltest`.

---

## Fase 3 - Criar OUs, grupos e usuários

No `DC01`, em `dsa.msc`:

### 3.1 Estrutura de OUs

```text
nexatech.local
└── NexaTech
    ├── Financeiro
    ├── Comercial
    ├── TI
    └── Computadores
```

### 3.2 Grupos e usuários

| OU | Grupo global | Usuário | UPN |
| :--- | :--- | :--- | :--- |
| Financeiro | `GG_Financeiro` | `ana.financeiro` | `ana.financeiro@nexatech.local` |
| Comercial | `GG_Comercial` | `bruno.comercial` | `bruno.comercial@nexatech.local` |
| TI | `GG_TI` | `carla.ti` | `carla.ti@nexatech.local` |

1. Crie cada grupo dentro da OU do setor, com escopo **Global** e tipo **Security**.
2. Crie os usuários na OU correspondente, com a senha `Senha@2026`.
3. Associe cada usuário ao seu grupo pela aba **Membro de → Adicionar**.
4. Ainda não mova o computador: ele será ingressado na Fase 5.

**Print 3:** árvore de OUs com os grupos e usuários.  
**Print 4:** propriedades de `ana.financeiro` com UPN e **Membro de**.

---

## Fase 4 - Configurar o DNS

No `DC01`, abra **Ferramentas → DNS** (`dnsmgmt.msc`).

### 4.1 Zona direta

1. Confirme a zona `nexatech.local` em **Forward Lookup Zones**.
2. Crie o registro **A**:
   - Nome: `app`
   - IP: `192.168.10.20`
   - Marque **Create associated pointer (PTR) record**.
3. Crie o alias **CNAME**:
   - Nome: `portal`
   - Destino: `app.nexatech.local`.

### 4.2 Zona reversa

1. **Reverse Lookup Zones → New Zone**.
2. Zona primária integrada ao AD.
3. IPv4 Reverse Lookup Zone.
4. Network ID: `192.168.10`.
5. Confirme a zona `10.168.192.in-addr.arpa`.
6. Crie/confirme o **PTR** do DC01: `192.168.10.2` → `dc01.nexatech.local`.

### 4.3 Encaminhadores

1. Botão direito no servidor DNS → **Properties → Forwarders**.
2. Adicione `1.1.1.1` e `8.8.8.8`.
3. Aplique.

### 4.4 Validar

```cmd
nslookup dc01.nexatech.local
nslookup app.nexatech.local
nslookup portal.nexatech.local
nslookup 192.168.10.2
nslookup -type=SRV _ldap._tcp.dc._msdcs.nexatech.local
```

**Print 5:** zona direta com A e CNAME.  
**Print 6:** zona reversa com o PTR.  
**Print 7:** `nslookup` do SRV do AD.

---

## Fase 5 - Ingressar o CLI01

No `CLI01`:

1. Renomeie para `CLI01`.
2. Configure IPv4:
   - IP `192.168.10.100`
   - Máscara `255.255.255.0`
   - Gateway `192.168.10.1`
   - **DNS preferencial `192.168.10.2`**
3. Teste antes do ingresso:
   ```cmd
   ping 192.168.10.2
   nslookup nexatech.local
   ```
4. Em `sysdm.cpl` → **Nome do Computador → Alterar → Domínio**, digite `nexatech.local`.
5. Autentique com `NEXATECH\Administrador` e reinicie.
6. Entre com `NEXATECH\ana.financeiro` e senha `Senha@2026`.
7. No DC01, mova a conta `CLI01` de `Computers` para `NexaTech/Computadores`.

**Print 8:** boas-vindas ao domínio e login de Ana.  
**Print 9:** conta `CLI01` na OU `Computadores`.

---

## Fase 6 - Configurar o DHCP

No `DC01`:

1. Instale a função **DHCP Server** pelo Gerenciador do Servidor.
2. Complete a configuração e **autorize** o servidor no Active Directory.
3. Abra **Ferramentas → DHCP** (`dhcpmgmt.msc`).
4. Crie o escopo:

| Item | Valor |
| :--- | :--- |
| Nome | `Escopo-Recuperacao` |
| Faixa | `192.168.10.150` a `192.168.10.200` |
| Exclusão | `192.168.10.150` a `192.168.10.160` |
| Lease | 8 dias |
| Gateway (003) | `192.168.10.1` |
| DNS (006) | `192.168.10.2` |
| Domínio (015) | `nexatech.local` |

5. Ative o escopo.
6. Crie uma reserva para o `CLI01`:
   - Nome: `CLI01`
   - IP: `192.168.10.199`
   - MAC: obtenha no cliente com `getmac` ou `ipconfig /all`.
7. No `CLI01`, mude IPv4 para **obter IP e DNS automaticamente**.
8. Renove a concessão:
   ```cmd
   ipconfig /release
   ipconfig /renew
   ipconfig /all
   ```

**Print 10:** escopo ativo e opções 003/006/015.  
**Print 11:** reserva do `CLI01`.  
**Print 12:** `ipconfig /all` do cliente com IP `192.168.10.199`, gateway `.1` e DNS `.2`.

> Se a reserva não for usada, registre o IP recebido na faixa `.161`–`.198` e explique a diferença.

---

## Fase 7 - Teste final

No `CLI01`, ainda com o IP recebido via DHCP:

```cmd
whoami /fqdn
echo %USERDOMAIN%
nslookup nexatech.local
ping 192.168.10.2
```

No `DC01`:

```powershell
Get-ADComputer -Identity "CLI01"
Get-ADGroupMember -Identity "GG_Financeiro"
Get-DhcpServerv4Lease -ScopeId 192.168.10.0
```

**Print 13:** login de domínio funcionando com IP entregue pelo DHCP.  
**Print 14:** `nslookup` e `whoami` no cliente.

---

## Tabela de testes

| Teste | Resultado esperado | Obtido |
| :--- | :--- | :--- |
| Domínio `nexatech.local` no ADUC | Domínio criado | |
| `nltest /dsgetdc:nexatech.local` | DC01 responde | |
| `nslookup app.nexatech.local` | `192.168.10.20` | |
| `nslookup portal.nexatech.local` | `192.168.10.20` via CNAME | |
| `nslookup 192.168.10.2` | `dc01.nexatech.local` | |
| SRV `_ldap._tcp.dc._msdcs` | Registro do DC01 | |
| Ingresso do `CLI01` | Boas-vindas ao domínio | |
| Login de `ana.financeiro` | Área de trabalho de domínio | |
| Escopo DHCP ativo | Faixa e opções corretas | |
| `ipconfig /all` do cliente | IP, gateway `.1` e DNS `.2` via DHCP | |
| `whoami /fqdn` | `ana.financeiro@nexatech.local` | |

---

## O que entregar

1. Relatório individual em PDF com os 14 prints.
2. Tabela de testes preenchida.
3. Respostas às questões abaixo.
4. Registro de pelo menos um erro encontrado e como foi resolvido.

### Para refletir

1. Por que o cliente precisa apontar para o DNS do DC antes de ingressar no domínio?
2. Qual a diferença entre uma zona direta e uma zona reversa?
3. Por que o DHCP precisa entregar a opção 006 com o IP do DC?
4. O que aconteceria se o DHCP entregasse o gateway errado?
5. Por que o usuário deve ser colocado na OU e no grupo corretos?

---

## Checklist de conclusão

- [ ] DC01 com nome e IP `192.168.10.2` corretos;
- [ ] domínio `nexatech.local` criado e validado;
- [ ] OUs `Financeiro`, `Comercial`, `TI` e `Computadores` criadas;
- [ ] grupos `GG_Financeiro`, `GG_Comercial` e `GG_TI` criados;
- [ ] usuários criados nas OUs e grupos corretos;
- [ ] zona direta, zona reversa, A, CNAME e PTR configurados;
- [ ] encaminhadores configurados;
- [ ] SRV do AD respondendo;
- [ ] `CLI01` ingressado e com conta na OU `Computadores`;
- [ ] login de `ana.financeiro` validado;
- [ ] DHCP instalado, autorizado, com escopo ativo e opções corretas;
- [ ] reserva do `CLI01` criada;
- [ ] cliente recebendo IP, gateway e DNS via DHCP;
- [ ] tabela de testes e reflexões preenchidas.

---

> Consulte o [resumo das Aulas 09 a 13](resumo_aulas_09_13.md) e os laboratórios originais de cada aula.
