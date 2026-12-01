# Atividade Express - 2 horas: DNS, domínio e acesso por grupo

**Entrega:** uma página com 8 prints comprovando o cliente no domínio, a estrutura do AD, a pasta compartilhada e o teste de acesso por grupo.  
**Formato:** individual  
**Duração:** 2 horas  
**Ponto de partida:** snapshot fornecido pelo professor com o domínio `horizonte.local` já criado no `DC-HORIZONTE` e o `EST-01` limpo, fora do domínio.

> **Por que esta versão é mais curta?** Instalar o AD DS e promover o domínio consome tempo e reinicializações. Para caber em 2 horas, a instalação já está pronta no snapshot e é **verificada** no início. A prática do aluno concentra o encadeamento que mais gera dúvida: **DNS → ingresso → usuário/grupo → permissão de pasta → login**.
>
> Para praticar a instalação do AD do zero, use a [atividade integradora completa](atividade_integradora.md).

> **Regra de ouro:** o cliente só entra no domínio se o **DNS preferencial for `10.10.50.10`**, o IP do `DC-HORIZONTE`. Apontar para o roteador ou para `8.8.8.8` faz o ingresso e o login falharem.

---

## Cenário

| VM | Papel | Nome | IP | DNS preferencial |
| :--- | :--- | :--- | :--- | :--- |
| Servidor | AD DS + DNS | `DC-HORIZONTE` | `10.10.50.10` | `127.0.0.1` |
| Cliente | Windows 10 | `EST-01` | `10.10.50.100` | `10.10.50.10` |

- **Domínio:** `horizonte.local`
- **NetBIOS:** `HORIZONTE`
- **Senha dos usuários:** `Senha@2026`
- **Rede interna do VirtualBox:** `rede-horizonte`

---

## Roteiro de 2 horas

| Tempo | Bloco | O que fazer |
| :---: | :--- | :--- |
| 0-10 min | 1. Verificar o domínio | Conferir AD DS e ADUC |
| 10-30 min | 2. DNS e ingresso | Configurar DNS e entrar no domínio |
| 30-60 min | 3. OUs, grupos e usuários | Criar a estrutura mínima |
| 60-85 min | 4. Pasta compartilhada | Liberar para o grupo do AD |
| 85-105 min | 5. Testes de acesso | Rafael acessa, Camila é negada |
| 105-120 min | 6. Fechamento | Prints e checklist |

---

## Bloco 1 - Verificar o domínio (10 min)

No `DC-HORIZONTE`:

1. Abra o **Gerenciador do Servidor** e confira as funções **AD DS** e **DNS** instaladas.
2. Abra **Ferramentas → Active Directory Users and Computers** (`dsa.msc`).
3. Confirme que o domínio `horizonte.local` aparece na árvore.

**Print 1:** ADUC aberto com o domínio `horizonte.local`.

---

## Bloco 2 - DNS do cliente e ingresso no domínio (20 min)

No `EST-01`:

1. Abra `ncpa.cpl` → adaptador → **Propriedades** → **IPv4** e configure:
   - IP: `10.10.50.100`
   - Máscara: `255.255.255.0`
   - **DNS preferencial: `10.10.50.10`**
2. Abra **Configurações do Sistema** (`sysdm.cpl`) → **Alterar** → selecione **Domínio** e digite `horizonte.local`.
3. Autentique com `HORIZONTE\Administrador` e a senha do domínio.
4. Aguarde a mensagem **"Bem-vindo ao domínio horizonte.local"** e reinicie.

> Se aparecer "domínio não encontrado", confira primeiro o **DNS preferencial**. Sem ele apontando para o DC, o ingresso não funciona.

**Print 2:** configuração IPv4 do `EST-01` com DNS `10.10.50.10`.  
**Print 3:** mensagem de boas-vindas ao domínio.

---

## Bloco 3 - OUs, grupos e usuários (30 min)

No `DC-HORIZONTE`, em `dsa.msc`, crie a estrutura mínima:

```text
horizonte.local
└── Horizonte
    ├── Comercial
    ├── Logistica
    └── Estacoes
```

1. Crie os grupos globais de segurança:
   - `GG_Comercial` dentro da OU `Comercial`;
   - `GG_Logistica` dentro da OU `Logistica`.
2. Crie os usuários:

| Usuário | Nome | OU | Grupo | Senha |
| :--- | :--- | :--- | :--- | :--- |
| `rafael.comercial` | Rafael Souza | Comercial | `GG_Comercial` | `Senha@2026` |
| `camila.logistica` | Camila Rocha | Logistica | `GG_Logistica` | `Senha@2026` |

3. Associe cada usuário ao seu grupo pela aba **Membro de → Adicionar**.
4. Mova a conta do computador `EST-01` da pasta `Computers` para `Horizonte/Estacoes`.

