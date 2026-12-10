# Prova prática - Bloco 2: Windows Server (2 h)

> **UC7 - Sistemas Operacionais de Redes Locais (Servidores)** · Técnico em Informática · Senac  
> **Bloco 2 - Windows Server** · Aulas 08 a 15  
> **Duração:** 2 h (120 min) · **Formato:** individual · **Consulta:** material próprio e laboratório, sem internet  
> **Ponto de partida:** snapshot `PROVA-B2-BASE` fornecido pelo professor  
> **Valor:** 100 pontos

**Nome:** ______________________________________  
**Turma:** __________________  
**Data:** ____ / ____ / ________  
**Estação/VM:** __________________

---

## 1. O que esta prova avalia

A prova é uma **missão integrada**: o aluno recebe um domínio já promovido e precisa concluir a configuração de uma filial da NexaTech, encadeando os serviços do Bloco 2.

| Aula | Conteúdo | Como aparece na prova |
| :---: | :--- | :--- |
| **08** | Instalação e configuração inicial | Verificação da linha de base do `DC01`: nome, IP fixo, DNS, fuso horário e funções instaladas |
| **09** | AD DS e controlador de domínio | Domínio `nexatech.local` já promovido; validação com `Get-ADDomain` |
| **10** | Ingresso de clientes | Correção do DNS e ingresso do `CLI02` no domínio |
| **11** | OUs, grupos e usuários | Criação da estrutura `NexaTech`, grupos `GG_*`, usuários e movimentação das contas de computador |
| **12** | DNS | Zona reversa, registro PTR e CNAME, com testes de resolução |
| **13** | DHCP | Escopo, exclusões, opções 003/006/015, reserva, autorização e concessão real |
| **14** | Arquivos, FSRM e VSS | Compartilhamento SMB, permissões NTFS, cota rígida e triagem de arquivos; conceito de VSS no bilhete de saída |
| **15** | GPOs | GPO de mapeamento de unidade e bloqueio de tela vinculada à OU correta |

> **Por que não instalar o Windows Server do zero?** Instalar, promover o domínio e reiniciar consome boa parte das 2 h e não sobra tempo para AD, DNS, DHCP, arquivos e GPO. Por isso, a instalação é **verificada** no início e o foco da prova é a **configuração, integração e diagnóstico** dos serviços. Para avaliar a instalação completa, use a atividade integradora ou a recuperação indicada pelo professor.

### Escopo e limitações

Por limite de tempo, esta prova **não exige**:

- instalação do Windows Server do zero;
- delegação de controle em OU;
- failover ou alta disponibilidade do DHCP;
- restauração de arquivos por cópias de sombra (VSS).

Esses conteúdos podem ser cobrados em uma atividade específica, no projeto integrador ou no bilhete de saída. A cota e a triagem do FSRM são avaliadas na prática; o conceito de VSS aparece no bilhete de saída.

---

## 2. Cenário e topologia

A NexaTech abriu uma filial e precisa concluir a infraestrutura local. O domínio já existe, mas a estação `CLI02` ainda não ingressou e faltam os serviços de rede, arquivos e políticas.

| VM | Papel | Nome | IP | DNS preferencial |
| :--- | :--- | :--- | :--- | :--- |
| Servidor | AD DS + DNS + DHCP + FSRM | `DC01` | `192.168.10.2` | `127.0.0.1` |
| Cliente 1 | Windows 10 **já ingressado** | `CLI01` | `192.168.10.100` | `192.168.10.2` |
| Cliente 2 | Windows 10 **fora do domínio** | `CLI02` | `192.168.10.101` | `8.8.8.8` (incorreto) |

- **Domínio:** `nexatech.local`
- **NetBIOS:** `NEXATECH`
- **Gateway:** `192.168.10.1`
- **Máscara:** `255.255.255.0`
- **Rede interna do VirtualBox:** `rede-nexatech`
- **Senha de laboratório:** `Senha@2026`

### Estrutura esperada ao final

```text
nexatech.local
└── NexaTech
    ├── Comercial
    ├── Suporte
    └── Estacoes
```

| OU | Grupo global | Usuário | UPN |
| :--- | :--- | :--- | :--- |
| Comercial | `GG_Comercial` | `ana.comercial` | `ana.comercial@nexatech.local` |
| Suporte | `GG_Suporte` | `bruno.suporte` | `bruno.suporte@nexatech.local` |

> **Regra de ouro:** o cliente só entra no domínio se o **DNS preferencial for `192.168.10.2`**. Apontar para `8.8.8.8` ou para o roteador faz o ingresso falhar, mesmo com a senha correta.

