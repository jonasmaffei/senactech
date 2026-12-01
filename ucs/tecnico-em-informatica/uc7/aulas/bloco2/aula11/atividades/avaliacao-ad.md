# Avaliação de AD - infraestrutura da Horizonte

**Entrega:** relatório individual com prints do servidor configurado, domínio criado, usuários e grupos no AD, cliente ingressado e login de usuário de domínio funcionando.  
**Formato:** individual  
**Ponto de partida:** duas VMs limpas, sem funções instaladas e sem domínio:
- `HZ-DC01` — Windows Server com **Desktop Experience** (interface gráfica), recém-instalado;
- `HZ-CLI01` — Windows 10 recém-instalado.

> **Regra de ouro:** o cliente só entra no domínio se o **DNS preferencial for o IP do controlador**. Apontar para o roteador ou para `8.8.8.8` faz o ingresso e o login falharem, mesmo com a senha correta.

---

## Cenário

A **Horizonte Logística** abriu uma nova filial e precisa montar a autenticação centralizada do zero. Não existe domínio nem usuário de rede.

| VM | Papel | Nome | IP | DNS preferencial |
| :--- | :--- | :--- | :--- | :--- |
| Servidor | AD DS + DNS | `HZ-DC01` | `192.168.100.10` | `127.0.0.1` |
| Cliente | Windows 10 | `HZ-CLI01` | `192.168.100.50` | `192.168.100.10` |

- **Domínio:** `horizonte.local`
- **NetBIOS:** `HORIZONTE`
- **Máscara:** `255.255.255.0`
- **Rede interna do VirtualBox:** `rede-horizonte-filial`
- **Senha dos usuários:** `Senha@2026`

---

## Configuração das VMs no VirtualBox

Configure **as duas VMs** (`HZ-DC01` e `HZ-CLI01`) com os mesmos recursos:

| Item | Configuração |
| :--- | :--- |
| Sistema operacional | Windows Server com **Desktop Experience** no servidor e Windows 10 no cliente |
| Memória RAM | `2048 MB` (2 GB) |
| Processadores | `1 vCPU` |
| Disco rígido | `40 GB` |
| Rede | Adaptador 1 em **Rede Interna** |
| Nome da rede interna | `rede-horizonte-filial` |

Passo a passo:

1. Selecione a VM e abra **Configurações → Sistema → Placa-mãe**: memória `2048 MB`.
2. Em **Processador**, deixe **1 CPU**.
3. Em **Armazenamento**, confirme o disco de **40 GB**.
4. Em **Rede → Adaptador 1**, selecione **Rede Interna** e informe o nome `rede-horizonte-filial`.
5. Repita exatamente a mesma configuração de rede na outra VM.
6. Inicie as duas VMs.

> As duas VMs precisam estar na **mesma rede interna**. Se uma estiver em NAT ou no modo Bridge, o cliente não encontrará o controlador de domínio.
>
> No `HZ-DC01`, use a instalação **Windows Server com Desktop Experience**. A versão **Server Core** não possui a interface gráfica necessária para esta atividade.

---

## Bloco 1 - Preparar o servidor

No `HZ-DC01`:

1. Abra **Gerenciador do Servidor → Servidor Local**.
2. Em **Nome do computador**, clique em **Alterar** e renomeie para `HZ-DC01`. Reinicie.
3. Abra `ncpa.cpl` → adaptador → **Propriedades** → **IPv4** e configure:
   - IP: `192.168.100.10`
   - Máscara: `255.255.255.0`
   - **DNS preferencial: `127.0.0.1`**
4. Confira o nome e o IP no **Gerenciador do Servidor → Servidor Local**.

**Print 1:** nome `HZ-DC01` e IP `192.168.100.10`.

---

## Bloco 2 - Instalar o AD DS e criar o domínio

No `HZ-DC01`:

1. Abra **Gerenciador do Servidor → Gerenciar → Adicionar Funções e Recursos**.
2. Marque **Active Directory Domain Services** e conclua a instalação.
3. Clique na **bandeira de notificações** e escolha **Promover este servidor a controlador de domínio**.
4. Selecione **Adicionar uma nova floresta** e informe o domínio `horizonte.local`.
5. Defina a senha de DSRM, mantenha o **DNS** marcado e conclua. O servidor reinicia sozinho.
6. Após reiniciar, entre como `HORIZONTE\Administrador` e abra **Ferramentas → Active Directory Users and Computers**.
7. Confirme que o domínio `horizonte.local` aparece na árvore.

**Print 2:** ADUC aberto com o domínio `horizonte.local`.

---

## Bloco 3 - OUs, grupos e usuários

No `HZ-DC01`, em `dsa.msc`, crie:

```text
horizonte.local
└── Horizonte
    ├── Compras
    ├── Financeiro
    ├── Expedicao
    └── Estacoes
```

1. Crie os grupos globais de segurança:
   - `GG_Compras` na OU `Compras`;
   - `GG_Financeiro` na OU `Financeiro`;
   - `GG_Expedicao` na OU `Expedicao`.
2. Crie os usuários:

| Usuário | Nome | OU | Grupo | Senha |
| :--- | :--- | :--- | :--- | :--- |
| `lucas.compras` | Lucas Ferreira | Compras | `GG_Compras` | `Senha@2026` |
| `patricia.financeiro` | Patrícia Lima | Financeiro | `GG_Financeiro` | `Senha@2026` |
| `thiago.expedicao` | Thiago Barros | Expedicao | `GG_Expedicao` | `Senha@2026` |

3. Associe cada usuário ao grupo pela aba **Membro de → Adicionar**.
4. Mova a conta do computador `HZ-CLI01` da pasta `Computers` para `Horizonte/Estacoes` **depois** do ingresso.

