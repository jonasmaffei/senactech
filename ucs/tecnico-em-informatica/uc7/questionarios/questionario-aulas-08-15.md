# Questionário - Bloco 2: Windows Server

> **UC7 - Sistemas Operacionais de Redes Locais (Servidores)** · Técnico em Informática · Senac  
> **Bloco 2 - Windows Server** · Aulas 08 a 15  
> **Entrega:** até **11/12/2026**  
> **Formato:** individual, em PDF ou Markdown  
> Voltar para o [guia da UC](../README.md) · [índice de questionários](README.md)

**Nome:** ______________________________________  
**Turma:** __________________  
**Data:** ____ / ____ / ________

Responda com suas palavras. Nas questões práticas, informe o caminho, o comando ou a configuração usada.

---

## Parte 1 - Windows Server, AD DS e ingresso

### 1. Qual opção de instalação do Windows Server possui interface gráfica completa?

a) Server Core  
b) Desktop Experience  
c) Nano Server  
d) Hyper-V Server

Resposta: ____

---

### 2. Por que o servidor deve ter IP fixo e nome definido antes de receber a função AD DS?

Resposta:

<br><br>

---

### 3. Cite três configurações iniciais importantes depois de instalar o Windows Server.

Resposta:

<br><br>

---

### 4. Em Active Directory, o que é uma floresta?

a) Um único computador cliente  
b) Um conjunto de domínios que compartilham esquema e catálogo global  
c) Uma pasta compartilhada do servidor  
d) Um escopo de DHCP

Resposta: ____

---

### 5. O que o AD DS armazena e organiza?

Resposta:

<br><br>

---

### 6. Por que o DNS é considerado pré-requisito para o funcionamento do Active Directory?

Resposta:

<br><br>

---

### 7. Descreva, em ordem, as etapas principais para promover um Windows Server a controlador de domínio de uma nova floresta.

Resposta:

<br><br>

---

### 8. Um cliente precisa ingressar no domínio `nexatech.local`, cujo DC01 é `192.168.10.2`. Qual deve ser o DNS preferencial do cliente?

a) `192.168.10.1`  
b) `192.168.10.2`  
c) `8.8.8.8`  
d) `127.0.0.1`

Resposta: ____

---

### 9. O que acontece com o computador cliente quando ele ingressa no domínio?

Resposta:

<br><br>

---

### 10. Quais comandos podem ser usados no cliente para confirmar que o login é de domínio? Explique a saída esperada.

Resposta:

<br><br>

---

## Parte 2 - OUs, DNS e DHCP

### 11. Um cliente exibe “domínio não encontrado” ao tentar ingressar. Cite três verificações iniciais.

Resposta:

<br><br>

---

### 12. Qual é a diferença entre uma OU e um grupo de segurança?

a) A OU concede permissões e o grupo organiza objetos  
b) A OU organiza objetos e o grupo concede permissões  
c) Os dois servem apenas para armazenar computadores  
d) Não há diferença

Resposta: ____

---

### 13. Explique o modelo AGDLP.

Resposta:

<br><br>

---

### 14. Preencha os dados necessários para criar um usuário de domínio:

| Campo | Valor |
| :--- | :--- |
| Nome completo | |
| Nome de logon (SamAccountName) | |
| UPN | |
| OU | |
| Grupo | |
| Senha | |

---

### 15. Por que é melhor conceder permissões a grupos em vez de usuários individuais?

Resposta:

<br><br>

---

### 16. Uma zona de pesquisa direta traduz:

a) IP para nome  
b) Nome para IP  
c) Nome para MAC  
d) Porta para protocolo

Resposta: ____

---

### 17. Explique a função dos registros DNS A, CNAME, PTR e SRV.

Resposta:

<br><br>

---

### 18. Para a rede `192.168.10.0/24`, qual é o nome da zona reversa? Qual seria o PTR do DC01 em `192.168.10.2`?

Resposta:

<br><br>

---

### 19. Um cliente consegue `ping 192.168.10.2`, mas `nslookup nexatech.local` falha. Qual é a causa mais provável e como corrigir?

Resposta:

<br><br>

---

### 20. Qual é a ordem correta do processo DHCP (DORA)?

a) Offer → Discover → Acknowledge → Request  
b) Discover → Offer → Request → Acknowledge  
c) Request → Offer → Discover → Acknowledge  
d) Discover → Request → Offer → Acknowledge

Resposta: ____

---

### 21. Explique a diferença entre escopo, exclusão, reserva e lease.

Resposta:

<br><br>

---

### 22. Complete as opções DHCP usadas no laboratório:

| Opção | Função | Valor |
| :---: | :--- | :--- |
| 003 | | |
| 006 | | |
| 015 | | |

---

### 23. Um cliente recebe o endereço `169.254.x.x`. O que isso indica? Cite duas causas possíveis.

Resposta:

<br><br>

---

## Parte 3 - Arquivos, FSRM e GPOs

### 24. Quando as permissões de compartilhamento (SMB) e NTFS entram em conflito, qual prevalece?

a) A permissão SMB, sempre  
b) A permissão NTFS, sempre  
c) A mais restritiva  
d) A mais permissiva

Resposta: ____

---

### 25. Qual é a diferença entre cota rígida e cota suave no FSRM? O que faz a triagem de arquivos?

Resposta:

<br><br>

---

### 26. Uma pasta bloqueia arquivos `.mp3` e `.mp4`. Um usuário precisa enviar um arquivo de áudio autorizado. Como resolver sem desativar a triagem para todos?

Resposta:

<br><br>

---

### 27. Qual é a ordem de aplicação das GPOs (LSDOU)?

a) OU → Domínio → Site → Local  
b) Local → Site → Domínio → OU  
c) Domínio → Local → OU → Site  
d) Site → OU → Local → Domínio

Resposta: ____

---

### 28. Explique herança, Block Inheritance, Enforced e filtragem de segurança em GPOs.

Resposta:

<br><br>

---

### 29. Quais comandos são usados para forçar e diagnosticar a aplicação de GPOs? Explique cada um.

Resposta:

<br><br>

---

### 30. Uma GPO de mapeamento da unidade `Z:` não aparece no cliente. Descreva um roteiro de diagnóstico com pelo menos quatro verificações.

Resposta:

<br><br>

---

## Referências para consulta

- [Aula 08 - Windows Server](../aulas/bloco2/aula08/README.md)
- [Aula 09 - AD DS](../aulas/bloco2/aula09/README.md)
- [Aula 10 - Ingresso de clientes](../aulas/bloco2/aula10/README.md)
- [Aula 11 - OUs, grupos e usuários](../aulas/bloco2/aula11/README.md)
- [Aula 12 - DNS](../aulas/bloco2/aula12/README.md)
- [Aula 13 - DHCP](../aulas/bloco2/aula13/README.md)
- [Aula 14 - Arquivos, FSRM e VSS](../aulas/bloco2/aula14/README.md)
- [Aula 15 - GPOs](../aulas/bloco2/aula15/README.md)
- [Resumo teórico do Bloco 2](../aulas/bloco2/resumo/README.md)
- [Troubleshootings](../troubleshootings/README.md)
