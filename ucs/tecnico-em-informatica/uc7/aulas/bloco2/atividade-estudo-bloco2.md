# Atividade de estudo e avaliação - Bloco 2: Windows Server

> **UC7 - Sistemas Operacionais de Redes Locais (Servidores)** · Técnico em Informática · Senac  
> **Bloco 2 - Windows Server** · Aulas 08 a 15  
> **Público:** alunos que não entregaram as práticas de laboratório do bloco  
> **Formato:** individual · **Consulta:** material próprio e resumo do bloco, sem internet  
> **Duração sugerida:** 4 h de estudo + 2 h de avaliação  
> **Valor:** 100 pontos  
> **Entrega:** um PDF único, conforme a seção 8

**Nome:** ______________________________________  
**Turma:** __________________  
**Data:** ____ / ____ / ________

---

## 1. Por que esta atividade existe

As práticas de laboratório do Bloco 2 comprovam que o aluno sabe **montar** um ambiente Windows Server: promover o domínio, ingressar clientes, organizar o AD, configurar DNS, DHCP, arquivos e GPOs. Quem não entregou essas práticas precisa de outra forma de demonstrar o mesmo aprendizado.

Esta atividade **não é um resumo para copiar**: ela tem duas fases.

1. **Fase de estudo dirigido** - o aluno estuda os oito temas do bloco com roteiro e checkpoints.
2. **Fase de avaliação** - o aluno resolve, sozinho, questões objetivas, casos de diagnóstico e um projeto de infraestrutura.

O foco da avaliação é o **raciocínio de administração**: entender a cadeia de dependências do bloco, diagnosticar erros comuns e justificar decisões de configuração. Por isso, ela pode ser feita **sem a VM ligada**, usando o resumo, os guias das aulas e os roteiros de laboratório como material de consulta.

### O que a atividade avalia

| Aula | Conteúdo | Como aparece na avaliação |
| :---: | :--- | :--- |
| **08** | Instalação e configuração inicial | Escolha de edição/interface e pré-requisitos do servidor |
| **09** | AD DS e controlador de domínio | Conceitos de domínio, floresta e dependência do DNS |
| **10** | Ingresso de clientes | Diagnóstico de falha de ingresso e comandos de validação |
| **11** | OUs, grupos e usuários | Estrutura organizacional, AGDLP e menor privilégio |
| **12** | DNS | Zonas direta/reversa, registros A, CNAME, PTR e SRV |
| **13** | DHCP | DORA, escopo, exclusão, reserva, opções 003/006/015 |
| **14** | Arquivos, FSRM e VSS | SMB x NTFS, cota rígida/suave, triagem e cópias de sombra |
| **15** | GPOs | Escopo, herança, precedência e diagnóstico com `gpresult` |

---

## 2. Fase 1 - Estudo dirigido (obrigatória)

Estude os materiais abaixo **antes** de resolver a avaliação. O objetivo não é decorar: é conseguir explicar o *porquê* de cada configuração.

### 2.1 Material de estudo

| Ordem | Material | O que extrair |
| :---: | :--- | :--- |
| 1 | [Resumo teórico do Bloco 2](resumo/README.md) | Conceitos e relações entre AD, DNS, DHCP, arquivos e GPO |
| 2 | [Questionário das aulas 08-15](../../questionarios/questionario-aulas-08-15.md) | Perguntas de revisão e lacunas de entendimento |
| 3 | [Aula 08 - Instalação](aula08/README.md) | Edições, interfaces e configuração inicial |
| 4 | [Aula 09 - AD DS](aula09/README.md) | Domínio, floresta, DC e promoção |
| 5 | [Aula 10 - Ingresso](aula10/README.md) | DNS do cliente, ingresso e login de domínio |
| 6 | [Aula 11 - OUs, grupos e usuários](aula11/README.md) | Estrutura do AD, grupos e AGDLP |
| 7 | [Aula 12 - DNS](aula12/README.md) | Zonas, registros e testes de resolução |
| 8 | [Aula 13 - DHCP](aula13/README.md) | Escopo, opções, reservas e autorização |
| 9 | [Aula 14 - Arquivos e FSRM](aula14/README.md) | SMB, NTFS, cotas, triagem e VSS |
| 10 | [Aula 15 - GPOs](aula15/README.md) | Escopo, herança, precedência e `gpresult` |
| 11 | [Troubleshootings](../../troubleshootings/README.md) | Sintomas e correções dos erros mais comuns |

