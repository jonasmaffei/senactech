# Atividade Integradora - Aulas 09, 10 e 11: do zero ao login no domínio

**Entrega:** relatório individual com prints do domínio criado, cliente ingressado, login de usuário de domínio e pasta compartilhada liberada por grupo do AD.  
**Formato:** individual  
**Carga:** 6 a 8 horas (2 a 3 encontros)  
**Ponto de partida:** duas VMs limpas, sem funções instaladas e sem domínio:
- `DC-HORIZONTE` — Windows Server recém-instalado;
- `EST-01` — Windows 10 recém-instalado.

> **Regra de ouro:** o cliente só entra no domínio se o **DNS preferencial for o IP do controlador**. Apontar para o roteador ou para `8.8.8.8` faz o ingresso e o login falharem, mesmo com a senha correta.

---

## Cenário

A **Horizonte Logística** precisa montar a autenticação centralizada da filial. Não existe domínio nem usuário de rede: tudo será criado nesta atividade.

| VM | Papel | Nome | IP | DNS preferencial |
| :--- | :--- | :--- | :--- | :--- |
| Servidor | AD DS + DNS | `DC-HORIZONTE` | `10.10.50.10` | `127.0.0.1` |
| Cliente | Windows 10 | `EST-01` | `10.10.50.100` | `10.10.50.10` |

- **Domínio:** `horizonte.local`
- **NetBIOS:** `HORIZONTE`
- **Máscara:** `255.255.255.0`
- **Rede interna do VirtualBox:** `rede-horizonte`

---

## Etapa 1 - Preparar o servidor (Aula 09)

No `DC-HORIZONTE`, tudo pela interface do Windows:

1. Abra **Gerenciador do Servidor → Servidor Local**.
2. Em **Nome do computador**, clique em **Alterar** e renomeie para `DC-HORIZONTE`. Reinicie.
3. Abra `ncpa.cpl`, entre nas propriedades do adaptador → **IPv4** e configure:
   - IP: `10.10.50.10`
   - Máscara: `255.255.255.0`
   - **DNS preferencial: `127.0.0.1`**
4. Confira no **Gerenciador do Servidor → Servidor Local** se o nome e o IP estão corretos.

---

## Etapa 2 - Instalar o AD DS e criar o domínio (Aula 09)

Ainda no `DC-HORIZONTE`:

1. Abra **Gerenciador do Servidor → Gerenciar → Adicionar Funções e Recursos**.
2. Marque **Active Directory Domain Services** e conclua a instalação.
3. Clique na **bandeira de notificações** e escolha **Promover este servidor a controlador de domínio**.
4. Selecione **Adicionar uma nova floresta** e informe o domínio `horizonte.local`.
5. Defina a senha de DSRM, mantenha o **DNS** marcado e conclua. O servidor reinicia sozinho.
6. Após reiniciar, entre como `HORIZONTE\Administrador` e abra **Ferramentas → Active Directory Users and Computers** para confirmar que o domínio `horizonte.local` aparece.

---

## Etapa 3 - DNS do cliente e ingresso no domínio (Aula 10)

No `EST-01`:

1. Abra **Configurações do Sistema** (`sysdm.cpl`) e renomeie o computador para `EST-01`. Reinicie.
2. Abra `ncpa.cpl` → adaptador → **Propriedades** → **IPv4** e configure:
   - IP: `10.10.50.100`
   - Máscara: `255.255.255.0`
   - **DNS preferencial: `10.10.50.10`** (IP do `DC-HORIZONTE`)
3. Em **Configurações do Sistema → Nome do Computador → Alterar**, selecione **Domínio** e digite `horizonte.local`.
4. Autentique com `HORIZONTE\Administrador` e a senha do domínio.
5. Aguarde a mensagem **"Bem-vindo ao domínio horizonte.local"** e reinicie.

> Se o ingresso falhar com "domínio não encontrado", o primeiro lugar a conferir é o **DNS preferencial do cliente**. Ele deve ser `10.10.50.10`.

---

## Etapa 4 - Criar OUs, grupos e usuários (Aula 11)

No `DC-HORIZONTE`, abra `dsa.msc` e crie:

- OU raiz `Horizonte` com as sub-OUs: `Administrativo`, `Comercial`, `Logistica`, `Suporte`, `Estacoes`.
- Grupos globais de segurança: `GG_Administrativo`, `GG_Comercial`, `GG_Logistica`, `GG_Suporte`.
- Usuários (UPN `usuario@horizonte.local`, senha `Senha@2026`):

| Usuário | OU | Grupo |
| :--- | :--- | :--- |
| `beatriz.admin` | Administrativo | `GG_Administrativo` |
| `rafael.comercial` | Comercial | `GG_Comercial` |
| `camila.logistica` | Logistica | `GG_Logistica` |
| `diego.suporte` | Suporte | `GG_Suporte` |