---

## 3. Regras da prova

1. A prova é **individual**. Cada aluno configura sua própria VM.
2. É permitida consulta ao **material próprio** e aos guias do laboratório; **não** é permitido acessar internet, colegas ou gabaritos.
3. Toda configuração precisa de **evidência**: print, saída de comando ou tela de configuração.
4. Os prints devem mostrar **nome da VM e contexto** (janela, caminho ou saída de comando). Print recortado sem contexto pode não ser aceito.
5. O aluno pode usar **interface gráfica ou PowerShell**. O que vale é o resultado comprovado.
6. Não desative o firewall do `DC01` de forma permanente. Libere apenas o necessário.
7. Ao final, entregue **um PDF único** com as evidências na ordem indicada.
8. O professor pode solicitar uma **defesa oral curta** para confirmar autoria.

---

## 4. Cronograma

| Tempo | Etapa | Entrega parcial |
| :---: | :--- | :--- |
| 0-5 min | Abertura, identificação e verificação do snapshot | Linha de base |
| 5-20 min | **Missão 1** - DNS do `CLI02` e ingresso no domínio | Prints 1-3 |
| 20-35 min | **Missão 2** - Zona reversa, PTR e CNAME | Prints 4-5 |
| 35-55 min | **Missão 3** - OUs, grupos, usuários e contas de computador | Prints 6-8 |
| 55-75 min | **Missão 4** - DHCP: escopo, opções, reserva e concessão | Prints 9-11 |
| 75-90 min | **Missão 5** - Compartilhamento, NTFS, cota e triagem | Prints 12-14 |
| 90-110 min | **Missão 6** - GPO e testes integrados com Ana e Bruno | Prints 15-18 |
| 110-118 min | Fechamento, matriz de testes e bilhete de saída | PDF + bilhete |
| 118-120 min | Entrega | PDF |

> **Gestão de tempo:** se uma missão travar, registre o erro, siga para a próxima e volte depois. Uma missão incompleta vale menos do que várias missões concluídas.

---

## 5. Missão 0 - Verificação da linha de base (5 min)

No `DC01`, confirme e registre:

1. `hostname` → deve retornar `DC01`.
2. `ipconfig /all` → IP `192.168.10.2`, máscara `255.255.255.0`, gateway `192.168.10.1` e **DNS `127.0.0.1`**.
3. `Get-ADDomain` → domínio `nexatech.local`.
4. No **Gerenciador do Servidor**, confirme as funções **AD DS**, **DNS**, **DHCP** e **File Server Resource Manager** instaladas.
5. Confira data, hora e fuso horário. O horário do `DC01` e do `CLI02` deve estar compatível (Kerberos depende disso).

**Print 1:** `ipconfig /all` do `DC01` + saída de `Get-ADDomain`.

> Se o `DC01` estiver com DNS diferente de `127.0.0.1`, corrija antes de continuar. Um controlador de domínio precisa apontar para o próprio DNS.

---

## 6. Missão 1 - DNS do cliente e ingresso do `CLI02` (15 min)

No `CLI02`:

1. Abra `ncpa.cpl` → adaptador → **Propriedades** → **IPv4** e configure:
   - IP: `192.168.10.101`
   - Máscara: `255.255.255.0`
   - Gateway: `192.168.10.1`
   - **DNS preferencial: `192.168.10.2`**
2. Teste a resolução antes de ingressar:

```cmd
ping 192.168.10.2
nslookup nexatech.local
nslookup -type=SRV _ldap._tcp.dc._msdcs.nexatech.local
w32tm /resync
```

3. Abra `sysdm.cpl` → **Nome do Computador** → **Alterar** → **Domínio** e digite `nexatech.local`.
4. Autentique com `NEXATECH\Administrador` e a senha do domínio.
5. Aguarde **"Bem-vindo ao domínio nexatech.local"**, reinicie e entre com `NEXATECH\Administrador`.
6. Valide:

```cmd
whoami /fqdn
echo %USERDOMAIN%
```

**Print 2:** IPv4 do `CLI02` com DNS `192.168.10.2` e a saída de `nslookup nexatech.local`.  
**Print 3:** mensagem de boas-vindas ao domínio e `whoami /fqdn` mostrando `nexatech.local`.

> Se aparecer "domínio não encontrado", verifique primeiro o **DNS preferencial** e a rede `rede-nexatech`. Não tente ingresar com DNS público.

---

## 7. Missão 2 - Zona reversa, PTR e CNAME (15 min)