> **Dica de estudo:** para cada aula, leia o guia, o roteiro de laboratório e a atividade. Depois tente explicar em voz alta, em 2 minutos, o que o serviço faz e de que ele depende. Se travar, volte ao resumo.

### 2.2 Checkpoints de estudo

Marque cada item somente quando conseguir explicar **sem consultar o texto**.

- [ ] **Aula 08** - Diferencio Standard de Datacenter e Desktop Experience de Server Core. Sei por que o servidor precisa de IP fixo e nome definido antes do AD DS.
- [ ] **Aula 09** - Explico domínio, árvore, floresta, OU e controlador de domínio. Sei por que o AD depende do DNS e o que é um registro SRV.
- [ ] **Aula 10** - Explico por que o cliente precisa apontar para o DC no DNS e o que acontece no ingresso (conta de computador, canal seguro, GPO padrão).
- [ ] **Aula 11** - Distingo OU de grupo e sei aplicar o modelo AGDLP. Entendo o princípio do menor privilégio.
- [ ] **Aula 12** - Sei montar o nome de uma zona reversa `/24` e a diferença entre A, CNAME, PTR e SRV.
- [ ] **Aula 13** - Explico DORA, escopo, exclusão, reserva, lease e as opções 003, 006 e 015. Sei por que o DHCP precisa ser autorizado no AD.
- [ ] **Aula 14** - Explico a regra da permissão mais restritiva entre SMB e NTFS, a diferença entre cota rígida e suave, a triagem e o papel do VSS.
- [ ] **Aula 15** - Explico a ordem LSDOU, herança, `Block Inheritance`, `Enforced` e filtragem de segurança. Sei diagnosticar com `gpupdate` e `gpresult`.

### 2.3 Registro de estudo (entregar junto)

Para **cada aula (08 a 15)**, escreva **3 a 5 linhas** respondendo:

1. Qual é a função principal do serviço/conteúdo?
2. De qual outro serviço ele depende?
3. Qual foi a maior dúvida e como você a resolveu?

Esse registro vale como comprovação de estudo e compõe a nota de organização (seção 9). Não é para copiar o resumo: use suas palavras.

---

## 3. Fase 2 - Avaliação

A avaliação tem quatro partes. Resolva **todas** e mostre o raciocínio, não apenas a resposta final.

| Parte | Conteúdo | Pontos |
| :---: | :--- | :---: |
| **A** | Questões objetivas (12 itens) | 30 |
| **B** | Casos de diagnóstico (5 casos) | 30 |
| **C** | Projeto de infraestrutura | 25 |
| **D** | Reflexão crítica (3 questões) | 15 |
| **Total** | | **100** |

---

## 4. Parte A - Questões objetivas (30 pontos)

> **Instrução:** cada item vale **2,5 pontos**. Nas questões de múltipla escolha, marque **uma** alternativa. Nas questões abertas curtas, responda em até 3 linhas.

**A1.** Qual opção de instalação do Windows Server oferece interface gráfica completa?

a) Server Core  
b) Desktop Experience  
c) Nano Server  
d) Hyper-V Server

Resposta: ____

---

**A2.** Por que o servidor deve receber **IP fixo** e **nome definido** antes da instalação do AD DS?

Resposta:

<br><br>

---

**A3.** Em Active Directory, uma **floresta** é:

a) um único computador cliente  
b) um conjunto de domínios que compartilham esquema e catálogo global  
c) uma pasta compartilhada do servidor  
d) um escopo de DHCP

Resposta: ____

---

**A4.** O Active Directory publica registros **SRV** no DNS. Para que eles servem?

a) Para armazenar senhas dos usuários  
b) Para localizar os serviços do domínio, como LDAP e Kerberos  
c) Para reservar endereços IP  
d) Para bloquear arquivos multimídia

Resposta: ____

---

**A5.** Um cliente precisa ingressar no domínio `nexatech.local`, cujo `DC01` é `192.168.10.2`. Qual deve ser o **DNS preferencial** do cliente?