Para associar o usuário ao grupo: abra as propriedades do usuário → aba **Membro de** → **Adicionar**.

Mova a conta do computador `EST-01` da pasta `Computers` para `Horizonte/Estacoes`.

---

## Etapa 5 - Compartilhar pasta com grupo do AD

No `DC-HORIZONTE`:

1. Crie a pasta `C:\Compartilhamentos\Comercial`.
2. Clique com o botão direito na pasta → **Propriedades → Compartilhamento → Compartilhamento Avançado**.
3. Marque **Compartilhar esta pasta** e use o nome `Comercial`.
4. Clique em **Permissões**:
   - remova o grupo **Todos**;
   - clique em **Adicionar**, digite `GG_Comercial` e confirme;
   - marque **Alterar** para o grupo e clique em **OK**.
5. Na aba **Segurança**, clique em **Editar → Adicionar**, inclua `GG_Comercial` e marque **Modificar**.
6. Confirme que somente o grupo `GG_Comercial` (e os administradores) tem acesso à pasta.

No `EST-01`, com o usuário `HORIZONTE\rafael.comercial`:

1. Pressione `Win + R`, digite `\\DC-HORIZONTE\Comercial` e pressione Enter.
2. Crie um arquivo de teste dentro da pasta para comprovar a permissão de alteração.

Ainda no `EST-01`, saia e entre como `HORIZONTE\camila.logistica`:

1. Tente abrir `\\DC-HORIZONTE\Comercial`.
2. O acesso deve ser **negado**, pois Camila pertence a `GG_Logistica`, não a `GG_Comercial`.

---

## Etapa 6 - Teste final de login (Aula 11)

No `EST-01`:

1. Faça logoff e entre como `HORIZONTE\rafael.comercial` (senha `Senha@2026`).
2. Abra o **menu Iniciar** e confira o nome do usuário conectado.
3. Faça logoff e repita com `HORIZONTE\camila.logistica`.
4. No `DC-HORIZONTE`, abra as propriedades de cada usuário e confira a aba **Membro de** com o grupo correto.

---

## Entrega para validação

Entregue **um relatório individual em PDF** contendo, nesta ordem:

| # | Item da entrega | Como o professor valida |
| :---: | :--- | :--- |
| 1 | Identificação do aluno e das VMs | Nome e data |
| 2 | Print do **Gerenciador do Servidor → Servidor Local** | Nome `DC-HORIZONTE` e IP `10.10.50.10` |
| 3 | Print do **Server Manager** com AD DS e DNS instalados e do **ADUC** com o domínio aberto | Domínio `horizonte.local` funcionando |
| 4 | Print da configuração **IPv4 do EST-01** | DNS preferencial `10.10.50.10` |
| 5 | Print da janela de ingresso e da mensagem de boas-vindas | "Bem-vindo ao domínio horizonte.local" |
| 6 | Print da árvore de OUs no **ADUC** | Estrutura `Horizonte` com 5 sub-OUs |
| 7 | Print dos 4 grupos `GG_*` | Grupos globais de segurança |
| 8 | Print das propriedades dos usuários (UPN e aba **Membro de**) | 4 usuários nas OUs e grupos corretos |
| 9 | Print do `EST-01` dentro da OU `Estacoes` | Conta de computador organizada |
| 10 | Print do login de `rafael.comercial` e `camila.logistica` | Área de trabalho aberta com o usuário correto |
| 11 | Print das permissões da pasta compartilhada | Pasta `Comercial` liberada para `GG_Comercial` |
| 12 | Print do acesso de `rafael.comercial` e da negação para `camila.logistica` | Rafael acessa `\\DC-HORIZONTE\Comercial`; Camila recebe acesso negado |
| 13 | Tabela de testes abaixo preenchida | Todos os testes com resultado obtido |
| 14 | Respostas às questões de reflexão | Justificativas coerentes |

### Tabela de testes (obrigatória no relatório)

| Teste | Resultado esperado | Obtido |
| :--- | :--- | :--- |
| IPv4 do `EST-01` | DNS preferencial `10.10.50.10` | |
| Ingresso do `EST-01` | Mensagem de boas-vindas ao domínio | |
| Login `HORIZONTE\rafael.comercial` | Área de trabalho aberta | |
| Menu Iniciar do Rafael | Usuário conectado correto | |
| Propriedades do Rafael → Membro de | `GG_Comercial` | |
| Login `HORIZONTE\camila.logistica` | Área de trabalho aberta | |
| Propriedades da Camila → Membro de | `GG_Logistica` | |
| Acesso de Rafael a `\\DC-HORIZONTE\Comercial` | Pasta abre e permite criar arquivo | |
| Acesso de Camila a `\\DC-HORIZONTE\Comercial` | Acesso negado | |

### Checklist de aceite

A atividade é considerada **concluída** quando:

- [ ] o `DC-HORIZONTE` foi renomeado e recebeu IP fixo `10.10.50.10`;
- [ ] o AD DS foi instalado e o domínio `horizonte.local` foi criado;
- [ ] o **ADUC** abre o domínio `horizonte.local` normalmente;
- [ ] o `EST-01` usa `10.10.50.10` como DNS preferencial;
- [ ] o `EST-01` ingressou no domínio `horizonte.local`;
- [ ] a OU `Horizonte` e as 5 sub-OUs existem;
- [ ] os 4 grupos globais existem;
- [ ] os 4 usuários existem nas OUs corretas, com UPN `@horizonte.local`;
- [ ] cada usuário está no grupo do seu setor;
- [ ] a conta `EST-01` está em `Horizonte/Estacoes`;
- [ ] o login de pelo menos 2 usuários foi validado no cliente;
- [ ] a pasta `Comercial` está compartilhada com permissão para `GG_Comercial`;
- [ ] `rafael.comercial` acessa a pasta compartilhada;
- [ ] `camila.logistica` recebe acesso negado à pasta compartilhada;
- [ ] o relatório contém as 14 evidências e a tabela de testes preenchida.

> **Validação mínima:** sem o print do **DNS do cliente apontando para `10.10.50.10`**, sem o **login de domínio comprovado pelas telas do Windows** e sem o **teste da pasta compartilhada (Rafael acessa / Camila é negada)**, a atividade não é considerada concluída — esses pontos provam o encadeamento DNS → ingresso → autenticação → autorização por grupo.

---

## Para refletir

1. Por que o cliente precisa usar o `DC-HORIZONTE` como DNS para ingressar no domínio?
2. O que acontece se o DNS do cliente estiver em `8.8.8.8`?
3. Como você provaria, pelas telas do Windows, que o login foi autenticado pelo domínio?
4. Por que liberar a pasta para o grupo `GG_Comercial` é melhor do que liberar usuário por usuário?

---

## Se algo falhar

| Sintoma | Causa provável | Correção |
| :--- | :--- | :--- |
| O cliente não encontra o domínio | DNS aponta para roteador/Internet | Configurar DNS preferencial para `10.10.50.10` |
| Ingresso recusado | Credencial sem permissão ou rede isolada | Usar `HORIZONTE\Administrador` e conferir a rede `rede-horizonte` |
| Login de domínio recusado | Conta desabilitada, senha errada ou horário divergente | Conferir a conta no ADUC e ajustar data/hora do cliente |
| Usuário não aparece no grupo | Não foi adicionado ou precisa novo logon | Adicionar em **Membro de** e refazer logon |
| Pasta compartilhada nega acesso ao grupo | Grupo ausente nas permissões de compartilhamento ou de segurança | Incluir `GG_Comercial` nas duas abas, com **Alterar/Modificar** |
| Camila consegue acessar a pasta | Permissão herdada de **Todos** ou grupo errado | Remover **Todos** e conferir se somente `GG_Comercial` está liberado |

---

> Consulte também: [guia da Aula 11](../README.md) e [roteiro de laboratório da Aula 11](../laboratorio_virtual/README.md).

---

## Script de apoio - criação dos usuários (opcional)

> **Uso opcional:** o script é um apoio para o professor ou para quem já terminou a prática manual. A entrega continua sendo a criação dos usuários e a comprovação por prints no ADUC.
>
> Arquivo completo: [`../scripts/criar_usuarios_horizonte.ps1`](../scripts/criar_usuarios_horizonte.ps1)

Execute no `DC-HORIZONTE` como Administrador, **depois** de criar as OUs e os grupos:

```powershell
$Raiz  = "OU=Horizonte,DC=horizonte,DC=local"
$Senha = ConvertTo-SecureString "Senha@2026" -AsPlainText -Force

$usuarios = @(
    @{ Nome = "Beatriz Almeida"; Login = "beatriz.admin";    OU = "Administrativo"; Grupo = "GG_Administrativo" }
    @{ Nome = "Rafael Souza";    Login = "rafael.comercial"; OU = "Comercial";      Grupo = "GG_Comercial" }
    @{ Nome = "Camila Rocha";    Login = "camila.logistica"; OU = "Logistica";      Grupo = "GG_Logistica" }
    @{ Nome = "Diego Martins";   Login = "diego.suporte";    OU = "Suporte";        Grupo = "GG_Suporte" }
)

foreach ($u in $usuarios) {
    $partes = $u.Nome -split " ", 2
    New-ADUser -Name $u.Nome -GivenName $partes[0] -Surname $partes[1] `
        -SamAccountName $u.Login -UserPrincipalName "$($u.Login)@horizonte.local" `
        -Path "OU=$($u.OU),$Raiz" -AccountPassword $Senha -Enabled $true `
        -ChangePasswordAtLogon $false
    Add-ADGroupMember -Identity $u.Grupo -Members $u.Login
}
```

> O script não substitui as etapas de DNS e ingresso. Ele apenas automatiza a criação das contas já estudadas na Etapa 4.
