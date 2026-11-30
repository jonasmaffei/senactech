# Desafio --- Aulas 10 e 11: ingresso no domínio e governança do Active Directory

## 1. Identificação

- **Tema:** Ingresso de clientes no domínio e organização do Active Directory
- **UC:** UC7 --- Sistemas Operacionais de Redes Locais (Servidores)
- **Aulas-base:** Aula 10 (controlador de domínio e ingresso de clientes) e Aula 11 (OUs, grupos e usuários)
- **Bloco:** 2 --- Windows Server
- **Ambiente:** Oracle VM VirtualBox, rede interna `rede-nexatech`
- **Sistemas:** Windows Server (DC01) e Windows 10 (CLI01 e CLI02)
- **Modalidade:** Desafio prático em dupla, com defesa individual
- **Carga sugerida:** 4 a 6 horas (2 encontros)
- **Pré-requisito:** domínio `nexatech.local` já promovido no DC01 (Aula 09)

> **Domínio:** `nexatech.local`
> **Controlador:** `DC01`
> **Clientes:** `CLI01` e `CLI02`

---

## 2. Contexto do desafio

A NexaTech já possui o domínio `nexatech.local` e o controlador `DC01` funcionando. O problema agora é operacional:

- os computadores dos setores ainda usam contas locais;
- os clientes `CLI01` e `CLI02` não autenticam no domínio;
- os usuários estão espalhados em contas locais, sem padrão;
- não existe uma estrutura de OUs que represente a empresa;
- a equipe de TI não tem delegação para apoiar os setores;
- qualquer ação administrativa depende da senha do Administrador do domínio.

Sua equipe foi acionada para concluir a integração dos clientes e organizar a governança do Active Directory, entregando um ambiente pronto para receber políticas e permissões nas próximas aulas.

---

## 3. Missão

Você e sua dupla devem entregar:

1. `CLI01` e `CLI02` ingressados no domínio `nexatech.local`;
2. login de usuários de domínio validado nos dois clientes;
3. estrutura de OUs da NexaTech criada e organizada;
4. grupos globais e usuários de domínio criados nos setores corretos;
5. contas de computador movidas para a OU `Computadores`;
6. delegação de controle na OU `Secretaria` para o suporte de TI;
7. testes positivos e negativos de acesso documentados;
8. relatório com evidências reproduzíveis.

> **Regra de ouro:** não basta o login funcionar. Outra pessoa deve conseguir refazer o ambiente seguindo o seu relatório, e você deve saber explicar cada decisão.

---

## 4. Objetivos de aprendizagem

### Da Aula 10

- configurar o DNS dos clientes para apontar ao DC01;
- testar a resolução do domínio e dos registros SRV;
- ingressar clientes Windows 10 no domínio;
- validar a conta de computador no Active Directory;
- realizar o primeiro logon com credencial de domínio;
- diagnosticar falhas de ingresso e autenticação;
- verificar a aplicação da GPO padrão do domínio.

### Da Aula 11

- criar a árvore de OUs da NexaTech;
- criar grupos globais de segurança por setor;
- criar usuários de domínio com UPN padronizada;
- associar usuários aos grupos corretos;
- mover objetos para as OUs adequadas;
- delegar controle com o menor privilégio;
- validar a delegação com testes positivos e negativos;
- documentar a estrutura e as decisões de governança.

---

## 5. Cenário e topologia

| VM | Sistema | Papel | IP sugerido | DNS preferencial |
| :--- | :--- | :--- | :--- | :--- |
| **DC01** | Windows Server | AD DS e DNS | `192.168.10.2` | `127.0.0.1` |
| **CLI01** | Windows 10 | Cliente do domínio | `192.168.10.100` | `192.168.10.2` |
| **CLI02** | Windows 10 | Cliente do domínio | `192.168.10.101` | `192.168.10.2` |

