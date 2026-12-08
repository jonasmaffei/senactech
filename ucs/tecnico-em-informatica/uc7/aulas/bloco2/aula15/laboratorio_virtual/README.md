# Roteiro Prático Passo a Passo — Aula 15: GPOs e Políticas de Segurança Corporativas

## 1. Identificação
- **Tema:** Group Policy Objects (GPOs)
- **Ambiente:** Servidor DC01 e Clientes Windows 10
- **Console Principal:** Group Policy Management (`gpmc.msc`)

---

## 2. Objetivos
1. Criar uma política corporativa de senhas na raiz do domínio.
2. Criar uma GPO de bloqueio automático de tela após inatividade na OU Computadores.
3. Criar uma GPO de Mapeamento Automático da unidade de rede `Z:`.
4. Criar uma GPO de mapeamento por setor, filtrada pelo grupo de segurança do setor.
5. Forçar e diagnosticar a aplicação das políticas nos clientes com `gpupdate` e `gpresult`.

---

## 3. Passo a Passo Detalhado (No Servidor DC01)

### Parte A — Política de Complexidade de Senhas
1. Abra **Server Manager &rarr; Tools &rarr; Group Policy Management (`gpmc.msc`)**.
2. Expanda `Forest: nexatech.local &rarr; Domains &rarr; nexatech.local`.
3. Clique com o botão direito na **Default Domain Policy** &rarr; **Edit...**.
4. Navegue até:
   ```text
   Computer Configuration -> Policies -> Windows Settings -> Security Settings -> Account Policies -> Password Policy
   ```
5. Configure os seguintes itens:
   - **Minimum password length (Tamanho mínimo):** 8 caracteres.
   - **Password must meet complexity requirements:** Enabled.
   - **Maximum password age (Validade máxima):** 60 dias.
6. Feche o editor de GPO.

---

### Parte B — Bloqueio Automático de Tela
1. No console `gpmc.msc`, clique com o botão direito na OU **NexaTech → Computadores** &rarr; **Create a GPO in this domain, and Link it here...**.
2. **Name:** `GPO_Bloqueio_Tela` &rarr; **OK**.
3. Clique com o botão direito na GPO &rarr; **Edit...**.
4. Navegue até:
   ```text
   Computer Configuration -> Policies -> Windows Settings -> Security Settings -> Local Policies -> Security Options
   ```
5. Configure **Interactive logon: Machine inactivity limit** para **900 segundos** (15 minutos).
6. Feche o editor.

---

### Parte C — Mapeamento Automático de Unidade de Rede (Drive Mapping)
1. No console `gpmc.msc`, clique com botão direito na sub-OU **NexaTech** &rarr; **Create a GPO in this domain, and Link it here...**.
2. **Name:** `GPO_Mapeamento_Rede_Z` &rarr; Clique em **OK**.
3. Clique com o botão direito na nova GPO &rarr; **Edit...**.
4. Navegue até:
   ```text
   User Configuration -> Preferences -> Windows Settings -> Drive Maps
   ```
5. Clique com o botão direito em **Drive Maps &rarr; New &rarr; Mapped Drive**:
   - **Action:** Update (Atualizar).
   - **Location:** `\\DC01\Financeiro` (ou a pasta do setor).
   - **Reconnect:** Marcado.
   - **Drive Letter:** Usar a letra `Z:`.
   - Clique em **Apply** e **OK**.

---

### Parte D — Mapeamento por Setor (uma GPO por setor)

> **Cenário:** cada setor tem sua pasta compartilhada e seu grupo de segurança. Em vez de uma única GPO para todos, cada setor recebe a sua própria GPO, válida apenas para os membros do grupo.
>
> **Atenção:** o Drive Map é configuração de **usuário**. A GPO deve ser vinculada à **OU onde ficam os usuários** (ex.: `NexaTech → Usuarios`), nunca apenas à OU de computadores. Caso a estrutura do seu ambiente seja diferente, use a OU que contém as contas de usuário.

**Pré-requisitos**

- Pastas compartilhadas no servidor: `\\DC01\Financeiro`, `\\DC01\RH`, `\\DC01\Comercial`.
- Grupos globais de segurança no AD: `GG_Financeiro`, `GG_RH`, `GG_Comercial`, com os usuários de cada setor dentro.

**D.1 — Criar a GPO do setor (exemplo: Financeiro)**

1. No console `gpmc.msc`, clique com o botão direito na OU que contém os **usuários** &rarr; **Create a GPO in this domain, and Link it here...**.
2. **Name:** `GPO_Drive_Financeiro` &rarr; **OK**.
3. Clique com o botão direito na GPO &rarr; **Edit...**.
4. Navegue até:
   ```text
   User Configuration -> Preferences -> Windows Settings -> Drive Maps
   ```