No `DC01`, abra **Gerenciador do DNS** (`dnsmgmt.msc`):

1. Crie a **zona de pesquisa reversa** para a rede `192.168.10.0/24`:
   - Nome: `10.168.192.in-addr.arpa`
   - Tipo: **primária**, **integrada ao Active Directory**, atualizações dinâmicas seguras.
2. Confirme ou crie o registro **PTR** do `DC01`:
   - `192.168.10.2` → `dc01.nexatech.local`
3. Na zona direta `nexatech.local`, crie um **CNAME**:
   - Nome: `intranet`
   - Destino: `dc01.nexatech.local`
4. Teste no `CLI02`:

```cmd
nslookup 192.168.10.2
nslookup intranet.nexatech.local
```

**Print 4:** zona reversa `10.168.192.in-addr.arpa` com o PTR do `DC01`.  
**Print 5:** CNAME `intranet` e as duas consultas `nslookup` com resposta correta.

> A zona reversa não é obrigatória para o domínio funcionar, mas é essencial para diagnóstico, auditoria e logs legíveis. O PTR transforma IP em nome; o CNAME cria um apelido para o servidor.

---

## 8. Missão 3 - OUs, grupos, usuários e contas de computador (20 min)

No `DC01`, abra **Active Directory Users and Computers** (`dsa.msc`) e crie:

```text
nexatech.local
└── NexaTech
    ├── Comercial
    ├── Suporte
    └── Estacoes
```

1. Crie os grupos globais de segurança:
   - `GG_Comercial` dentro da OU `Comercial`;
   - `GG_Suporte` dentro da OU `Suporte`.
2. Crie os usuários:

| Usuário | Nome completo | OU | Grupo | Senha |
| :--- | :--- | :--- | :--- | :--- |
| `ana.comercial` | Ana Souza | Comercial | `GG_Comercial` | `Senha@2026` |
| `bruno.suporte` | Bruno Lima | Suporte | `GG_Suporte` | `Senha@2026` |

3. Associe cada usuário ao grupo correto pela aba **Membro de → Adicionar**.
4. Mova as contas de computador `CLI01` e `CLI02` da pasta padrão `Computers` para `NexaTech/Estacoes`.

**Print 6:** árvore de OUs com os grupos e os dois usuários.  
**Print 7:** propriedades de `ana.comercial` mostrando UPN e a aba **Membro de** com `GG_Comercial`.  
**Print 8:** OU `Estacoes` com `CLI01` e `CLI02`.

> Usuário não é grupo: a **OU organiza** e permite aplicar GPO; o **grupo concede permissão**. Ana precisa estar em `GG_Comercial` para acessar a pasta do Comercial.

---

## 9. Missão 4 - DHCP: escopo, opções, reserva e concessão (20 min)

No `DC01`, abra o console **DHCP** (`dhcpmgmt.msc`):

1. **Autorize** o servidor DHCP no Active Directory:
   - botão direito em `dc01.nexatech.local` → **Autorizar**;
   - atualize o console e confirme o ícone verde.
2. Crie o escopo `NexaTech-LAN`:
   - Faixa: `192.168.10.110` a `192.168.10.199`
   - Máscara: `255.255.255.0`
   - Exclusão: `192.168.10.110` a `192.168.10.119`
   - Concessão: `1 dia`
3. Configure as opções do escopo:
   - **003 Roteador:** `192.168.10.1`
   - **006 Servidor DNS:** `192.168.10.2`
   - **015 Nome de domínio:** `nexatech.local`
4. Crie uma **reserva** para a impressora do Comercial:
   - Nome: `IMPRESSORA-COMERCIAL`
   - MAC: `08-00-27-1A-2B-3C`
   - IP: `192.168.10.150`
5. **Ative** o escopo.
6. No `CLI02`, mude o adaptador para **Obter um endereço IP automaticamente** e **Obter DNS automaticamente**, depois execute:

```cmd
ipconfig /release
ipconfig /renew
ipconfig /all
```

7. Confirme no `CLI02`:
   - IP concedido dentro da faixa (fora da exclusão);
   - gateway `192.168.10.1`;
   - DNS `192.168.10.2`;
   - sufixo `nexatech.local`;
   - servidor DHCP `192.168.10.2`.

**Print 9:** escopo ativo com faixa, exclusão e opções 003/006/015.  
**Print 10:** reserva `IMPRESSORA-COMERCIAL` com MAC e IP `192.168.10.150`.  
**Print 11:** `ipconfig /all` do `CLI02` mostrando IP, gateway, DNS, sufixo e servidor DHCP.