> **Ajuste ao laboratório:** se o seu DC01 usar outro IP (por exemplo, `192.168.10.10`), use o mesmo endereço em todas as etapas e registre a decisão. O ponto crítico é: **os clientes devem usar o DC01 como DNS**, nunca o roteador ou um DNS público.

### Estrutura organizacional esperada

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

### Grupos e usuários esperados

| OU | Grupo global | Usuário | UPN |
| :--- | :--- | :--- | :--- |
| Financeiro | `GG_Financeiro` | `ana.financeiro` | `ana.financeiro@nexatech.local` |
| Gerencia | `GG_Gerencia` | `helena.gerencia` | `helena.gerencia@nexatech.local` |
| Secretaria | `GG_Secretaria` | `carlos.secretaria` | `carlos.secretaria@nexatech.local` |
| TI | `GG_TI` | `marcos.suporte` | `marcos.suporte@nexatech.local` |

> Use senhas de laboratório, como `Senha@123`, e não reutilize senhas pessoais. Registre no relatório que o ambiente é didático e isolado.

---

## 6. Regras do desafio

1. Trabalhe em dupla, mas **cada integrante deve executar e explicar todas as fases**.
2. Crie snapshots antes das fases críticas: `Fase1_Base`, `Fase3_CLI01_Join`, `Fase6_AD_Estruturado`.
3. Não use o Administrador do domínio para a operação rotineira: a delegação existe para isso.
4. Toda alteração relevante precisa de evidência: print, saída de comando ou configuração exportada.
5. Não desative o firewall do DC01 de forma permanente; libere somente o necessário.
6. O prazo e o formato de entrega são definidos pelo docente; a rubrica da seção 13 é a referência.
7. O relatório deve distinguir claramente **o que foi feito**, **por que foi feito** e **como foi validado**.

---

## 7. Fases do desafio

### Fase 1 --- Linha de base e saúde do domínio

**Objetivo:** confirmar que o DC01 está pronto antes de ingressar os clientes.

No DC01, execute:

```powershell
hostname
ipconfig /all
nltest /dsgetdc:nexatech.local
dcdiag /test:dns
Get-ADDomain
Get-ADDomainController
```

Confirme:

- o servidor se chama `DC01`;
- o IP é estático e o DNS aponta para `127.0.0.1`;
- o domínio é `nexatech.local`;
- o teste de DNS não apresenta falhas críticas.

Crie o snapshot `Snapshot_Fase1_Base`.

**Evidência:** saídas de `ipconfig /all`, `nltest` e `dcdiag`.

---

### Fase 2 --- Preparar o CLI01 para o ingresso

**Objetivo:** garantir que o cliente encontra o domínio antes de tentar ingressar.

No `CLI01`:

1. Configure o IP estático e o DNS preferencial `192.168.10.2`.
2. Teste a conectividade e a resolução:

```cmd
ping 192.168.10.2
nslookup nexatech.local
nslookup -type=SRV _ldap._tcp.dc._msdcs.nexatech.local
```

3. Sincronize o relógio (diferença de horário quebra o Kerberos):

```cmd
w32tm /resync
```

4. Registre o estado antes do ingresso:

```cmd
hostname
whoami
systeminfo | findstr /i "domain"
```

**Critérios de aceite:**

- [ ] `ping` responde;
- [ ] `nslookup nexatech.local` retorna o IP do DC01;
- [ ] a consulta SRV retorna o registro do controlador;
- [ ] o relógio está sincronizado.

> **Diagnóstico rápido:** se o `nslookup` falhar, não tente ingressar no domínio. Corrija o DNS primeiro. Sem DNS correto, o ingresso não funciona.

**Evidência:** prints dos comandos e da configuração de rede.

---

### Fase 3 --- Ingressar o CLI01 e validar o primeiro logon

**Objetivo:** integrar o primeiro cliente e comprovar a autenticação de domínio.

#### 3.1 Ingresso pela interface gráfica