5. Clique com o botão direito em **Drive Maps &rarr; New &rarr; Mapped Drive**:
   - **Action:** Update (Atualizar).
   - **Location:** `\\DC01\Financeiro`.
   - **Reconnect:** Marcado.
   - **Drive Letter:** Usar a letra `F:`.
   - Clique em **Apply** e **OK**.
6. Feche o editor.

**D.2 — Restringir ao grupo do setor (filtro de segurança)**

Por padrão a GPO vale para **Authenticated Users** (todos os usuários). Para valer só para o setor:

1. Selecione a GPO &rarr; aba **Scope**.
2. Em **Security Filtering**, selecione **Authenticated Users** &rarr; **Remove**.
3. Clique em **Add...** &rarr; digite `GG_Financeiro` &rarr; **OK**. O grupo fica com **Read** e **Apply group policy** marcados.
4. **Importante:** o computador do usuário precisa conseguir **ler** a GPO. Sem isso o mapeamento não aparece no cliente e não há erro visível. Adicione de volta:
   - **Add...** &rarr; `Authenticated Users` com **apenas `Read`** (desmarque *Apply group policy*), **ou**
   - **Add...** &rarr; `Domain Computers` com `Read`.

**D.3 — Repetir para os demais setores**

Crie uma GPO para cada setor, cada uma com sua pasta, sua letra e seu grupo:

| GPO | Pasta compartilhada | Letra | Grupo de segurança |
| --- | --- | --- | --- |
| `GPO_Drive_Financeiro` | `\\DC01\Financeiro` | `F:` | `GG_Financeiro` |
| `GPO_Drive_RH` | `\\DC01\RH` | `R:` | `GG_RH` |
| `GPO_Drive_Comercial` | `\\DC01\Comercial` | `C:` | `GG_Comercial` |

**D.4 — Alternativa: Item-level Targeting (uma GPO só, vários drives)**

Se preferir uma única GPO com um mapeamento por setor:

1. No Drive Map criado, aba **Common** &rarr; marque **Item-level targeting** &rarr; **Targeting...**.
2. **New Item &rarr; Security Group** &rarr; escolha `GG_Financeiro` &rarr; **OK**.
3. Crie um Drive Map para cada setor, cada um com seu próprio targeting.
4. Nesse caso, mantenha **Authenticated Users** no filtro de segurança (todos leem a GPO; o targeting decide quem recebe cada unidade).

**D.5 — Observações**

- **Letra por setor:** se um usuário puder estar em dois grupos (ex.: Financeiro e RH), letras iguais geram conflito e o resultado depende da ordem de aplicação. Uma letra fixa por setor evita o problema.
- **Ação Update:** cria o mapeamento se não existir e atualiza se já existir, sem duplicar nem falhar.
- **Ao sair do grupo:** o mapeamento já criado não desaparece sozinho. Crie na mesma GPO um segundo Drive Map com **Action `Delete`** e, em **Common &rarr; Item-level targeting**, use o grupo com a condição negada (usuário **não** está no grupo).

---

## 4. Testes e Validação no Cliente

1. Vá até a VM cliente Windows 10.
2. Abra o CMD ou PowerShell e execute o comando para forçar a sincronização de políticas:
   ```cmd
   gpupdate /force
   ```
3. Abra o **Explorador de Arquivos &rarr; Este Computador**.
4. *Resultado esperado:* A unidade de rede `Z:` surge mapeada automaticamente apontando para o servidor, sem intervenção manual do usuário!
5. Para auditar todas as GPOs aplicadas com sucesso:
   ```cmd
   gpresult /r
   ```
   *Confira na lista de 'Applied Group Policy Objects' se constam a `Default Domain Policy` e a `GPO_Mapeamento_Rede_Z`.*

### Validação do mapeamento por setor (Parte D)

1. Logue no cliente com um usuário do **Financeiro** e execute `gpupdate /force`.
2. Abra **Explorador de Arquivos &rarr; Este Computador** e confirme que a unidade `F:` aparece.
3. Rode `gpresult /r` e confirme que a GPO aplicada é a `GPO_Drive_Financeiro` — e **não** as GPOs dos outros setores.
4. Faça o **teste negativo:** logue com um usuário de outro setor e confirme que a unidade do Financeiro **não** aparece.
5. Para um relatório completo em HTML:
   ```cmd
   gpresult /h C:\relatorio.html
   ```
   Abra o arquivo no navegador e confira, em *Applied GPOs*, o escopo de usuário.

### Erros comuns