a) `192.168.10.1`  
b) `192.168.10.2`  
c) `8.8.8.8`  
d) `127.0.0.1`

Resposta: ____

---

**A6.** Qual é a diferença entre uma **OU** e um **grupo de segurança**?

a) A OU concede permissões e o grupo organiza objetos  
b) A OU organiza objetos e o grupo concede permissões  
c) Os dois servem apenas para armazenar computadores  
d) Não há diferença

Resposta: ____

---

**A7.** No modelo **AGDLP**, qual é a ordem correta?

a) Permissões → Contas → Grupos globais → Grupos locais de domínio  
b) Contas → Grupos globais → Grupos locais de domínio → Permissões  
c) Grupos globais → Contas → Permissões → Grupos locais de domínio  
d) Contas → Permissões → Grupos globais → Grupos locais de domínio

Resposta: ____

---

**A8.** Para a rede `192.168.10.0/24`, qual é o nome da **zona de pesquisa reversa**?

a) `192.168.10.in-addr.arpa`  
b) `10.168.192.in-addr.arpa`  
c) `168.192.10.in-addr.arpa`  
d) `nexatech.local.reverse`

Resposta: ____

---

**A9.** Qual é a ordem correta do processo DHCP (**DORA**)?

a) Offer → Discover → Acknowledge → Request  
b) Discover → Offer → Request → Acknowledge  
c) Request → Offer → Discover → Acknowledge  
d) Discover → Request → Offer → Acknowledge

Resposta: ____

---

**A10.** No DHCP, a opção **006** configura qual informação para o cliente?

a) Gateway padrão  
b) Servidor DNS  
c) Nome do domínio  
d) Tempo de concessão

Resposta: ____

---

**A11.** Quando as permissões de compartilhamento (**SMB**) e **NTFS** entram em conflito, qual prevalece?

a) A permissão SMB, sempre  
b) A permissão NTFS, sempre  
c) A mais restritiva  
d) A mais permissiva

Resposta: ____

---

**A12.** Qual é a ordem de aplicação das GPOs (**LSDOU**)?

a) OU → Domínio → Site → Local  
b) Local → Site → Domínio → OU  
c) Domínio → Local → OU → Site  
d) Site → OU → Local → Domínio

Resposta: ____

---

## 5. Parte B - Casos de diagnóstico (30 pontos)

> **Instrução:** cada caso vale **6 pontos** (2 pela causa, 2 pela correção e 2 pela justificativa/comando). Use o material de estudo como apoio.

### Caso B1 - Ingresso no domínio falha

O `CLI02` não consegue ingressar no domínio `nexatech.local`. O técnico executou `ipconfig /all` e obteve:

```text
Adaptador Ethernet:
   Descrição . . . . . . . . : Intel PRO/1000 MT Desktop
   Endereço IPv4 . . . . . . : 192.168.10.101
   Máscara de Sub-rede . . . : 255.255.255.0
   Gateway Padrão . . . . . : 192.168.10.1
   Servidor DNS . . . . . . : 8.8.8.8
```

Ao tentar ingressar, aparece **"O domínio especificado não existe ou não pôde ser contatado"**.

1. Qual é a causa mais provável?
2. Qual é a correção?
3. Cite **dois comandos** que confirmam a resolução do problema.

Resposta:

<br><br><br><br>

---

### Caso B2 - Cliente recebe `169.254.x.x`

Um cliente configurado para obter IP automaticamente exibe:

```text
Endereço IPv4. . . . . . . .  : 169.254.23.17
Máscara de Sub-rede . . . . . : 255.255.0.0
Gateway Padrão. . . . . . . . :
Servidor DHCP . . . . . . . . : 255.255.255.255
```

No servidor, o escopo `NexaTech-LAN` existe e está ativo, mas o servidor DHCP **não foi autorizado** no Active Directory.

1. O que significa o endereço `169.254.x.x`?
2. Qual é a causa provável no contexto do enunciado?
3. O que deve ser feito no servidor e no cliente para corrigir?

Resposta:

<br><br><br><br>

---

### Caso B3 - Permissões efetivas

A pasta `\\DC01\Comercial` tem as seguintes permissões:

| Camada | Grupo/Usuário | Permissão |
| :--- | :--- | :--- |
| Compartilhamento (SMB) | `Todos` | Controle total |
| Compartilhamento (SMB) | `GG_Comercial` | Alterar |
| NTFS | `GG_Comercial` | Modificar |
| NTFS | `Usuários` | Leitura e execução |
| NTFS | `Administradores` | Controle total |

O usuário `bruno.suporte` faz parte apenas de `Usuários` e `GG_Suporte`.

1. Bruno consegue abrir a pasta pela rede? Justifique.
2. Bruno consegue **criar** um arquivo na pasta? Justifique.
3. Que ajuste reduziria o acesso de Bruno sem remover a permissão dos administradores?

Resposta:

<br><br><br><br>

---

### Caso B4 - GPO da unidade `Z:` não aplica

A GPO `GPO-Comercial-Padrao` mapeia a unidade `Z:` e está **vinculada ao domínio** `nexatech.local`. O usuário `ana.comercial` está na OU `NexaTech/Comercial`. No cliente, após `gpupdate /force`, a unidade `Z:` não aparece.

O `gpresult /r /scope:user` mostra:

```text
Objetos de Política de Grupo aplicados:
    Default Domain Policy
```

1. Por que a GPO não aparece no `gpresult` da Ana?
2. Qual é a correção no Gerenciamento de Política de Grupo?
3. Que comando confirma a aplicação após a correção?

Resposta:

<br><br><br><br>

---

### Caso B5 - Cota e triagem não bloqueiam

No `DC01`, o administrador configurou:

- uma **cota suave** de `200 MB` em `D:\Compartilhamento\Comercial`;
- uma **triagem** em `D:\Compartilhamento\Comercial` para bloquear `*.mp3` e `*.mp4`.

A usuária Ana copiou um arquivo de `220 MB` e um `musica.mp3` para a pasta. **Os dois arquivos foram aceitos.**

1. Por que a cota não bloqueou o arquivo de `220 MB`?
2. Por que a triagem não bloqueou o `.mp3`? Cite **duas** verificações.
3. Qual é a diferença entre cota rígida e cota suave? E qual é o papel do VSS nesse cenário?

Resposta:

<br><br><br><br>

---

## 6. Parte C - Projeto de infraestrutura (25 pontos)

> **Cenário:** a **Vale Verde Contabilidade** abrirá uma filial com 20 estações. Você foi encarregado de projetar a infraestrutura local com base no que foi estudado no Bloco 2. **Não é necessário montar as VMs**: entregue o projeto preenchido e justificado.

### 6.1 Dados do cenário

- Domínio: `valeverde.local` · NetBIOS: `VALEVERDE`
- Rede local: `10.30.40.0/24` · Gateway: `10.30.40.1`
- Servidor previsto: `VV-DC01` (AD DS + DNS + DHCP + arquivos)
- Setores: `Contabil`, `Fiscal`, `Administrativo`
- Usuários de exemplo: `helena.contabil`, `marcos.fiscal`, `sofia.admin`
- Impressora do Fiscal com MAC `08-00-27-BB-11-22`
- Estações recebem IP por DHCP a partir de `10.30.40.100`

### 6.2 Entregáveis do projeto

Preencha as tabelas e responda às justificativas.

**a) Endereçamento e serviços (5 pts)**

| Item | Valor definido |
| :--- | :--- |
| Nome do servidor | |
| IP do servidor | |
| Máscara | |
| Gateway | |
| DNS preferencial do servidor | |
| DNS preferencial das estações | |
| Faixa DHCP | |
| Exclusões | |
| Reserva da impressora | |

**b) Estrutura do Active Directory (5 pts)**

| OU | Grupo global | Usuário | UPN |
| :--- | :--- | :--- | :--- |
| Contabil | | `helena.contabil` | |
| Fiscal | | `marcos.fiscal` | |
| Administrativo | | `sofia.admin` | |
| Estacoes | - | - | - |

**c) DNS (4 pts)**

| Registro | Nome | Valor |
| :--- | :--- | :--- |
| A | `vv-dc01` | |
| CNAME | `intranet` | |
| Zona reversa | | |
| PTR do servidor | | |