1. Pressione `Win + R`, digite `sysdm.cpl` e pressione Enter.
2. Abra a aba **Nome do Computador** → **Alterar**.
3. Em **Membro de**, selecione **Domínio** e digite:

```text
nexatech.local
```

4. Autentique com `NEXATECH\Administrador` e a senha do domínio.
5. Aguarde a mensagem **"Bem-vindo ao domínio nexatech.local"**.
6. Reinicie o computador.

#### 3.2 Ingresso por PowerShell (alternativa)

```powershell
Add-Computer -DomainName "nexatech.local" -Credential (Get-Credential) -Restart -Force
```

#### 3.3 Validar no DC01

```powershell
Get-ADComputer -Identity "CLI01" -Properties DistinguishedName, Enabled
Get-EventLog -LogName Security -InstanceId 4741 -Newest 5
```

> O evento `4741` registra a criação da conta de computador. Se o computador ainda estiver no container padrão `CN=Computers`, ele será movido na Fase 5.

#### 3.4 Validar o primeiro logon no CLI01

1. Na tela de login, escolha **Outro usuário**.
2. Entre com `NEXATECH\Administrador` (ou uma conta de domínio já existente).
3. No CMD, execute:

```cmd
whoami
whoami /fqdn
echo %USERDOMAIN%
gpresult /r /scope:computer
```

**Critérios de aceite:**

- [ ] o ingresso foi concluído sem erro;
- [ ] `whoami /fqdn` mostra `nexatech.local`;
- [ ] `%USERDOMAIN%` retorna `NEXATECH`;
- [ ] `gpresult` mostra a aplicação da política padrão do domínio;
- [ ] a conta `CLI01` existe no AD;
- [ ] snapshot `Snapshot_Fase3_CLI01_Join` criado.

**Evidência:** print da mensagem de boas-vindas, `whoami /fqdn`, `gpresult` e propriedades da conta de computador.

---

### Fase 4 --- Ingressar o CLI02 e validar as contas de computador

**Objetivo:** repetir o processo no segundo cliente e confirmar o registro das duas contas de computador.

1. Repita as Fases 2 e 3 no `CLI02`, usando o IP `192.168.10.101` e o mesmo DNS `192.168.10.2`.
2. Faça o primeiro logon no `CLI02` com a credencial de domínio usada na Fase 3.
3. Confirme no DC01 que as duas contas de computador existem:

```powershell
Get-ADComputer -Filter * | Where-Object { $_.Name -like "CLI*" } |
  Select-Object Name, DistinguishedName, Enabled
```

4. Em cada cliente, colete:

```cmd
whoami /fqdn
whoami /groups
```

**Critérios de aceite:**

- [ ] `CLI02` ingressou no domínio;
- [ ] as duas contas de computador aparecem no AD;
- [ ] o login de domínio funciona nos dois clientes;
- [ ] os erros de ingresso ou login foram registrados com a mensagem exata.

> A autenticação dos usuários setoriais será validada na Fase 6, depois da criação das contas de domínio.

---

### Fase 5 --- Criar a estrutura de OUs e mover as contas de computador

**Objetivo:** organizar o domínio conforme a estrutura da NexaTech.

#### 5.1 Criar as OUs

No DC01, abra `dsa.msc` ou use PowerShell:

```powershell
$Dominio = "DC=nexatech,DC=local"

New-ADOrganizationalUnit -Name "NexaTech" -Path $Dominio -ProtectedFromAccidentalDeletion $true
$Raiz = "OU=NexaTech,$Dominio"

foreach ($ou in "Diretoria","Financeiro","Gerencia","Secretaria","TI","Computadores") {
    New-ADOrganizationalUnit -Name $ou -Path $Raiz -ProtectedFromAccidentalDeletion $true
}
```

#### 5.2 Mover as contas de computador

```powershell
$DestinoComputadores = "OU=Computadores,$Raiz"

Get-ADComputer -Filter 'Name -like "CLI*"' | ForEach-Object {
    Move-ADObject -Identity $_.DistinguishedName -TargetPath $DestinoComputadores
}
```