**Print 4:** árvore de OUs com os grupos e os dois usuários.

---

## Bloco 4 - Pasta compartilhada para o grupo (25 min)

No `DC-HORIZONTE`:

1. Crie a pasta `C:\Compartilhamentos\Comercial`.
2. Botão direito → **Propriedades → Compartilhamento → Compartilhamento Avançado**.
3. Marque **Compartilhar esta pasta** e use o nome `Comercial`.
4. Em **Permissões**:
   - remova o grupo **Todos**;
   - adicione `GG_Comercial` com permissão **Alterar**.
5. Na aba **Segurança**, adicione `GG_Comercial` com permissão **Modificar**.
6. Confirme que somente o grupo do Comercial tem acesso.

**Print 5:** permissões da pasta mostrando `GG_Comercial`.

---

## Bloco 5 - Testes de acesso (20 min)

No `EST-01`:

1. Entre como `HORIZONTE\rafael.comercial` (senha `Senha@2026`).
2. Abra `\\DC-HORIZONTE\Comercial` e crie um arquivo de teste.

**Print 6:** Rafael acessando a pasta e criando o arquivo.

3. Saia e entre como `HORIZONTE\camila.logistica`.
4. Tente abrir `\\DC-HORIZONTE\Comercial`. O acesso deve ser **negado**.

**Print 7:** Camila recebendo a mensagem de acesso negado.

---

## Bloco 6 - Fechamento (15 min)

1. Confira o checklist abaixo.
2. Monte o relatório de uma página com os prints na ordem indicada.
3. **Print 8:** tabela de testes preenchida.

---

## Entrega

Um arquivo PDF (ou documento com imagens) contendo:

| # | Evidência | O que comprova |
| :---: | :--- | :--- |
| 1 | ADUC com `horizonte.local` | Domínio instalado |
| 2 | IPv4 do `EST-01` com DNS `10.10.50.10` | DNS correto |
| 3 | Mensagem de boas-vindas ao domínio | Ingresso concluído |
| 4 | Árvore de OUs, grupos e usuários | Estrutura do AD |
| 5 | Permissões da pasta com `GG_Comercial` | Compartilhamento por grupo |
| 6 | Rafael acessando a pasta | Permissão funcionando |
| 7 | Camila com acesso negado | Restrição funcionando |
| 8 | Tabela de testes preenchida | Conferência final |

### Tabela de testes

| Teste | Resultado esperado | Obtido |
| :--- | :--- | :--- |
| IPv4 do `EST-01` | DNS `10.10.50.10` | |
| Ingresso do `EST-01` | Boas-vindas ao domínio | |
| Login de Rafael | Área de trabalho aberta | |
| Rafael em `\\DC-HORIZONTE\Comercial` | Acesso permitido | |
| Login de Camila | Área de trabalho aberta | |
| Camila em `\\DC-HORIZONTE\Comercial` | Acesso negado | |

### Checklist de conclusão

- [ ] o domínio `horizonte.local` abre no ADUC;
- [ ] o `EST-01` usa `10.10.50.10` como DNS;
- [ ] o `EST-01` ingressou no domínio;
- [ ] a OU `Horizonte` com `Comercial`, `Logistica` e `Estacoes` existe;
- [ ] os grupos `GG_Comercial` e `GG_Logistica` existem;
- [ ] Rafael está em `GG_Comercial` e Camila em `GG_Logistica`;
- [ ] a pasta `Comercial` está liberada para `GG_Comercial`;
- [ ] Rafael acessa a pasta e Camila recebe acesso negado;
- [ ] os 8 prints estão no relatório.

> **Validação mínima:** sem o print do **DNS do cliente**, sem o **ingresso no domínio** e sem o **teste Rafael acessa / Camila é negada**, a atividade não é considerada concluída.

---

## Para refletir (breve)

1. Por que o cliente precisa do DNS do `DC-HORIZONTE` para ingressar no domínio?
2. O que mudaria se a pasta fosse liberada para `Todos` em vez de `GG_Comercial`?

---

## Se algo falhar

| Sintoma | Correção |
| :--- | :--- |
| "Domínio não encontrado" | Conferir DNS preferencial `10.10.50.10` e a rede `rede-horizonte` |
| Login de domínio recusado | Conferir senha, conta habilitada e data/hora do cliente |
| Camila acessa a pasta | Remover **Todos** e conferir se só `GG_Comercial` está liberado |
| Rafael não acessa a pasta | Incluir `GG_Comercial` nas permissões de compartilhamento **e** de segurança |

---

> Para a versão completa, com instalação do AD do zero e mais evidências, use [atividade_integradora.md](atividade_integradora.md).