> Um DHCP com DNS errado quebra a autenticação de todos os clientes, mesmo que o IP esteja correto. A opção **006** é tão importante quanto a faixa de endereços.

---

## 10. Missão 5 - Compartilhamento, NTFS, cota e triagem (15 min)

No `DC01`:

1. Crie a pasta `D:\Compartilhamento\Comercial`.
2. Compartilhe com o nome `Comercial`:
   - **Compartilhamento Avançado** → **Compartilhar esta pasta**;
   - em **Permissões**, remova `Todos` e adicione `GG_Comercial` com **Alterar**.
3. Na aba **Segurança** (NTFS):
   - mantenha `SYSTEM` e `Administradores` com controle total;
   - remova permissões herdadas de `Usuários` se necessário;
   - adicione `GG_Comercial` com **Modificar**.
4. No **Gerenciador de Recursos do Servidor de Arquivos** (FSRM):
   - crie uma **cota rígida de 200 MB** em `D:\Compartilhamento\Comercial`;
   - crie uma **triagem de arquivos** bloqueando áudio e vídeo (`*.mp3`, `*.mp4`, `*.avi`, `*.mkv`).
5. Confirme que somente `GG_Comercial` (e administradores) têm acesso.

**Print 12:** permissões de compartilhamento com `GG_Comercial` e sem `Todos`.  
**Print 13:** permissões NTFS com `GG_Comercial` em **Modificar**.  
**Print 14:** cota rígida de `200 MB` e regra de triagem ativas.

> Quando as permissões de compartilhamento e NTFS são diferentes, vale a **mais restritiva**. Liberar apenas no SMB e esquecer o NTFS (ou o contrário) é o erro mais comum.

---

## 11. Missão 6 - GPO e testes integrados (20 min)

No `DC01`, abra **Gerenciamento de Política de Grupo** (`gpmc.msc`):

1. Crie a GPO `GPO-Comercial-Padrao` e **vincule à OU `Comercial`**.
2. Configure o mapeamento de unidade:
   - **Configuração do Usuário → Preferências → Configurações do Windows → Mapeamentos de Unidade**;
   - Ação: **Criar**;
   - Unidade: `Z:`;
   - Local: `\\DC01\Comercial`;
   - Rótulo: `Comercial`;
   - marque **Reconectar**.
3. Configure o bloqueio de tela:
   - **Configuração do Usuário → Políticas → Modelos Administrativos → Painel de Controle → Personalização**;
   - **Habilitar proteção de tela:** habilitado;
   - **Tempo limite da proteção de tela:** `600` segundos;
   - **Proteger a proteção de tela com senha:** habilitado.
4. Faça os testes no `CLI01`.

### 11.1 Teste positivo - Ana (Comercial)

1. Entre como `NEXATECH\ana.comercial` (senha `Senha@2026`).
2. Execute `gpupdate /force` e confira:

```cmd
gpresult /r /scope:user
```

3. Abra `\\DC01\Comercial`, crie o arquivo `evidencia-ana.txt` e confira a unidade `Z:`.
4. Teste a triagem: crie um arquivo `.mp3` na área de trabalho e tente copiar para `Z:`. Deve ser **bloqueado**.
5. Teste a cota: crie um arquivo de 220 MB na área de trabalho e tente copiar para `Z:`. Deve ser **bloqueado**.

```cmd
echo teste > %TEMP%\teste.mp3
fsutil file createnew %TEMP%\grande.bin 220000000
```

> Se o arquivo `grande.bin` já existir, apague antes ou use outro nome.

**Print 15:** `gpresult` mostrando `GPO-Comercial-Padrao` e a unidade `Z:` aberta.  
**Print 16:** arquivo criado em `\\DC01\Comercial` e bloqueio do `.mp3`/arquivo grande.

### 11.2 Teste negativo - Bruno (Suporte)

1. Saia e entre como `NEXATECH\bruno.suporte` (senha `Senha@2026`).
2. Execute `gpupdate /force` e confira `gpresult /r /scope:user`: a GPO do Comercial **não** deve aparecer.
3. Tente abrir `\\DC01\Comercial`: o acesso deve ser **negado**.
4. Confirme que a unidade `Z:` **não** foi mapeada.

**Print 17:** `gpresult` do Bruno sem a GPO do Comercial e sem a unidade `Z:`.  
**Print 18:** Bruno recebendo acesso negado em `\\DC01\Comercial`.

> A GPO está vinculada à OU `Comercial`. Ana está nessa OU; Bruno está em `Suporte`. Por isso a política deve funcionar para Ana e **não** para Bruno. Se o Bruno receber a política, verifique o vínculo da GPO e a filtragem de segurança.