#### 5.3 Validar

```powershell
Get-ADOrganizationalUnit -Filter * | Select-Object Name, DistinguishedName
Get-ADComputer -Filter * -SearchBase $DestinoComputadores |
  Select-Object Name, DistinguishedName
```

**Critérios de aceite:**

- [ ] a OU `NexaTech` e as seis sub-OUs existem;
- [ ] as OUs estão protegidas contra exclusão acidental;
- [ ] `CLI01` e `CLI02` estão em `NexaTech/Computadores`;
- [ ] nenhum cliente permanece no container padrão `Computers`.

**Evidência:** print da árvore de OUs expandida e da OU `Computadores` com os dois clientes.

---

### Fase 6 --- Criar grupos, usuários e associações

**Objetivo:** substituir o modelo de contas locais por contas de domínio organizadas por setor.

#### 6.1 Criar os grupos globais

```powershell
$Raiz = "OU=NexaTech,DC=nexatech,DC=local"

$grupos = @{
    "GG_Financeiro" = "Financeiro"
    "GG_Gerencia"   = "Gerencia"
    "GG_Secretaria" = "Secretaria"
    "GG_TI"         = "TI"
}

foreach ($g in $grupos.Keys) {
    New-ADGroup `
      -Name $g `
      -SamAccountName $g `
      -GroupScope Global `
      -GroupCategory Security `
      -Path "OU=$($grupos[$g]),$Raiz"
}
```

#### 6.2 Criar os usuários de domínio

Crie cada usuário na OU do seu setor. Exemplo da Ana:

```powershell
$Senha = ConvertTo-SecureString "Senha@123" -AsPlainText -Force

New-ADUser `
  -Name "Ana Financeiro" `
  -GivenName "Ana" `
  -Surname "Financeiro" `
  -SamAccountName "ana.financeiro" `
  -UserPrincipalName "ana.financeiro@nexatech.local" `
  -Path "OU=Financeiro,$Raiz" `
  -AccountPassword $Senha `
  -Enabled $true `
  -ChangePasswordAtLogon $false

Add-ADGroupMember -Identity "GG_Financeiro" -Member "ana.financeiro"
```

Repita o padrão para:

- `helena.gerencia` → `GG_Gerencia`;
- `carlos.secretaria` → `GG_Secretaria`;
- `marcos.suporte` → `GG_TI`.

#### 6.3 Validar a estrutura

```powershell
Get-ADOrganizationalUnit -Filter * | Select-Object Name, DistinguishedName
Get-ADGroup -Filter "Name -like 'GG_*'" | Select-Object Name, GroupScope, GroupCategory

Get-ADUser -Filter * -SearchBase $Raiz -Properties Enabled, UserPrincipalName |
  Select-Object Name, SamAccountName, UserPrincipalName, Enabled

Get-ADGroupMember -Identity "GG_Financeiro"
Get-ADGroupMember -Identity "GG_Gerencia"
Get-ADGroupMember -Identity "GG_Secretaria"
Get-ADGroupMember -Identity "GG_TI"
```

**Critérios de aceite:**

- [ ] os quatro grupos são globais e de segurança;
- [ ] os quatro usuários existem nas OUs corretas;
- [ ] cada usuário pertence ao grupo do seu setor;
- [ ] nenhum usuário foi criado no container padrão `Users`;
- [ ] a UPN de cada usuário segue o padrão `nome.sobrenome@nexatech.local`.

**Evidência:** print da árvore de OUs, propriedades de um usuário e `Get-ADGroupMember` dos quatro grupos.

#### 6.4 Validar o login dos usuários nos dois clientes

Com as contas de domínio criadas, teste a autenticação nos dois clientes. Preencha a matriz com **OK**, **negado** ou a mensagem de erro observada:

| Cliente | `NEXATECH\ana.financeiro` | `NEXATECH\helena.gerencia` | `NEXATECH\carlos.secretaria` | `NEXATECH\marcos.suporte` |
| :---: | :---: | :---: | :---: | :---: |
| **CLI01** | | | | |
| **CLI02** | | | | |

Em cada login bem-sucedido, colete:

```cmd
whoami /fqdn
whoami /groups
```

> Faça pelo menos um login de cada setor em cada cliente. O objetivo é provar que a autenticação centralizada funciona e que os grupos de domínio chegam ao cliente.

**Critérios de aceite:**

- [ ] pelo menos um usuário de cada setor autenticou no `CLI01`;
- [ ] pelo menos um usuário de cada setor autenticou no `CLI02`;
- [ ] `whoami /fqdn` mostra `nexatech.local`;
- [ ] `whoami /groups` lista o grupo global do setor do usuário;
- [ ] os logins negados ou com erro foram registrados com a mensagem exata.

**Evidência:** matriz de login preenchida e saídas de `whoami /fqdn` e `whoami /groups` nos dois clientes.

---

### Fase 7 --- Delegar controle na OU Secretaria

**Objetivo:** permitir que o suporte de TI apoie a Secretaria sem ser Administrador do domínio.

#### 7.1 Configurar a delegação

1. No DC01, abra **Active Directory Users and Computers** (`dsa.msc`).
2. Clique com o botão direito na OU `Secretaria` → **Delegate Control**.
3. Adicione o usuário `marcos.suporte`.
4. Selecione as tarefas:
   - **Reset user passwords and force password change at next logon**;
   - **Read all user information**.
5. Conclua o assistente.

> Se o teste de desbloqueio for exigido pelo docente, pesquise e documente a permissão adicional necessária para `lockoutTime`. O assistente padrão cobre a redefinição de senha; o desbloqueio pode exigir uma delegação complementar. Explique a diferença no relatório.

#### 7.2 Preparar a estação de suporte

No `CLI01`, instale as ferramentas de administração do AD (RSAT) e entre como `NEXATECH\marcos.suporte`:

```powershell
Add-WindowsCapability -Online -Name Rsat.ActiveDirectory.DS-LDS.Tools~~~~0.0.1.0
```

> Se a instalação online não estiver disponível no laboratório, use o pacote de RSAT fornecido pelo professor ou execute os testes de PowerShell a partir de uma estação com as ferramentas instaladas. Registre a alternativa adotada.

#### 7.3 Testar a delegação

Com `marcos.suporte`:

```powershell
# Deve funcionar: usuário da OU Secretaria
Set-ADAccountPassword -Identity "carlos.secretaria" `
  -Reset `
  -NewPassword (ConvertTo-SecureString "NovaSenha@123" -AsPlainText -Force)

# Deve ser negado: usuário de outro setor
Set-ADAccountPassword -Identity "ana.financeiro" `
  -Reset `
  -NewPassword (ConvertTo-SecureString "NovaSenha@123" -AsPlainText -Force)
```

Registre a mensagem de erro do teste negativo.

**Critérios de aceite:**

- [ ] `marcos.suporte` redefine a senha de `carlos.secretaria`;
- [ ] `marcos.suporte` **não** redefine a senha de `ana.financeiro`;
- [ ] o teste negativo apresenta erro de permissão;
- [ ] o escopo da delegação está documentado (OU Secretaria, não o domínio inteiro).

**Evidência:** print do assistente de delegação, do teste positivo e do teste negativo.

---

### Fase 8 --- Auditoria final e organização das evidências

**Objetivo:** provar que o ambiente está íntegro e que a governança funciona.

No DC01:

```powershell
dcdiag /test:dns
Get-ADDomainController
Get-ADComputer -Filter * -SearchBase "OU=Computadores,OU=NexaTech,DC=nexatech,DC=local"
Get-ADUser -Filter * -SearchBase "OU=NexaTech,DC=nexatech,DC=local" -Properties Enabled, LastLogonDate |
  Select-Object Name, SamAccountName, Enabled, LastLogonDate
Get-ADGroupMember -Identity "GG_Financeiro"
```

