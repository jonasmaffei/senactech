# Atividade de estudo - Bloco 2: Windows Server

> **UC7 - Sistemas Operacionais de Redes Locais (Servidores)** · Técnico em Informática · Senac  
> **Bloco 2 - Windows Server** · Aulas 08 a 15  
> **Público:** alunos que não entregaram as práticas de laboratório  
> **Formato:** individual · **Consulta:** slides e roteiros de prática do bloco  
> **Entrega:** um PDF único

**Nome:** ______________________________________  
**Turma:** __________________  
**Data:** ____ / ____ / ________

---

## 1. Objetivo

Esta é uma **atividade de estudo**, sem pontuação. Ela serve como registro de aprendizagem e como forma de recuperar o conteúdo das práticas que não foram entregues.

Todas as respostas podem ser encontradas nos **slides das aulas 08 a 15** ou nos **roteiros de prática** do bloco. Não é necessário montar as VMs.

---

## 2. Material de estudo

| Aula | Tema | Slides | Prática |
| :---: | :--- | :--- | :--- |
| **08** | Instalação e configuração inicial | [Slides](aula08/apresentacao_aula08.html) | [Roteiro](aula08/laboratorio_virtual/README.md) |
| **09** | Active Directory Domain Services | [Slides](aula09/apresentacao_aula09.html) | [Roteiro](aula09/laboratorio_virtual/README.md) |
| **10** | Ingresso de clientes no domínio | [Slides](aula10/apresentacao_aula10.html) | [Roteiro](aula10/laboratorio_virtual/README.md) |
| **11** | OUs, grupos e usuários | [Slides](aula11/apresentacao_aula11.html) | [Roteiro](aula11/laboratorio_virtual/README.md) |
| **12** | DNS no Windows Server | [Slides](aula12/apresentacao_aula12.html) | [Roteiro](aula12/laboratorio_virtual/README.md) |
| **13** | DHCP no Windows Server | [Slides](aula13/apresentacao_aula13.html) | [Roteiro](aula13/laboratorio_virtual/README.md) |
| **14** | Arquivos, FSRM e cópias de sombra | [Slides](aula14/apresentacao_aula14.html) | [Roteiro](aula14/laboratorio_virtual/README.md) |
| **15** | GPOs e políticas de segurança | [Slides](aula15/apresentacao_aula15.html) | [Roteiro](aula15/laboratorio_virtual/README.md) |

---

## 3. Parte 1 - Questões de estudo

Responda em **2 a 4 linhas** cada, com suas palavras.

**1. (Aula 08)** Cite **três configurações** feitas logo após instalar o Windows Server e explique por que o servidor precisa de endereço IP fixo.

<br><br>

**2. (Aula 09)** O que é um **controlador de domínio** e qual é o seu papel na autenticação dos usuários?

<br><br>

**3. (Aula 09)** Explique por que o **DNS** é um pré-requisito para o funcionamento do Active Directory.

<br><br>

**4. (Aula 10)** Descreva o que acontece com o computador cliente quando ele **ingressa no domínio**. Inclua os conceitos de conta de computador e login de domínio.

<br><br>

**5. (Aula 11)** Explique a diferença entre **OU** e **grupo de segurança** e dê um exemplo prático de uso de cada um.

<br><br>

**6. (Aula 12)** Diferencie **zona direta** de **zona reversa** e explique a função dos registros **A**, **CNAME** e **PTR**.

<br><br>

**7. (Aula 13)** Explique os conceitos de **escopo**, **exclusão**, **reserva** e **lease** no DHCP.

<br><br>

**8. (Aula 14)** Qual é a diferença entre **cota rígida** e **cota suave**? Para que servem a **triagem de arquivos** e as **cópias de sombra (VSS)**?

<br><br>

---

## 4. Parte 2 - Questões objetivas

Marque **uma** alternativa.

**9.** Qual opção de instalação do Windows Server **não** possui interface gráfica completa?

a) Desktop Experience  
b) Server Core  
c) Windows Server com GUI  
d) Instalação padrão com Desktop

Resposta: ____

---

**10.** Qual é a função de um registro DNS do tipo **SRV**?

a) Traduzir um nome para um endereço IP  
b) Localizar os serviços do domínio, como LDAP e Kerberos  
c) Criar um apelido para outro nome  
d) Registrar o servidor de e-mail da rede

Resposta: ____

---

**11.** Um cliente precisa ingressar no domínio `nexatech.local`, cujo controlador é `192.168.10.2`. Qual DNS preferencial ele deve usar?

a) `192.168.10.1`  
b) `192.168.10.2`  
c) `8.8.8.8`  
d) `127.0.0.1`

Resposta: ____

---

**12.** Em qual ordem as GPOs são aplicadas?

a) Local → Site → Domínio → OU  
b) OU → Domínio → Site → Local  
c) Domínio → OU → Local → Site  
d) Site → Local → Domínio → OU

Resposta: ____

---

**13.** Qual é a sequência correta do processo DHCP?

a) Discover → Offer → Request → Acknowledge  
b) Offer → Discover → Acknowledge → Request  
c) Request → Offer → Discover → Acknowledge  
d) Discover → Request → Offer → Acknowledge

Resposta: ____

---

**14.** Qual comando força a atualização imediata das políticas de grupo em um cliente?

a) `ipconfig /renew`  
b) `gpupdate /force`  
c) `nslookup`  
d) `dcdiag`

Resposta: ____

---

## 5. Parte 3 - Caso prático

A **NexaTech** possui o domínio `nexatech.local` e o servidor `DC01` com IP `192.168.10.2`. O cliente `CLI02` está com DNS preferencial `192.168.10.1` (o gateway) e recebe a mensagem **"domínio não encontrado"** ao tentar ingressar. O DHCP está instalado no servidor, mas o escopo ainda não foi ativado.

Responda:

**a)** Qual é a causa da falha de ingresso do `CLI02`? Como corrigir?

<br><br>

**b)** O que deve ser feito no servidor para o DHCP começar a entregar endereços? Cite **dois comandos** que confirmam a concessão no cliente.

<br><br>

**c)** Após o ingresso, a usuária `ana.financeiro` precisa acessar a pasta `\\DC01\Financeiro`. Explique o que deve ser configurado no **Active Directory** e na **GPO** para que Ana tenha acesso e o usuário `marcos.suporte` não tenha.

<br><br><br>

---

## 6. Entrega

1. A atividade é **individual** e deve ser escrita com suas palavras.
2. Entregue **um PDF único** com as três partes.
3. Indique, em cada resposta, a **aula** em que encontrou a informação.
4. O professor pode conversar com o aluno sobre as respostas para confirmar a autoria e o entendimento.

> Esta atividade **não tem pontuação**. Ela é um registro de estudo e uma oportunidade de recuperar o conteúdo das práticas do Bloco 2.

---

> **Referências:** [Resumo do Bloco 2](resumo/README.md) · [Questionário das aulas 08-15](../../questionarios/questionario-aulas-08-15.md) · [Prova prática do Bloco 2](prova-pratica-2h.md)