---

## 12. Entregáveis

Entregue **um PDF único** com:

| # | Evidência | O que comprova |
| :---: | :--- | :--- |
| 1 | `ipconfig /all` do `DC01` + `Get-ADDomain` | Linha de base e domínio |
| 2 | IPv4 do `CLI02` + `nslookup nexatech.local` | DNS do cliente corrigido |
| 3 | Boas-vindas ao domínio + `whoami /fqdn` | Ingresso concluído |
| 4 | Zona reversa com PTR do `DC01` | DNS reverso |
| 5 | CNAME `intranet` + consultas | Resolução direta e apelido |
| 6 | Árvore de OUs, grupos e usuários | Estrutura do AD |
| 7 | Propriedades de Ana com UPN e grupo | Conta e associação corretas |
| 8 | OU `Estacoes` com `CLI01` e `CLI02` | Contas de computador organizadas |
| 9 | Escopo DHCP com faixa, exclusão e opções | Configuração do DHCP |
| 10 | Reserva da impressora | Reserva por MAC |
| 11 | `ipconfig /all` do `CLI02` com lease | Concessão real do DHCP |
| 12 | Permissões SMB com `GG_Comercial` | Compartilhamento por grupo |
| 13 | Permissões NTFS com `GG_Comercial` | Segurança de arquivos |
| 14 | Cota rígida + triagem | Governança de arquivos |
| 15 | `gpresult` da Ana + unidade `Z:` | GPO aplicada |
| 16 | Testes de quota e triagem | Bloqueios funcionando |
| 17 | `gpresult` do Bruno sem a GPO | Escopo correto da GPO |
| 18 | Bruno com acesso negado | Permissão restrita |

### Matriz de testes

Preencha com **OK**, **negado** ou a mensagem observada.

| Teste | Resultado esperado | Obtido |
| :--- | :--- | :--- |
| DNS do `CLI02` | `192.168.10.2` | |
| `nslookup nexatech.local` | IP do `DC01` | |
| Ingresso do `CLI02` | Boas-vindas ao domínio | |
| `whoami /fqdn` no `CLI02` | `...@nexatech.local` | |
| `nslookup 192.168.10.2` | `dc01.nexatech.local` | |
| `nslookup intranet.nexatech.local` | IP do `DC01` | |
| `CLI02` com DHCP | IP na faixa, DNS e sufixo corretos | |
| Ana em `\\DC01\Comercial` | Acesso permitido | |
| Bruno em `\\DC01\Comercial` | Acesso negado | |
| Ana copia `.mp3` | Bloqueado pela triagem | |
| Ana copia arquivo > 200 MB | Bloqueado pela cota | |
| Ana recebe `Z:` | Unidade mapeada | |
| Bruno recebe `Z:` | Unidade ausente | |

### Checklist de conclusão

- [ ] `DC01` com IP fixo, DNS `127.0.0.1` e domínio `nexatech.local` válido;
- [ ] `CLI02` com DNS `192.168.10.2`, ingressado e autenticando;
- [ ] zona reversa `10.168.192.in-addr.arpa` com PTR do `DC01`;
- [ ] CNAME `intranet` resolvendo para o `DC01`;
- [ ] OUs `NexaTech/Comercial`, `Suporte` e `Estacoes` criadas;
- [ ] grupos `GG_Comercial` e `GG_Suporte` com os usuários corretos;
- [ ] `CLI01` e `CLI02` na OU `Estacoes`;
- [ ] escopo DHCP ativo, autorizado, com opções 003/006/015 e reserva;
- [ ] `CLI02` recebendo IP, gateway, DNS e sufixo via DHCP;
- [ ] pasta `Comercial` com SMB e NTFS liberados para `GG_Comercial`;
- [ ] cota rígida e triagem de arquivos funcionando;
- [ ] GPO vinculada à OU `Comercial`, com `Z:` e bloqueio de tela;
- [ ] Ana acessa e recebe a GPO; Bruno é negado e não recebe a GPO;
- [ ] PDF com as 18 evidências e a matriz de testes preenchida.

---

## 13. Critérios de avaliação

