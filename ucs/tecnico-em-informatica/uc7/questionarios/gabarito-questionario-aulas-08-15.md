# Gabarito - Questionário do Bloco 2

> **UC7 - Sistemas Operacionais de Redes Locais (Servidores)**  
> **Bloco 2 - Windows Server** · Aulas 08 a 15  
> **Questionário:** [`questionario-aulas-08-15.md`](questionario-aulas-08-15.md)  
> **Entrega:** até **11/12/2026**

Este gabarito apresenta respostas esperadas e critérios de correção. Nas questões abertas, respostas equivalentes devem ser aceitas desde que mantenham o conceito correto.

---

## Parte 1 - Windows Server, AD DS e ingresso

### 1. Alternativa correta: **b) Desktop Experience**

**Critério:** identificar a instalação com interface gráfica completa.

---

### 2. Resposta esperada

O servidor precisa de IP fixo e nome definido porque o AD DS e o DNS dependem de um endereço estável. O controlador registra serviços no DNS e os clientes precisam localizá-lo sempre no mesmo IP/nome. Trocar IP ou nome depois pode quebrar a resolução, os registros SRV e o ingresso dos clientes.

**Critério:** citar estabilidade do endereço e dependência de DNS/AD.

---

### 3. Resposta esperada

Três entre:
- nome do computador;
- IP fixo, máscara, gateway e DNS;
- fuso horário;
- atualizações do Windows;
- ativação;
- administração remota (RSAT, WinRM, Windows Admin Center).

**Critério:** citar três configurações coerentes.

---

### 4. Alternativa correta: **b) Um conjunto de domínios que compartilham esquema e catálogo global**

**Critério:** diferenciar floresta de domínio e de computador.

---

### 5. Resposta esperada

O AD DS armazena e organiza usuários, grupos, computadores, unidades organizacionais (OUs), políticas e informações de autenticação/autorização. Ele funciona como um banco de diretório consultado por LDAP e usado na autenticação Kerberos.

**Critério:** citar pelo menos usuários, grupos/computadores e autenticação.

---

### 6. Resposta esperada

Porque o AD publica registros **SRV** no DNS. O cliente consulta esses registros para localizar o controlador de domínio e os serviços LDAP/Kerberos. Sem DNS correto, o cliente não encontra o DC, não ingressa no domínio e o login de domínio falha.

**Critério:** relacionar AD → SRV → localização do DC.

---

### 7. Resposta esperada

1. Instalar a função **AD DS**.
2. Abrir a promoção e escolher **Adicionar uma nova floresta**.
3. Informar o domínio `nexatech.local`.
4. Definir a senha de **DSRM**.
5. Manter **DNS** e **Catálogo Global** marcados.
6. Concluir a verificação de pré-requisitos e instalar.
7. Reiniciar.
8. Validar com `nltest` e `dcdiag`.

**Critério:** citar instalação da função, nova floresta, domínio, DSRM, DNS e reinício/validação.

---

### 8. Alternativa correta: **b) `192.168.10.2`**

**Critério:** o cliente deve usar o DC01 como DNS preferencial.

---

### 9. Resposta esperada

O computador cria uma **conta de computador** no AD, estabelece um **canal seguro** com o domínio e passa a receber políticas do domínio. A partir daí, pode autenticar usuários de domínio e acessar recursos conforme seus grupos.

**Critério:** citar conta de computador e autenticação/políticas de domínio.

---

### 10. Resposta esperada

- `whoami /fqdn` → mostra o usuário no formato `usuario@nexatech.local`.
- `echo %USERDOMAIN%` → mostra `NEXATECH`.

Opcionalmente, `whoami /groups` mostra os grupos do usuário.

**Critério:** citar os comandos e a saída esperada.

---

## Parte 2 - OUs, DNS e DHCP

### 11. Resposta esperada

Três entre:
- DNS preferencial do cliente aponta para `192.168.10.2`?
- `ping 192.168.10.2` funciona?
- `nslookup nexatech.local` responde?
- o registro SRV `_ldap._tcp.dc._msdcs.nexatech.local` existe?
- as VMs estão na mesma rede interna do VirtualBox?
- data/hora do cliente e do DC estão próximas?
- a credencial usada tem permissão?

**Critério:** citar três verificações coerentes, sendo idealmente DNS, rede e credencial.

---

### 12. Alternativa correta: **b) A OU organiza objetos e o grupo concede permissões**

**Critério:** diferenciar organização administrativa de autorização.

---

### 13. Resposta esperada

**AGDLP** significa:

- **A** — Accounts: contas de usuário;
- **G** — Global groups: grupos globais;
- **DL** — Domain Local groups: grupos locais de domínio;
- **P** — Permissions: permissões.

O usuário entra em um grupo global; o grupo global entra em um grupo local de domínio; a permissão é aplicada ao grupo local. Isso facilita a administração e reduz a atribuição de permissões usuário por usuário.

**Critério:** explicar a sigla e a relação entre os grupos.

---

### 14. Resposta esperada (exemplo)

| Campo | Valor |
| :--- | :--- |
| Nome completo | Ana Financeiro |
| SamAccountName | `ana.financeiro` |
| UPN | `ana.financeiro@nexatech.local` |
| OU | `Financeiro` |
| Grupo | `GG_Financeiro` |
| Senha | `Senha@2026` |

**Critério:** aceitar outros nomes coerentes, desde que UPN, OU e grupo estejam corretos.

---

### 15. Resposta esperada

Porque o grupo centraliza a permissão: ao entrar ou sair da equipe, basta alterar a associação do usuário. Isso reduz trabalho, evita permissões esquecidas, facilita auditoria e aplica o menor privilégio. Permissões individuais não escalam e aumentam o risco de erro.