Nos clientes:

```cmd
whoami /fqdn
gpresult /r /scope:computer
```

Crie o snapshot final `Snapshot_Fase8_AD_OK`.

**Evidência:** auditoria final e checklist preenchido.

---

## 8. Entregáveis

| # | Entregável | Formato | Peso |
| :---: | :--- | :--- | :---: |
| 1 | Evidências de preparação e saúde do DC01 | Prints e comandos | 10% |
| 2 | Ingresso do CLI01 e do CLI02 | Prints e saídas de comando | 20% |
| 3 | Matriz de login dos usuários nos dois clientes | Tabela preenchida | 15% |
| 4 | Estrutura de OUs e contas de computador | Prints e exportação | 15% |
| 5 | Grupos, usuários e associações | Prints e `Get-ADGroupMember` | 15% |
| 6 | Delegação com teste positivo e negativo | Prints e justificativa | 15% |
| 7 | Relatório final e defesa oral | Documento e apresentação | 10% |

> O docente pode ajustar os pesos, mantendo a soma em 100%.

---

## 9. Critérios de aceite do desafio

O desafio é concluído quando:

- [ ] o DC01 está saudável e o domínio responde;
- [ ] `CLI01` e `CLI02` ingressaram no domínio;
- [ ] os clientes usam o DC01 como DNS;
- [ ] os usuários de domínio autenticam nos dois clientes;
- [ ] a árvore de OUs existe e as contas de computador estão em `Computadores`;
- [ ] os grupos globais e usuários existem nas OUs corretas;
- [ ] cada usuário está no grupo do seu setor;
- [ ] a delegação da Secretaria funciona e não vaza para outros setores;
- [ ] o relatório contém causa, execução e evidência de cada fase;
- [ ] cada integrante explica qualquer etapa da solução.

---

## 10. Matriz de testes

### 10.1 Login de domínio

| Cliente | `ana.financeiro` | `helena.gerencia` | `carlos.secretaria` | `marcos.suporte` |
| :---: | :---: | :---: | :---: | :---: |
| **CLI01** | | | | |
| **CLI02** | | | | |

Preencha com **OK**, **negado** ou a mensagem de erro observada.

### 10.2 Delegação de controle

| Ação executada por `marcos.suporte` | `carlos.secretaria` (Secretaria) | `ana.financeiro` (Financeiro) |
| :--- | :---: | :---: |
| Ler informações da conta | | |
| Redefinir senha | | |
| Desbloquear conta (opcional) | | |

> O teste negativo é obrigatório: a delegação deve funcionar **apenas** no escopo concedido.

---

## 11. Plantão de troubleshooting

Registre sintoma, hipótese, causa raiz, correção e teste de confirmação para os incidentes que ocorrerem. Use a tabela como referência:

| Sintoma | Causa provável | Verificação | Correção |
| :--- | :--- | :--- | :--- |
| `nslookup nexatech.local` falha no cliente | DNS aponta para o roteador ou para a internet | `ipconfig /all` | Configurar o DNS para o IP do DC01 |
| Ingresso informa que o domínio não foi encontrado | DNS/SRV incorreto, rede ou firewall | `nslookup -type=SRV _ldap._tcp.dc._msdcs.nexatech.local` | Corrigir DNS, rede e regras de firewall |
| Ingresso retorna acesso negado | Credencial sem permissão ou usuário incorreto | Tentar `NEXATECH\Administrador` | Usar credencial correta e confirmar o domínio |
| Login falha com "relação de confiança" | Conta de computador, canal seguro ou relógio | `Test-ComputerSecureChannel -Verbose` e `w32tm /query /status` | Reparar o canal seguro, sincronizar o relógio ou reingressar |
| Usuário não consegue logar mesmo com senha correta | Conta desabilitada, bloqueada, UPN errada ou teclado | `Get-ADUser ... -Properties Enabled, LockedOut` | Habilitar, desbloquear e conferir a UPN |
| Computador não aparece na OU `Computadores` | Ingressou antes da criação da OU | `Get-ADComputer` | Mover com `Move-ADObject` |
| `marcos.suporte` não redefine senha | Delegação ausente, OU errada ou RSAT não instalado | Abrir `dsa.msc` como marcos e testar | Refazer a delegação no escopo correto |
| GPO padrão não aparece no cliente | Cliente fora do domínio, DNS ou relógio | `gpresult /r` | Corrigir ingresso/DNS e executar `gpupdate /force` |