Explique, em duas linhas, por que o cliente precisa usar o DNS do servidor para ingressar no domínio.

<br><br>

**d) Permissões de arquivos (5 pts)**

A pasta `\\VV-DC01\Contabil` deve ser acessível **somente** por `GG_Contabil` (alterar/modificar) e administradores.

| Camada | Grupo | Permissão |
| :--- | :--- | :--- |
| Compartilhamento (SMB) | | |
| NTFS | | |

Explique a regra da permissão mais restritiva e por que o grupo `Todos` deve ser removido.

<br><br>

**e) GPOs (3 pts)**

| GPO | Vínculo (OU) | Configuração principal |
| :--- | :--- | :--- |
| `GPO-Contabil-Padrao` | | Mapear `Z:` para `\\VV-DC01\Contabil` |
| `GPO-Seguranca-Telas` | | Bloqueio de tela em 600 s com senha |

**f) Justificativa técnica (3 pts)**

Explique a cadeia de dependências do projeto: **DNS → ingresso → autenticação → grupo → permissão → GPO**. Use o cenário da Vale Verde como exemplo.

<br><br><br>

---

## 7. Parte D - Reflexão crítica (15 pontos)

> **Instrução:** cada questão vale **5 pontos**. Responda em até 6 linhas, com justificativa.

**D1.** O Active Directory depende do DNS. Descreva o que acontece com o ingresso de um cliente e com a autenticação dos usuários se o DNS estiver incorreto, mesmo que o IP e a senha estejam corretos.

<br><br><br>

**D2.** Por que as permissões devem ser concedidas a **grupos** e não a usuários individuais? Relacione sua resposta ao modelo AGDLP e ao princípio do menor privilégio.

<br><br><br>

**D3.** Explique a diferença entre **cota rígida**, **cota suave**, **triagem de arquivos** e **cópias de sombra (VSS)**. Por que o VSS **não substitui** um backup?

<br><br><br>

---

## 8. Entrega e regras

1. A atividade é **individual**. O texto deve ser escrito com suas palavras.
2. É permitida consulta ao **material próprio** (resumo, guias, roteiros e anotações). **Não** é permitido acessar internet, colegas ou gabaritos.
3. Entregue **um PDF único** com, nesta ordem:
   - identificação;
   - registro de estudo (seção 2.3);
   - Parte A;
   - Parte B;
   - Parte C;
   - Parte D.
4. Nas questões de diagnóstico, **não basta dizer "está errado"**: informe a causa, a correção e como confirmar.
5. O professor pode solicitar uma **defesa oral de 3 a 5 minutos** para confirmar autoria. Sem defesa, a nota pode ficar limitada a 60%.
6. Trabalhos com trechos copiados de colegas, da internet ou de gabaritos serão tratados conforme as regras da instituição.

---

## 9. Critérios de avaliação

| Parte | Critério | Pontos |
| :---: | :--- | :---: |
| **A** | Respostas corretas e justificadas | 30 |
| **B** | Identificação da causa, correção e comando/justificativa em cada caso | 30 |
| **C** | Coerência do endereçamento, AD, DNS, permissões e GPO; justificativa técnica | 25 |
| **D** | Clareza conceitual e uso de exemplos do cenário | 15 |
| **Total** | | **100** |

### 9.1 Critérios de aceite mínimos

A atividade é considerada **suficiente** quando o aluno:

- acerta pelo menos **60% da Parte A** (18 de 30);
- identifica corretamente a causa em **pelo menos 4 dos 5 casos** da Parte B;
- entrega a Parte C com **endereçamento, estrutura do AD e permissões coerentes**;
- responde às três questões da Parte D com justificativa;
- entrega o **registro de estudo** das oito aulas.

> **Validação mínima:** sem o registro de estudo e sem a identificação de causa nos casos de DNS/ingresso, DHCP e GPO, a atividade não comprova a recuperação do encadeamento do bloco. Nesse caso, o professor deve agendar uma defesa oral ou uma atividade complementar.

### 9.2 Rubrica qualitativa