**Print 3:** árvore de OUs com grupos e usuários.  
**Print 4:** propriedades de um usuário mostrando UPN e a aba **Membro de**.

---

## Bloco 4 - DNS do cliente e ingresso no domínio

No `HZ-CLI01`:

1. Abra **Configurações do Sistema** (`sysdm.cpl`) e renomeie o computador para `HZ-CLI01`. Reinicie.
2. Abra `ncpa.cpl` → adaptador → **Propriedades** → **IPv4** e configure:
   - IP: `192.168.100.50`
   - Máscara: `255.255.255.0`
   - **DNS preferencial: `192.168.100.10`** (IP do `HZ-DC01`)
3. Em **Configurações do Sistema → Nome do Computador → Alterar**, selecione **Domínio** e digite `horizonte.local`.
4. Autentique com `HORIZONTE\Administrador` e a senha do domínio.
5. Aguarde a mensagem **"Bem-vindo ao domínio horizonte.local"** e reinicie.

> Se aparecer "domínio não encontrado", confira primeiro o **DNS preferencial**. Sem ele apontando para o servidor, o ingresso não funciona.

**Print 5:** configuração IPv4 do `HZ-CLI01` com DNS `192.168.100.10`.  
**Print 6:** mensagem de boas-vindas ao domínio.

---

## Bloco 5 - Testes de login

No `HZ-CLI01`:

1. Entre como `HORIZONTE\lucas.compras` (senha `Senha@2026`).
2. Abra o **menu Iniciar** e confira o usuário conectado.
3. No `HZ-DC01`, confira em `dsa.msc` a aba **Membro de** de Lucas: deve mostrar `GG_Compras`.
4. Repita o login com `HORIZONTE\patricia.financeiro` e confira `GG_Financeiro`.

**Print 7:** login de Lucas e o grupo `GG_Compras`.  
**Print 8:** login de Patrícia e o grupo `GG_Financeiro`.

---

## Bloco 6 - Evidências e fechamento

1. Confira o checklist.
2. Monte o relatório com os prints na ordem.
3. Preencha a tabela de testes.

---

## Entrega

Um relatório individual em PDF contendo:

| # | Evidência | O que comprova |
| :---: | :--- | :--- |
| 1 | Nome e IP do `HZ-DC01` | Servidor preparado |
| 2 | ADUC com `horizonte.local` | Domínio criado |
| 3 | Árvore de OUs, grupos e usuários | Estrutura do AD |
| 4 | Propriedades de usuário com UPN e **Membro de** | Conta e grupo corretos |
| 5 | IPv4 do `HZ-CLI01` com DNS `192.168.100.10` | DNS correto |
| 6 | Mensagem de boas-vindas ao domínio | Ingresso concluído |
| 7 | Login de `lucas.compras` + `GG_Compras` | Autenticação e grupo |
| 8 | Login de `patricia.financeiro` + `GG_Financeiro` | Autenticação e grupo |
| 9 | Tabela de testes preenchida | Conferência final |

### Tabela de testes

| Teste | Resultado esperado | Obtido |
| :--- | :--- | :--- |
| IPv4 do `HZ-CLI01` | DNS `192.168.100.10` | |
| Ingresso do `HZ-CLI01` | Boas-vindas ao domínio | |
| Login de Lucas | Área de trabalho aberta | |
| Propriedades de Lucas → Membro de | `GG_Compras` | |
| Login de Patrícia | Área de trabalho aberta | |
| Propriedades de Patrícia → Membro de | `GG_Financeiro` | |

### Checklist de conclusão

- [ ] servidor configurado e domínio `horizonte.local` criado;
- [ ] OUs, grupos e os 3 usuários criados e associados corretamente;
- [ ] `HZ-CLI01` com DNS `192.168.100.10`, ingressado e na OU `Estacoes`;
- [ ] login de Lucas e Patrícia validado no cliente;
- [ ] relatório com os 9 itens completo.

> **Validação mínima:** sem o print do **DNS do cliente**, sem o **ingresso no domínio** e sem o **login de usuário de domínio comprovado pelas telas**, a atividade não é considerada concluída.

---

## Para refletir

1. Por que o cliente precisa do DNS do `HZ-DC01` para ingressar no domínio?
2. O que acontece se o DNS do cliente estiver em `8.8.8.8`?
3. Por que criar usuários dentro de OUs e grupos em vez de deixar todos na pasta padrão `Users`?

---

## Se algo falhar

| Sintoma | Correção |
| :--- | :--- |
| "Domínio não encontrado" | Conferir DNS preferencial `192.168.100.10` e a rede `rede-horizonte-filial` |
| Login de domínio recusado | Conferir senha, conta habilitada e data/hora do cliente |
| Usuário não aparece no grupo | Adicionar em **Membro de** e refazer logon |
| Nome do servidor não mudou | Reiniciar e conferir no Gerenciador do Servidor |

---

## Referências

- [Passo a passo do AD DS](../../aula09/passo-a-passo-ad-ds.md) --- configuração inicial, instalação da função e promoção do controlador.
- [Laboratório da Aula 09](../../aula09/laboratorio_virtual/README.md) --- instalação do AD DS e criação do domínio.
- [Laboratório da Aula 10](../../aula10/laboratorio_virtual/README.md) --- DNS do cliente, ingresso no domínio e primeiro logon.
- [Laboratório da Aula 11](../laboratorio_virtual/README.md) --- criação de OUs, grupos, usuários e associação de contas.
- [Script de criação de usuários](../scripts/criar_usuarios_horizonte.ps1) --- apoio opcional para criar as contas no domínio.