---

## 12. Comandos de referência

### No DC01

```powershell
nltest /dsgetdc:nexatech.local
dcdiag /test:dns
Get-ADDomain
Get-ADDomainController
Get-ADOrganizationalUnit -Filter *
Get-ADGroup -Filter "Name -like 'GG_*'"
Get-ADUser -Filter * -SearchBase "OU=NexaTech,DC=nexatech,DC=local"
Get-ADComputer -Filter * -SearchBase "OU=Computadores,OU=NexaTech,DC=nexatech,DC=local"
Get-ADGroupMember -Identity "GG_Financeiro"
```

### No cliente

```cmd
nslookup nexatech.local
nslookup -type=SRV _ldap._tcp.dc._msdcs.nexatech.local
w32tm /resync
whoami /fqdn
whoami /groups
echo %USERDOMAIN%
gpresult /r /scope:computer
```

### Ingresso e diagnóstico

```powershell
Add-Computer -DomainName "nexatech.local" -Credential (Get-Credential) -Restart -Force
Test-ComputerSecureChannel -Verbose
Test-ComputerSecureChannel -Repair -Credential "NEXATECH\Administrador"
```

### Delegação

```powershell
Set-ADAccountPassword -Identity "carlos.secretaria" -Reset -NewPassword (ConvertTo-SecureString "NovaSenha@123" -AsPlainText -Force)
Get-ADUser -Identity "carlos.secretaria" -Properties Enabled, LockedOut, PasswordLastSet
Unlock-ADAccount -Identity "carlos.secretaria"
```

---

## 13. Rubrica de avaliação

| Dimensão | Insuficiente (0--5) | Em desenvolvimento (6--7) | Esperado (8--9) | Excelente (10) |
| :--- | :--- | :--- | :--- | :--- |
| **Ingresso e autenticação** | Clientes não ingressam ou login de domínio falha | Ingressam, mas com erros de DNS, horário ou credencial | Dois clientes ingressados e validados | Ingresso reproduzível, com diagnóstico preventivo |
| **Estrutura de OUs** | Objetos no container padrão | Estrutura parcial ou fora do padrão | OUs, computadores e proteções conforme o plano | Estrutura justificada e preparada para GPOs |
| **Grupos e usuários** | Contas incompletas ou sem grupo | Contas criadas, mas com UPN/OU inconsistente | Quatro grupos e quatro usuários corretos | Padrão de nomenclatura documentado e auditável |
| **Delegação** | Não configurada ou ampla demais | Configurada, mas sem teste negativo | Escopo correto e testes positivo/negativo | Menor privilégio comprovado e justificado |
| **Evidências e relatório** | Prints soltos, sem contexto | Relatório incompleto | Relatório claro e reproduzível | Relatório profissional, com decisões e limitações |
| **Defesa oral** | Não explica o que fez | Explica parcialmente | Explica com segurança | Responde a cenários novos e defende trade-offs |

**Conceito final sugerido:** média ponderada dos entregáveis da seção 8, com penalidade de até 20% para evidências ausentes ou não reproduzíveis.

---

## 14. Evidências mínimas