| Critério | Pontos | Como comprovar |
| :--- | :---: | :--- |
| **Missão 1** - DNS do cliente e ingresso | 15 | DNS correto, `nslookup`, boas-vindas e `whoami /fqdn` |
| **Missão 2** - Zona reversa, PTR e CNAME | 10 | Zona `10.168.192.in-addr.arpa`, PTR e CNAME com testes |
| **Missão 3** - OUs, grupos e usuários | 20 | Árvore de OUs, grupos, UPN, associação e contas de computador |
| **Missão 4** - DHCP | 20 | Escopo, exclusão, opções, reserva, autorização e lease real |
| **Missão 5** - Arquivos e FSRM | 15 | SMB, NTFS, cota rígida e triagem |
| **Missão 6** - GPO e testes integrados | 10 | GPO vinculada à OU, `Z:`, `gpresult` e testes positivo/negativo |
| **Evidências e relatório** | 5 | PDF organizado, prints com contexto e matriz preenchida |
| **Bilhete de saída** | 5 | Respostas corretas e justificadas |
| **Total** | **100** | |

### Critérios de aceite mínimos

A prova é considerada **incompleta** se faltar qualquer item abaixo. Nesse caso, a nota final fica limitada a **60%**, mesmo que os prints existam:

1. `CLI02` ingressado no domínio e autenticando com conta de domínio;
2. `CLI02` recebendo concessão real do DHCP com DNS correto;
3. Ana acessando a pasta e Bruno sendo negado;
4. GPO aplicada para Ana e não aplicada para Bruno.

> O professor pode ajustar os pesos, mantendo a soma em 100 pontos. A rubrica qualitativa abaixo ajuda em casos de empate ou defesa oral.

### Rubrica qualitativa

| Dimensão | Insuficiente (0-5) | Em desenvolvimento (6-7) | Esperado (8-9) | Excelente (10) |
| :--- | :--- | :--- | :--- | :--- |
| **Domínio e DNS** | Cliente não ingressa ou DNS errado | Ingresa, mas com falhas de resolução | Ingresso e resolução direta/reversa corretos | Diagnostica e explica a dependência DNS → AD |
| **AD e governança** | Objetos fora das OUs ou sem grupos | Estrutura parcial | OUs, grupos e usuários corretos | Estrutura padronizada e pronta para novas GPOs |
| **DHCP** | Escopo inativo ou opções erradas | Escopo ativo, mas sem reserva/teste | Faixa, opções, reserva e lease corretos | Explica DORA e riscos de opção 006 errada |
| **Arquivos** | Sem compartilhamento ou permissão ampla | Compartilha, mas sem quota/triagem | SMB + NTFS + cota + triagem corretos | Aplica menor privilégio e testa negativamente |
| **GPO** | Não aplica ou aplica no escopo errado | Aplica, mas sem teste negativo | GPO correta e testes positivo/negativo | Explica herança, escopo e filtragem |
| **Evidências** | Prints sem contexto | Relatório incompleto | PDF organizado e reproduzível | Documento profissional, com decisões e limitações |

---

## 14. Bilhete de saída (5 min)

Responda em até 5 linhas cada:

1. Por que o `CLI02` não conseguia ingressar no domínio com DNS `8.8.8.8`?
2. O DHCP entrega IP, gateway e DNS. Por que a opção **006** é crítica para o domínio?
3. Por que o Bruno, mesmo sendo usuário de domínio, não recebe a GPO nem acessa a pasta do Comercial?
4. Qual é a diferença entre uma **cota rígida** do FSRM e uma **cópia de sombra (VSS)**? Por que o VSS não substitui um backup?

---

## 15. Se algo falhar

| Sintoma | Verificação | Correção |
| :--- | :--- | :--- |
| "Domínio não encontrado" | DNS do cliente e rede `rede-nexatech` | Configurar DNS `192.168.10.2` e conferir a rede interna |
| Login de domínio recusado | Senha, conta habilitada, data/hora | Corrigir senha, habilitar conta e sincronizar `w32tm /resync` |
| Zona reversa não cria | Nome da zona e permissões no DNS | Usar `10.168.192.in-addr.arpa` e conta administrador |
| PTR não aparece | Registro dinâmico ou criação manual | Criar PTR manualmente para `192.168.10.2` |
| `CLI02` recebe `169.254.x.x` | DHCP autorizado, escopo ativo, cliente em DHCP | Autorizar servidor, ativar escopo e `ipconfig /renew` |
| Ana não acessa a pasta | Grupo, SMB e NTFS | Conferir `GG_Comercial` nas duas permissões e refazer logon |
| Bruno acessa a pasta | `Todos` ou `Usuários` ainda liberados | Remover permissões amplas e conferir SMB + NTFS |
| `Z:` não aparece | Vínculo da GPO, OU do usuário, `gpupdate` | Vincular à OU `Comercial`, rodar `gpupdate /force` e refazer logon |
| Cota não bloqueia | Cota rígida e caminho correto | Recriar a cota em `D:\Compartilhamento\Comercial` |
| Triagem não bloqueia | Regra, grupo de arquivos e pasta | Conferir extensões e recriar a regra na pasta correta |