| Dimensão | Insuficiente (0-5) | Em desenvolvimento (6-7) | Esperado (8-9) | Excelente (10) |
| :--- | :--- | :--- | :--- | :--- |
| **Domínio e DNS** | Não explica a dependência DNS → AD | Explica parcialmente | Explica ingresso, SRV e resolução direta/reversa | Diagnostica falhas e propõe correção |
| **AD e governança** | Confunde OU, grupo e usuário | Estrutura incompleta | OUs, grupos, UPN e AGDLP corretos | Aplica menor privilégio e justifica |
| **DHCP** | Não entende DORA ou opções | Escopo correto, opções incompletas | Escopo, exclusões, reserva e opções corretos | Explica riscos da opção 006 errada |
| **Arquivos** | Não distingue SMB de NTFS | Permissões corretas, sem quota/triagem | SMB + NTFS + cota + triagem corretos | Relaciona VSS, backup e auditoria |
| **GPO** | Não entende escopo | Aplica, mas sem diagnóstico | Escopo, herança e `gpresult` corretos | Explica precedência e filtragem |
| **Organização** | Entrega incompleta | Entrega parcial | PDF organizado e legível | Documento profissional e consistente |

---

## Anexo A - Gabarito e orientações do professor

> **Remover esta seção antes de publicar a atividade para os alunos.**

### A.1 Gabarito da Parte A

| Item | Resposta | Observação |
| :---: | :--- | :--- |
| **A1** | b) Desktop Experience | Server Core não tem GUI completa. |
| **A2** | O AD DS e o DNS usam o nome e o IP do servidor como referência; mudar depois quebra o domínio e os registros. | Aceitar: "o DC precisa de identidade estável na rede". |
| **A3** | b) Conjunto de domínios que compartilham esquema e catálogo global. | |
| **A4** | b) Localizar os serviços do domínio (LDAP, Kerberos, catálogo global). | |
| **A5** | b) `192.168.10.2` | O DNS do cliente deve apontar para o DC. |
| **A6** | b) A OU organiza objetos; o grupo concede permissões. | |
| **A7** | b) Contas → Grupos globais → Grupos locais de domínio → Permissões. | |
| **A8** | b) `10.168.192.in-addr.arpa` | Inverte os octetos da rede. |
| **A9** | b) Discover → Offer → Request → Acknowledge. | |
| **A10** | b) Servidor DNS. | 003 = gateway; 015 = domínio. |
| **A11** | c) A mais restritiva. | |
| **A12** | b) Local → Site → Domínio → OU. | A última aplicada vence, salvo `Enforced`. |

### A.2 Gabarito esperado da Parte B

**B1 - Ingresso no domínio**
- Causa: DNS preferencial `8.8.8.8`; o cliente não localiza os registros SRV do domínio.
- Correção: configurar DNS preferencial `192.168.10.2` e refazer o ingresso.
- Comandos: `nslookup nexatech.local`, `nslookup -type=SRV _ldap._tcp.dc._msdcs.nexatech.local`, `ping 192.168.10.2`, `w32tm /resync`.

**B2 - `169.254.x.x`**
- Causa: APIPA; o cliente não recebeu concessão DHCP. No cenário, o servidor DHCP não está autorizado no AD.
- Correção: autorizar o servidor DHCP no AD, ativar o escopo e executar `ipconfig /release` + `ipconfig /renew` no cliente.
- Complemento: conferir se o escopo está ativo e se o cliente está na mesma rede interna.

**B3 - Permissões efetivas**
- Bruno **abre** a pasta: SMB permite `Todos` e NTFS permite `Usuários` com leitura e execução.
- Bruno **não cria**: no NTFS ele tem apenas leitura; a permissão efetiva é a mais restritiva.
- Ajuste: remover `Todos` do compartilhamento e conceder SMB apenas a `GG_Comercial` (e administradores), mantendo o NTFS coerente.

**B4 - GPO não aplica**
- Causa: a GPO está vinculada ao domínio, mas o esperado é vinculá-la à OU `Comercial`; além disso, é preciso conferir se a Ana está na OU correta e se a filtragem de segurança não a exclui.
- Correção: desvincular do domínio e vincular a `NexaTech/Comercial`; executar `gpupdate /force`; refazer logon se necessário.
- Comando: `gpresult /r /scope:user` (ou `gpresult /h`).