1. `ipconfig /all` do DC01, do CLI01 e do CLI02.
2. `nltest /dsgetdc:nexatech.local`.
3. `dcdiag /test:dns`.
4. `nslookup nexatech.local` e consulta SRV em cada cliente.
5. Mensagem de boas-vindas ao domínio em cada cliente.
6. `whoami /fqdn` e `%USERDOMAIN%` nos dois clientes.
7. Contas `CLI01` e `CLI02` no AD.
8. Árvore de OUs expandida.
9. Contas de computador na OU `Computadores`.
10. `Get-ADGroupMember` dos quatro grupos.
11. Propriedades de um usuário com UPN, OU e grupo.
12. Teste positivo e negativo da delegação.
13. `gpresult /r` mostrando a política padrão.
14. Snapshot final.

---

## 15. Checklist final

- [ ] Snapshot inicial criado.
- [ ] DC01 validado com `nltest` e `dcdiag`.
- [ ] DNS do CLI01 e do CLI02 apontando para o DC01.
- [ ] Resolução do domínio e do SRV validada.
- [ ] Relógio dos clientes sincronizado.
- [ ] CLI01 ingressado no domínio.
- [ ] CLI02 ingressado no domínio.
- [ ] Contas de computador criadas no AD.
- [ ] OUs criadas com proteção contra exclusão.
- [ ] Contas de computador movidas para `Computadores`.
- [ ] Grupos globais criados.
- [ ] Usuários criados nas OUs corretas.
- [ ] Usuários associados aos grupos corretos.
- [ ] Matriz de login preenchida.
- [ ] Delegação da Secretaria configurada.
- [ ] Teste positivo da delegação aprovado.
- [ ] Teste negativo da delegação aprovado.
- [ ] Relatório com evidências organizado.
- [ ] Defesa oral ensaiada.

---

## 16. Desafios extras (opcional)

1. **AGDLP:** projetar grupos locais de domínio (`DL_PastaFinanceiro_RW`) que serão usados nas permissões de arquivos da Aula 14, explicando a relação `GG → DL → permissão`.
2. **Desbloqueio de contas:** pesquisar e implementar a permissão adicional necessária para `marcos.suporte` desbloquear contas da Secretaria sem receber controle total.
3. **Terceiro cliente:** ingressar um `CLI03` e incluí-lo na matriz de testes.
4. **Auditoria de logon:** localizar no DC01 os eventos `4624` (logon) e `4741` (criação de computador) e relacioná-los aos testes.
5. **Script de provisionamento:** criar um script PowerShell que receba nome, setor e senha e crie o usuário na OU e no grupo corretos.
6. **Remoção de conta de computador:** simular a troca de um cliente, removendo a conta antiga e reingressando com o mesmo nome, documentando os riscos.

---

## 17. Questões para reflexão

1. Por que o cliente precisa usar o DC01 como DNS para ingressar no domínio?
2. O que acontece se o cliente apontar para `8.8.8.8`?
3. Qual é a função do registro SRV `_ldap._tcp.dc._msdcs.nexatech.local`?
4. Por que a diferença de horário entre cliente e DC quebra a autenticação?
5. Qual a diferença entre conta local e conta de domínio?
6. O que é a conta de computador e por que ela existe?
7. Por que os usuários devem ser organizados em OUs em vez de ficarem no container padrão?
8. Qual a diferença entre grupo global e grupo local de domínio?
9. Por que a delegação deve ser limitada a uma OU?
10. Como você provaria, com evidências, que a delegação não dá privilégios além do necessário?

---

## 18. Conclusão

Ao concluir este desafio, a NexaTech deixa de depender de contas locais e passa a ter:

- clientes integrados ao domínio e autenticando centralizadamente;
- uma estrutura de OUs que representa a empresa;
- grupos e usuários padronizados;
- contas de computador organizadas;
- delegação de suporte com menor privilégio;
- evidências de que o ambiente funciona e de que os limites de acesso são respeitados.

Esse é o encadeamento das Aulas 10 e 11: **ingressar para autenticar centralizadamente** e **organizar para governar com segurança**.