---

## Anexo A - Guia do professor

> **Remover esta seção antes de imprimir a prova do aluno.**

### A.1 Preparação do snapshot `PROVA-B2-BASE`

| Item | Estado inicial |
| :--- | :--- |
| `DC01` | Windows Server com Desktop Experience, nome `DC01`, IP `192.168.10.2`, DNS `127.0.0.1` |
| Domínio | `nexatech.local` já promovido, com DNS integrado ao AD |
| Funções | AD DS, DNS, DHCP e FSRM instaladas |
| `CLI01` | Windows 10, IP `192.168.10.100`, DNS `192.168.10.2`, **já ingressado** no domínio |
| `CLI02` | Windows 10, IP `192.168.10.101`, DNS `8.8.8.8`, **fora do domínio** |
| Rede | As duas VMs na rede interna `rede-nexatech` |
| DNS | Sem zona reversa e sem CNAME `intranet` |
| DHCP | Função instalada, servidor **não autorizado** e **sem escopo** |
| Arquivos | Sem pasta `Comercial`, sem share, sem cota e sem triagem |
| GPO | Sem GPO `GPO-Comercial-Padrao` |
| Horário | `DC01` e clientes sincronizados |

Antes da prova, valide no `DC01`:

```powershell
hostname
ipconfig /all
Get-ADDomain
Get-Service ADWS, DNS, DHCPServer
dcdiag /test:dns
```

E no `CLI01`:

```cmd
whoami /fqdn
nslookup nexatech.local
```

### A.2 Materiais de apoio

- Deixe no `CLI01` ou em uma pasta compartilhada um arquivo pequeno `teste.mp3` (pode ser um `.txt` renomeado) para o teste de triagem.
- Para o teste de cota, o aluno pode criar o arquivo com `fsutil file createnew`; não é necessário fornecer arquivo grande.
- Tenha em mãos o MAC fictício da impressora: `08-00-27-1A-2B-3C`.
- Se a turma tiver apenas um cliente, use o `CLI01` para ingresso/GPO e valide o DHCP ao final, trocando o adaptador para DHCP. Nesse caso, o teste negativo do Bruno pode ser feito por `runas` ou em uma segunda sessão.

### A.3 Gabarito rápido

| Item | Valor esperado |
| :--- | :--- |
| DNS do `CLI02` | `192.168.10.2` |
| `nslookup nexatech.local` | `192.168.10.2` |
| SRV do domínio | `_ldap._tcp.dc._msdcs.nexatech.local` → `DC01` |
| Zona reversa | `10.168.192.in-addr.arpa` |
| PTR do `DC01` | `2.10.168.192.in-addr.arpa` → `dc01.nexatech.local` |
| CNAME | `intranet.nexatech.local` → `dc01.nexatech.local` |
| OUs | `OU=NexaTech` com `Comercial`, `Suporte`, `Estacoes` |
| Grupos | `GG_Comercial`, `GG_Suporte` (global, segurança) |
| Usuários | `ana.comercial`, `bruno.suporte` com UPN `@nexatech.local` |
| Escopo DHCP | `192.168.10.110`-`192.168.10.199`, exclusão `.110`-`.119` |
| Opções DHCP | `003=192.168.10.1`, `006=192.168.10.2`, `015=nexatech.local` |
| Reserva | `08-00-27-1A-2B-3C` → `192.168.10.150` |
| Share | `\\DC01\Comercial`, `GG_Comercial` = Alterar |
| NTFS | `GG_Comercial` = Modificar; remover `Todos`/`Usuários` |
| Cota | Rígida, `200 MB`, em `D:\Compartilhamento\Comercial` |
| Triagem | `*.mp3`, `*.mp4`, `*.avi`, `*.mkv` bloqueados |
| GPO | `GPO-Comercial-Padrao` vinculada à OU `Comercial` |
| Unidade | `Z:` → `\\DC01\Comercial` |
| Bloqueio de tela | `600` segundos, com senha |

Comandos úteis para conferir:

```powershell
Get-ADOrganizationalUnit -Filter * | Select-Object Name, DistinguishedName
Get-ADGroupMember -Identity "GG_Comercial"
Get-ADUser -Identity "ana.comercial" -Properties UserPrincipalName, MemberOf
Get-DhcpServerv4Scope
Get-DhcpServerv4OptionValue -ScopeId 192.168.10.0
Get-DhcpServerv4Reservation -ScopeId 192.168.10.0
Get-DhcpServerv4Lease -ScopeId 192.168.10.0
Get-FsrmQuota -Path "D:\Compartilhamento\Comercial"
Get-FsrmFileScreen -Path "D:\Compartilhamento\Comercial"
Get-GPO -Name "GPO-Comercial-Padrao"
```

```cmd
gpresult /r /scope:user
gpresult /h %TEMP%\gpresult.html
```

### A.4 Variação B (anti-cópia)

Para uma segunda turma ou prova de segunda chamada, troque os valores:

| Item | Versão A | Versão B |
| :--- | :--- | :--- |
| Domínio | `nexatech.local` | `horizonte.local` |
| Servidor | `DC01` / `192.168.10.2` | `HZ-DC01` / `10.20.30.10` |
| Clientes | `CLI01` `.100`, `CLI02` `.101` | `HZ-CLI01` `.50`, `HZ-CLI02` `.51` |
| Gateway | `192.168.10.1` | `10.20.30.1` |
| OUs | `NexaTech` > `Comercial`, `Suporte`, `Estacoes` | `Horizonte` > `Comercial`, `Suporte`, `Estacoes` |
| Usuários | `ana.comercial`, `bruno.suporte` | `rafael.comercial`, `camila.suporte` |
| Zona reversa | `10.168.192.in-addr.arpa` | `30.20.10.in-addr.arpa` |
| Escopo DHCP | `192.168.10.110`-`199` | `10.20.30.110`-`199` |
| Reserva | `.150` | `.150` |
| Cota | `200 MB` | `300 MB` |
| GPO | `GPO-Comercial-Padrao` | `GPO-Comercial-Padrao` |

### A.5 Modo diagnóstico (opcional)

Em vez de uma base limpa, o professor pode plantar falhas e pedir que o aluno **diagnostique e corrija**, registrando causa e evidência. Sugestões:

| Falha plantada | O que o aluno deve perceber | Correção esperada |
| :--- | :--- | :--- |
| `DC01` com DNS preferencial `8.8.8.8` | `dcdiag`/`nslookup` falham; clientes não encontram o domínio | Alterar para `127.0.0.1` |
| Opção DHCP 006 com `8.8.8.8` | Cliente recebe IP, mas não resolve o domínio | Corrigir para `192.168.10.2` e renovar o lease |
| GPO vinculada ao domínio em vez da OU `Comercial` | Bruno também recebe a política | Re-vincular à OU `Comercial` |
| Share com `Todos` = Controle total | Bruno acessa a pasta | Remover `Todos` e liberar apenas `GG_Comercial` |
| Cota configurada como **suave** em vez de rígida | Aluno envia arquivo acima do limite e nada bloqueia | Recriar como cota **rígida** |

> Nesse modo, acrescente 10 a 15 minutos ao cronograma ou reduza a Missão 5. O foco deixa de ser "montar" e passa a ser "diagnosticar".

### A.6 Depois da prova

1. Recolher os PDFs e o bilhete de saída.
2. Reverter as VMs para o snapshot `PROVA-B2-BASE` antes da próxima turma.
3. Se necessário, conferir autoria por defesa oral curta (2-3 min por aluno).
4. Registrar as dificuldades mais comuns para retomar no Bloco 3.

---

## Anexo B - Checklist do professor

- [ ] Snapshot `PROVA-B2-BASE` testado e revertido;
- [ ] `DC01` com domínio, DNS, DHCP e FSRM instalados;
- [ ] `CLI01` ingressado; `CLI02` fora do domínio com DNS `8.8.8.8`;
- [ ] Sem zona reversa, sem CNAME, sem escopo DHCP, sem share e sem GPO;
- [ ] Rede `rede-nexatech` configurada nas duas VMs;
- [ ] Horário sincronizado;
- [ ] MAC fictício da impressora disponível;
- [ ] Arquivo `teste.mp3` de apoio disponível;
- [ ] Folha de prova impressa ou publicada;
- [ ] Critérios de aceite mínimos combinados com a turma;
- [ ] Plano de contingência para falha de VM (snapshot alternativo ou dupla).

---

> **Referências:** [Resumo do Bloco 2](resumo/README.md) · [Questionário das Aulas 08-15](../../questionarios/questionario-aulas-08-15.md) · [Atividade integradora da Aula 11](aula11/atividades/atividade_integradora.md) · [Recuperação](../../recuperacao/README.md)