| Sintoma | Causa provável | Correção |
| --- | --- | --- |
| Drive não aparece para ninguém | GPO vinculada à OU de computadores | Vincular à OU dos usuários |
| Drive aparece para todos | Filtro de segurança não ajustado | Trocar `Authenticated Users` pelo grupo do setor |
| Drive não aparece só para o setor | Faltou permissão `Read` para o computador ou `Authenticated Users` | Re-adicionar com `Read` |
| Letra some ou gera conflito | Duas GPOs mapeando a mesma letra | Usar uma letra fixa por setor |
| Mapeamento instável | Ação `Create` em vez de `Update` | Usar `Update` + `Reconnect` |

---

## 5. Troubleshooting — Remover a Máquina do Domínio

> **Quando usar:** o cliente precisa sair do domínio `nexatech.local` (devolver a máquina, refazer o laboratório, testar uma máquina "limpa" etc.). Remover do domínio **não apaga** a conta de computador no AD nem as GPOs: apenas desfaz o vínculo daquela máquina com o domínio. As GPOs de domínio deixam de ser aplicadas a ela.

### 5.1 — Procedimento correto (GUI)

1. Faça login com uma conta que tenha **administrador local** na máquina (ex.: `NEXATECH\Administrador` ou uma conta local).
2. Pressione `Win + R` → digite `sysdm.cpl` → **OK**.
3. Aba **Computer Name** → **Change...**.
4. Em **Member of**, selecione **Workgroup** e informe um nome (ex.: `WORKGROUP`) → **OK**.
5. Quando pedir credenciais, informe uma conta com permissão para remover o computador do domínio (**Administrador do Domínio** ou conta delegada) → **OK**.
6. Confirme a mensagem de boas-vindas ao workgroup → **OK** → **Restart Now**.
7. Após reiniciar, faça login com uma **conta local**. Contas de domínio deixam de funcionar.

### 5.2 — Verificação

- `sysdm.cpl` deve mostrar **Workgroup: WORKGROUP**.
- `whoami` deve retornar `NOME-DA-MAQUINA\usuario`.
- `gpresult /r` deve informar que a máquina/usuário **não faz parte de um domínio** (GPOs de domínio não se aplicam mais).
- No AD, a conta de computador **continua existindo** até ser removida manualmente (veja 5.4).

### 5.3 — Erros comuns ao remover

| Sintoma | Causa provável | Correção |
| --- | --- | --- |
| `Access is denied` ao remover | Conta usada não tem permissão no domínio | Usar Administrador do Domínio ou delegar a permissão no AD |
| `The specified account name is not valid` | Usuário/senha errados ou domínio digitado incorreto | Informar `NEXATECH\nome` ou `nome@nexatech.local` |
| `The RPC server is unavailable` | Sem rede/DNS/firewall para o DC | Testar `ping DC01`, `nltest /dsgetdc:nexatech.local` e conferir se o DNS aponta para o DC |
| `An error occurred... could not find the domain` | DC offline ou DNS errado | Religar o DC01 e corrigir o DNS do cliente |
| Não consigo logar com usuário de domínio após remover | Comportamento esperado: a máquina não confia mais no domínio | Usar uma conta **local** |
| Não sei a senha do administrador local | Conta local desconhecida | Remover usando uma conta de domínio com admin local (credencial em cache) ou consultar o LAPS |
| Removi, mas a máquina ainda recebe GPO | A máquina não saiu de fato do domínio | Conferir em `sysdm.cpl` e `whoami`; rodar `gpupdate /force` |
| `The computer name is already in use` ao reingressar | Conta de computador antiga ainda existe no AD | Excluir ou resetar a conta do computador no ADUC antes de reingressar |
| Erro de Kerberos / horário | Relógio da máquina fora de sincronia com o DC | Ajustar a hora e rodar `w32tm /resync` |
| BitLocker pede chave de recuperação | Mudança de TPM/hardware ou política | Ter a chave de recuperação em mãos antes de alterar o domínio |

### 5.4 — Limpeza no AD (opcional)

1. No DC01, abra **Server Manager → Tools → Active Directory Users and Computers** (`dsa.msc`).
2. Localize a **conta de computador** da máquina removida (ex.: na OU `Computadores`).
3. Botão direito → **Delete**.
4. Se necessário, remova também o registro DNS antigo do cliente.
5. **Atenção:** excluir a conta de computador não afeta as contas de usuário nem as pastas compartilhadas.

### 5.5 — Reingressar no domínio (para reaproveitar o laboratório)

1. `sysdm.cpl` → **Change...** → **Member of: Domain** → `nexatech.local` → **OK**.
2. Informe as credenciais de Administrador do Domínio.
3. Reinicie e faça login com um usuário de domínio.
4. Rode `gpupdate /force` e confirme com `gpresult /r` que as GPOs voltaram a ser aplicadas.