**B5 - Cota e triagem**
- Cota **suave** apenas alerta; não bloqueia. Deve ser recriada como **rígida**.
- Triagem: conferir se a regra está aplicada na pasta correta, se o grupo de arquivos inclui as extensões e se a regra está habilitada; conferir também se o arquivo não foi renomeado ou copiado por caminho não coberto.
- Cota rígida bloqueia ao atingir o limite; suave só registra/alerta. O VSS cria versões point-in-time para recuperação rápida, mas não protege contra falha total do armazenamento; por isso não substitui backup.

### A.3 Gabarito esperado da Parte C

| Item | Valor esperado |
| :--- | :--- |
| Servidor | `VV-DC01` |
| IP do servidor | `10.30.40.10` (qualquer IP fixo fora do DHCP, coerente) |
| Máscara | `255.255.255.0` |
| Gateway | `10.30.40.1` |
| DNS do servidor | `127.0.0.1` |
| DNS das estações | `10.30.40.10` |
| Faixa DHCP | Ex.: `10.30.40.100`-`10.30.40.199` |
| Exclusões | Faixa reservada para servidores/impressoras, se aplicável |
| Reserva | MAC `08-00-27-BB-11-22` → IP fixo fora da faixa dinâmica |
| Zona reversa | `40.30.10.in-addr.arpa` |
| PTR do servidor | `10.30.40.10` → `vv-dc01.valeverde.local` |
| CNAME | `intranet` → `vv-dc01.valeverde.local` |
| SMB | `GG_Contabil` = Alterar; remover `Todos` |
| NTFS | `GG_Contabil` = Modificar; administradores = Controle total |
| GPO | `GPO-Contabil-Padrao` vinculada à OU `Contabil`; `GPO-Seguranca-Telas` vinculada ao domínio ou às OUs de usuários |
| Cadeia | DNS localiza o DC → cliente ingressa → autentica → token com grupos → permissão no arquivo → GPO aplicada pela OU |

> Aceitar variações coerentes de IP, faixa e nomes. O essencial é que o DNS das estações aponte para o servidor, que o DHCP não conflite com os IPs fixos, que as permissões usem grupos e que a GPO esteja vinculada ao escopo correto.

### A.4 Gabarito esperado da Parte D

- **D1:** sem o DNS correto, o cliente não localiza os registros SRV do DC; o ingresso falha e o login de domínio não é validado. IP e senha corretos não bastam.
- **D2:** grupos reduzem a manutenção e o erro; o usuário entra no grupo global, o grupo recebe a permissão. O menor privilégio evita acesso amplo e facilita auditoria.
- **D3:** cota rígida bloqueia; suave alerta; triagem bloqueia tipos de arquivo; VSS cria versões anteriores. VSS não é backup porque não protege contra perda total do volume, corrupção ou desastre.

### A.5 Orientações de aplicação

1. **Peso e prazo:** ajuste os pesos mantendo a soma em 100 e defina a data de entrega conforme o calendário da turma.
2. **Defesa oral:** use 3 a 5 minutos por aluno. Peça que explique um caso da Parte B e uma decisão da Parte C. Isso inibe cópia e confirma autoria.
3. **Variante anti-cópia:** troque o cenário da Parte C (nome da empresa, domínio, faixa de rede, setores e MAC) e os valores dos casos B1/B2. Mantenha a mesma estrutura de raciocínio.
4. **Aluno com acesso ao laboratório:** se quiser uma evidência prática adicional, peça um recorte de 20 minutos com `ipconfig /all`, `nslookup` e `gpresult`, sem alterar o restante da avaliação.
5. **Devolutiva:** corrija primeiro a causa apontada em cada caso; respostas que só descrevem o sintoma não demonstram domínio do conteúdo.

---

> **Referências:** [Resumo do Bloco 2](resumo/README.md) · [Questionário das aulas 08-15](../../questionarios/questionario-aulas-08-15.md) · [Prova prática do Bloco 2](prova-pratica-2h.md) · [Atividade integradora da Aula 11](aula11/atividades/atividade_integradora.md) · [Troubleshootings](../../troubleshootings/README.md) · [Recuperação](../../recuperacao/README.md)
