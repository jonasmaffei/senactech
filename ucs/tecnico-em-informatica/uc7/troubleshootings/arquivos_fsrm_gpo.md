# Troubleshooting - Arquivos, FSRM, VSS e GPO

## 1. Pasta compartilhada nega acesso

### Ordem de verificação

1. **Compartilhamento existe?**
   ```cmd
   \\DC01\Financeiro
   ```
2. **Usuário está no grupo correto?**
   ```cmd
   whoami /groups
   ```
3. **Permissão de compartilhamento** (SMB).
4. **Permissão NTFS** (aba Segurança).
5. **Acesso efetivo**: a permissão mais restritiva entre SMB e NTFS vence.

### Regra prática

| Situação | Resultado |
| :--- | :--- |
| SMB permite, NTFS nega | Acesso negado |
| SMB nega, NTFS permite | Acesso negado |
| Ambos permitem | Acesso liberado |

### Causas comuns

| Sintoma | Causa | Correção |
| :--- | :--- | :--- |
| Todos recebem acesso negado | Falta permissão NTFS para o grupo | Adicionar grupo na aba Segurança |
| Só um usuário não acessa | Usuário fora do grupo | Adicionar ao grupo e refazer logon |
| Acesso funciona no servidor, não no cliente | Permissão de compartilhamento | Revisar aba Compartilhamento |
| Grupo certo, mas acesso negado | Herança ou permissão explícita de negação | Conferir acesso efetivo |
| Alterou grupo e não funcionou | Sessão antiga | Logoff/logon ou `gpupdate /force` |

---

## 2. Cota do FSRM não funciona

| Sintoma | Causa | Correção |
| :--- | :--- | :--- |
| Cota criada, mas não bloqueia | Configurada como **Soft Quota** | Alterar para **Hard Quota** |
| Cota não aparece na pasta | Caminho errado | Conferir `D:\Compartilhamento\...` |
| Cota bloqueia antes do limite | Pasta já tem arquivos | Conferir uso atual no FSRM |
| Evento não aparece | Notificações não configuradas | Configurar alerta/evento no template |
| Cota não se aplica a subpastas | Cota por pasta, não por volume | Criar cota no volume ou em cada pasta |

### Conferir

```powershell
Get-FsrmQuota
Get-FsrmQuota -Path "D:\Compartilhamento\Financeiro"
```

---

## 3. Triagem de arquivos não bloqueia

| Sintoma | Causa | Correção |
| :--- | :--- | :--- |
| Arquivo `.mp3` é gravado | Regra não está na pasta certa | Conferir caminho da File Screen |
| Regra existe, mas não bloqueia | Modo **Passive** | Mudar para **Active** |
| Extensão não é bloqueada | Grupo de arquivos não inclui a extensão | Editar o file group |
| Só alguns usuários são bloqueados | Exceção de grupo | Revisar exceções da regra |
| Cópia falha, mas arquivo local funciona | Regra só vale no servidor | Testar em `\\DC01\...` |

### No laboratório

- Pasta: `D:\Compartilhamento\Secretaria`
- Modelo: **Block Audio and Video Files**
- Teste: copiar `musica.mp3` ou `video.mp4` pelo cliente.

---

## 4. Cópias de sombra não restauram

| Sintoma | Causa | Correção |
| :--- | :--- | :--- |
| Aba **Versões Anteriores** vazia | VSS não habilitado no volume | Habilitar em `D:` |
| Não há versão recente | Nenhuma cópia criada | Clicar em **Create Now** |
| Versão existe, mas arquivo não volta | Arquivo não existia na cópia | Criar nova cópia e repetir o teste |
| Restauração falha no cliente | Componente de cliente ausente | Restaurar no servidor ou instalar o componente |
| Cópias somem | Volume sem espaço ou recriado | Reservar espaço e revisar configuração |

### Conferir no servidor

```cmd
vssadmin list shadows /for=D:
```

> VSS não substitui backup. Se o disco falhar, as cópias podem ser perdidas.

---

## 5. GPO não aplica

| Sintoma | Causa | Correção |
| :--- | :--- | :--- |
| GPO não aparece no cliente | Link errado, herança bloqueada ou filtro | Conferir link, herança e segurança |
| Política de senha não muda | Configurada em OU | Editar **Default Domain Policy** |
| Unidade `Z:` não aparece | GPO de usuário fora do escopo | Conferir OU do usuário e link |
| Configuração volta ao padrão | Outra GPO tem precedência | Revisar LSDOU e **Enforced** |
| Alteração não chega | Cache de política | `gpupdate /force` e novo logon |

### Diagnóstico

```cmd
gpupdate /force
gpresult /r
gpresult /h C:\relatorio_gpo.html
rsop.msc
```

### Ordem LSDOU

```text
Local → Site → Domínio → OU
```

A última aplicada vence, salvo GPO **Enforced**.

---

## 6. Comandos úteis

```cmd
whoami /groups
gpresult /r
gpupdate /force
vssadmin list shadows /for=D:
```

```powershell
Get-FsrmQuota
Get-FsrmFileScreen
Get-GPO -All
Get-GPInheritance -Target "OU=NexaTech,DC=nexatech,DC=local"
```