**Critério:** citar escalabilidade, padronização e redução de erro.

---

### 16. Alternativa correta: **b) Nome para IP**

**Critério:** diferenciar zona direta de reversa.

---

### 17. Resposta esperada

- **A:** nome do host para IPv4.
- **CNAME:** apelido que aponta para outro nome.
- **PTR:** IP para nome, usado na zona reversa.
- **SRV:** localiza um serviço por protocolo, porta e prioridade; é essencial para o AD.

**Critério:** acertar pelo menos três das quatro funções.

---

### 18. Resposta esperada

- Zona reversa: `10.168.192.in-addr.arpa`.
- PTR do DC01: `2.10.168.192.in-addr.arpa` → `dc01.nexatech.local`.

**Critério:** inverter os octetos corretamente e associar o `.2` ao DC01.

---

### 19. Resposta esperada

O cliente provavelmente não está usando o DC01 como DNS. A causa mais provável é DNS preferencial errado, cache antigo ou zona/registro ausente. Correção: configurar DNS `192.168.10.2`, executar `ipconfig /flushdns` e testar `nslookup nexatech.local`.

**Critério:** apontar DNS do cliente e/ou cache como causa.

---

### 20. Alternativa correta: **b) Discover → Offer → Request → Acknowledge**

**Critério:** ordem correta do DORA.

---

### 21. Resposta esperada

- **Escopo:** faixa de IPs que o DHCP pode distribuir.
- **Exclusão:** faixa dentro do escopo que não pode ser entregue.
- **Reserva:** IP fixo associado ao MAC de um equipamento.
- **Lease:** tempo de concessão do IP antes da renovação.

**Critério:** diferenciar os quatro conceitos.

---

### 22. Resposta esperada

| Opção | Função | Valor |
| :---: | :--- | :--- |
| 003 | Gateway padrão | `192.168.10.1` |
| 006 | Servidor DNS | `192.168.10.2` |
| 015 | Nome do domínio | `nexatech.local` |

**Critério:** valores corretos; aceitar vírgula/lista no DNS se incluir `192.168.10.2`.

---

### 23. Resposta esperada

`169.254.x.x` é um endereço **APIPA**, gerado pelo Windows quando não consegue contato com um servidor DHCP. Causas possíveis: serviço DHCP parado, servidor não autorizado no AD, escopo inativo/esgotado, rede interna errada ou cabo/adaptador desconectado.

**Critério:** citar APIPA e duas causas coerentes.

---

## Parte 3 - Arquivos, FSRM e GPOs

### 24. Alternativa correta: **c) A mais restritiva**

**Critério:** entender que SMB e NTFS são avaliados em conjunto.

---

### 25. Resposta esperada

- **Cota rígida:** bloqueia a gravação quando o limite é atingido.
- **Cota suave:** não bloqueia; apenas registra alerta/evento.
- **Triagem de arquivos:** bloqueia ou monitora tipos de arquivo definidos por grupo/extensão.

**Critério:** diferenciar hard/soft e explicar screening.

---

### 26. Resposta esperada

Criar uma **exceção** na regra de triagem para o usuário/grupo autorizado ou para o tipo de arquivo necessário, mantendo o bloqueio para os demais. Também é possível usar o modo passivo para monitorar antes de bloquear. O ideal é não desativar a regra para todos.

**Critério:** propor exceção direcionada, não desligar a triagem globalmente.

---

### 27. Alternativa correta: **b) Local → Site → Domínio → OU**

**Critério:** ordem LSDOU.

---

### 28. Resposta esperada

- **Herança:** a OU filha recebe GPOs vinculadas à OU pai.
- **Block Inheritance:** a OU filha ignora as GPOs herdadas.
- **Enforced:** a GPO tem precedência e não é bloqueada por herança.
- **Filtragem de segurança:** define quais usuários/grupos/computadores recebem a GPO.

**Critério:** explicar os quatro conceitos.

---

### 29. Resposta esperada

- `gpupdate /force`: força a atualização das políticas.
- `gpresult /r`: mostra um resumo das GPOs aplicadas.
- `gpresult /h arquivo.html`: gera relatório completo em HTML.
- `rsop.msc`: abre o console de resultado das políticas.

**Critério:** citar pelo menos três comandos com a função correta.

---

### 30. Resposta esperada

Roteiro com pelo menos quatro verificações:

1. A GPO está vinculada à OU correta do usuário/computador?
2. O objeto está no escopo da GPO (filtro de segurança)?
3. Há **Block Inheritance** ou outra GPO com precedência?
4. A GPO está habilitada?
5. `gpupdate /force` foi executado?
6. `gpresult /r` ou `gpresult /h` confirma a aplicação?
7. O item de mapeamento está com ação **Update**, caminho `\\DC01\...` e letra `Z:` corretos?
8. O cliente está no domínio e consegue acessar o compartilhamento?

**Critério:** citar pelo menos quatro verificações coerentes entre link, escopo, herança, atualização e conteúdo da GPO.

---

## Sugestão de correção

| Tipo de questão | Critério |
| :--- | :--- |
| Múltipla escolha | Resposta exata. |
| Conceitual | Ideia central correta, mesmo com palavras diferentes. |
| Aplicação | Diagnóstico coerente + correção adequada. |
| Procedimento | Ordem lógica e comandos/configurações corretos. |

**Distribuição sugerida:** 30 questões, 0,33 ponto cada, total 10,0.

---

> Voltar ao [questionário](questionario-aulas-08-15.md) · [índice de questionários](README.md)
