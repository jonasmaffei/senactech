# Scripts de Logon --- Aula 11

Material de apoio da **Aula 11 --- Unidades Organizacionais (OUs), Grupos de Domínio e Delegação**.

Um script de logon executa automaticamente quando o usuário entra no Windows. Ele pode mapear unidades de rede, criar atalhos ou ajustar o ambiente da sessão.

> Os exemplos usam compartilhamentos como `\\DC01\Financeiro`. Esses compartilhamentos serão criados na Aula 14; no laboratório da Aula 11, adapte os caminhos ou use uma pasta de teste.

---

## 1. O que é um script de logon

- Roda no contexto do usuário, com as permissões dele.
- Não roda como Administrador.
- Executa a cada logon interativo.
- Deve ser rápido e não pode travar o login.
- Não deve conter senhas.

---

## 2. Onde guardar o script

O local mais simples é o compartilhamento **NETLOGON** do controlador de domínio:

```text
\\DC01\NETLOGON\logon-nexatech.cmd
```

No servidor, esse compartilhamento corresponde a:

```text
C:\Windows\SYSVOL\sysvol\nexatech.local\scripts
```

Deixe o arquivo legível para os usuários e permita escrita apenas para administradores.

---

## 3. Exemplo simples em batch

Arquivo `logon-nexatech.cmd`:

```bat
@echo off
net use S: \\DC01\Financeiro /persistent:no
```

Para mapear também a pasta pessoal:

```bat
@echo off
net use S: \\DC01\Financeiro /persistent:no
net use H: \\DC01\Users\%USERNAME% /persistent:no
```

O parâmetro `/persistent:no` evita que a unidade fique salva para o próximo logon.

---

## 4. Exemplo simples em PowerShell

Arquivo `logon-nexatech.ps1`:

```powershell
$grupos = whoami /groups

if ($grupos -match "GG_Financeiro") {
    net use S: \\DC01\Financeiro /persistent:no
}
elseif ($grupos -match "GG_Gerencia") {
    net use S: \\DC01\Gerencia /persistent:no
}
elseif ($grupos -match "GG_Secretaria") {
    net use S: \\DC01\Secretaria /persistent:no
}
elseif ($grupos -match "GG_TI") {
    net use S: \\DC01\TI /persistent:no
}
else {
    Write-Host "Usuário sem grupo de setor."
}
```

Esse exemplo usa os grupos criados na Aula 11 para escolher a pasta do setor.

Para testar manualmente:

```powershell
powershell.exe -ExecutionPolicy Bypass -File "\\DC01\NETLOGON\logon-nexatech.ps1"
```

---

## 5. Como publicar

O jeito mais simples é configurar o script no perfil do usuário:

1. Abra **Active Directory Users and Computers** (`dsa.msc`).
2. Abra as propriedades do usuário.
3. Acesse a aba **Profile**.
4. No campo **Logon script**, informe:
   ```text
   logon-nexatech.cmd
   ```
5. Clique em **OK**.
6. Saia e entre novamente com o usuário.

> Se o arquivo estiver no NETLOGON, basta informar o nome do arquivo.

---

## 6. Como testar

1. Execute o script manualmente:

```cmd
\\DC01\NETLOGON\logon-nexatech.cmd
```

2. Confira as unidades mapeadas:

```cmd
net use
```

3. Saia do Windows e entre novamente com o usuário.

4. Confira novamente:

```cmd
net use
```

### Teste com grupos diferentes

| Usuário | Grupo | Unidade esperada | Resultado |
| :--- | :--- | :--- | :---: |
| `ana.financeiro` | `GG_Financeiro` | `S:` → Financeiro | |
| `helena.gerencia` | `GG_Gerencia` | `S:` → Gerencia | |
| `carlos.secretaria` | `GG_Secretaria` | `S:` → Secretaria | |
| `marcos.suporte` | `GG_TI` | `S:` → TI | |

---

## 7. Boas práticas

1. Não coloque senhas no script.
2. Use `/persistent:no` para evitar unidades antigas.
3. Teste manualmente antes de publicar.
4. Mantenha o script curto e rápido.
5. Restrinja a escrita no NETLOGON.
6. Documente o que o script faz e como remover a configuração.
7. Use apenas no laboratório, com dados fictícios.

---

## 8. Problemas comuns

| Problema | Causa provável | Solução |
| :--- | :--- | :--- |
| Script não executa | Nome errado no perfil ou arquivo fora do NETLOGON | Conferir o nome e o caminho |
| Unidade não mapeia | Compartilhamento inexistente ou sem permissão | Testar o caminho no Explorador de Arquivos |
| PowerShell bloqueado | Política de execução | Testar com `-ExecutionPolicy Bypass` |
| Letra de unidade em uso | Outra unidade já usa a letra | Usar outra letra ou remover o mapeamento antigo |
| Acesso negado | Usuário sem permissão na pasta | Revisar as permissões do compartilhamento |
| Login lento | Script esperando um recurso indisponível | Testar o caminho antes de mapear |

---

## 9. Checklist

- [ ] Script criado na pasta `scripts/`.
- [ ] Script salvo no NETLOGON.
- [ ] Nome do arquivo configurado no perfil do usuário.
- [ ] Teste manual realizado.
- [ ] Teste após logout/login realizado.
- [ ] Unidade correta mapeada para cada grupo.
- [ ] Nenhuma senha no código.
- [ ] Evidências registradas.

---

## 10. Referências

- Microsoft Learn --- `net use`: <https://learn.microsoft.com/windows-server/administration/windows-commands/net-use>
- Guia da Aula 11: [`../README.md`](../README.md)
- Documentação da UC7: [`../../../../README.md`](../../../../README.md)
