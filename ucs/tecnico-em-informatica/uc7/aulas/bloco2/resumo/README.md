# Resumo teórico - Bloco 2: Windows Server

**Aulas:** 08 a 15  
**Carga:** 24 h  
**Foco:** conceitos de Windows Server, Active Directory, DNS, DHCP, arquivos e políticas de grupo.

---

## 1. Ideia central do bloco

O Bloco 2 introduz o **Windows Server como servidor corporativo**. A ideia central é substituir a administração isolada de cada máquina por um modelo **centralizado**, no qual autenticação, nomes, endereços e permissões são controlados a partir do servidor.

O encadeamento conceitual é:

```text
Windows Server
      ↓
Active Directory
      ↓
DNS
      ↓
Ingresso e autenticação dos clientes
      ↓
Organização em OUs e grupos
      ↓
DHCP, arquivos e GPOs
```

**Relação fundamental:** o Active Directory depende do DNS; o cliente depende do DNS para encontrar o domínio; o DHCP precisa entregar o DNS correto; e as permissões dependem dos grupos do AD.

---

## 2. Windows Server: edições e instalação

### Edições

| Edição | Característica |
| :--- | :--- |
| **Standard** | Atende a maioria dos cenários; limite de virtualização. |
| **Datacenter** | Mais recursos de virtualização e escala. |

### Interfaces

| Interface | Característica |
| :--- | :--- |
| **Desktop Experience** | Interface gráfica completa; facilita a aprendizagem. |
| **Server Core** | Sem GUI; menos superfície de ataque e menos consumo. |

### Conceitos de configuração inicial

- nome do servidor;
- endereço IP estático;
- máscara e gateway;
- DNS preferencial;
- fuso horário;
- ativação e atualizações;
- administração remota (RSAT, WinRM, Windows Admin Center).

**Conceito importante:** o servidor deve ter **IP fixo** e nome definido antes de receber funções de rede, especialmente AD DS e DNS.

---

## 3. Active Directory Domain Services (AD DS)

### O que é

AD DS é o serviço de diretório do Windows Server. Ele armazena e organiza:

- usuários;
- grupos;
- computadores;
- unidades organizacionais;
- políticas;
- informações de autenticação e autorização.

### Estrutura lógica

| Conceito | Definição |
| :--- | :--- |
| **Domínio** | Limite administrativo e de autenticação. |
| **Árvore** | Conjunto de domínios com namespace comum. |
| **Floresta** | Conjunto de árvores que compartilham esquema e catálogo global. |
| **OU** | Unidade Organizacional; organiza objetos e permite delegar/GPO. |
| **Controlador de domínio** | Servidor que autentica e responde às consultas do domínio. |
| **Catálogo global** | Réplica com informações de todos os domínios da floresta. |

### Serviços e protocolos

| Componente | Função |
| :--- | :--- |
| **LDAP** | Consulta e modificação de objetos do diretório. |
| **Kerberos** | Autenticação segura baseada em tickets. |
| **DNS** | Localização do DC e dos serviços do AD. |
| **SMB** | Acesso a arquivos e a alguns serviços do domínio. |

### Dependência do DNS

O AD publica registros **SRV** no DNS. É por meio deles que o cliente descobre:

- o controlador de domínio;
- o serviço LDAP;
- o serviço Kerberos;
- o catálogo global.

Exemplo:

```text
_ldap._tcp.dc._msdcs.nexatech.local
```

A zona **`_msdcs`** é criada na promoção do domínio e é essencial para o funcionamento do AD.

### Autenticação e autorização

- **Autenticação:** provar identidade (usuário e senha/Kerberos).
- **Autorização:** decidir o que o usuário pode acessar.
- **Conta de computador:** o cliente também tem identidade no domínio.
- **Canal seguro:** relação entre a conta de computador e o domínio.
- **Token de acesso:** inclui o usuário e seus grupos; é usado nas permissões.

**Conceito importante:** o login de domínio é validado pelo controlador, não pela conta local da máquina.

---

## 4. Ingresso no domínio e login

### Pré-requisitos conceituais

Para ingressar no domínio, o cliente precisa:

- alcançar o DC pela rede;
- usar o **DNS do DC** como DNS preferencial;
- ter data/hora compatível com o DC;
- ter uma credencial com permissão;
- ter um nome de computador único.

### O que acontece no ingresso

1. O cliente consulta o DNS para localizar o DC.
2. O DC valida a credencial.
3. O cliente cria uma **conta de computador** no AD.
4. A relação de confiança é estabelecida.
5. O cliente passa a receber políticas do domínio.

### Login local × login de domínio

| Login local | Login de domínio |
| :--- | :--- |
| Validado pela base SAM da máquina. | Validado pelo controlador de domínio. |
| Vale apenas naquele computador. | Vale em qualquer máquina do domínio. |
| Não recebe GPOs de domínio. | Recebe GPOs e permissões centrais. |

### Kerberos e horário

Kerberos depende de relógios sincronizados. Uma diferença grande de horário pode impedir a autenticação, mesmo com a senha correta.

---

## 5. OUs, grupos e usuários

### OU × grupo

| OU | Grupo |
| :--- | :--- |
| Organiza objetos e aplica GPO/delegação. | Concede permissões a recursos. |
| Estrutura administrativa. | Estrutura de autorização. |
| Pode conter usuários, computadores e grupos. | Contém usuários, computadores ou outros grupos. |

### Tipos de grupo

| Escopo | Uso |
| :--- | :--- |
| **Global** | Agrupa usuários do próprio domínio. |
| **Local de domínio** | Recebe permissões em recursos do domínio. |
| **Universal** | Agrupa usuários de vários domínios da floresta. |

### Modelo AGDLP

```text
A = Accounts (contas de usuário)
G = Global groups (grupos globais)
DL = Domain Local groups (grupos locais de domínio)
P = Permissions (permissões)
```

**Conceito:** o usuário entra em um grupo global; o grupo global entra em um grupo local de domínio; a permissão é aplicada ao grupo local. Isso facilita administrar permissões sem alterar cada usuário.

### Delegação

Delegação permite conceder uma tarefa específica em uma OU, como redefinir senhas, sem tornar a pessoa administradora do domínio.

**Princípio do menor privilégio:** conceder apenas o necessário para a tarefa.

---

## 6. DNS no Windows Server

### Namespace e zonas

| Zona | Função |
| :--- | :--- |
| **Direta** | Nome → IP. |
| **Reversa** | IP → nome. |
| **Primária** | Zona mestre, onde as alterações são feitas. |
| **Secundária** | Cópia somente leitura. |
| **Stub** | Apenas informações para localizar outro DNS. |
| **Integrada ao AD** | Armazenada e replicada pelo Active Directory. |

### Registros

| Registro | Função |
| :--- | :--- |
| **A** | Nome para IPv4. |
| **AAAA** | Nome para IPv6. |
| **CNAME** | Apelido para outro nome. |
| **PTR** | IP para nome, na zona reversa. |
| **MX** | Servidor de e-mail. |
| **NS** | Servidor autoritativo pela zona. |
| **SOA** | Informações administrativas da zona. |
| **SRV** | Localização de serviços, essencial para o AD. |
| **TXT** | Texto livre, como SPF e validação. |

### Resolução

| Conceito | Definição |
| :--- | :--- |
| **Consulta recursiva** | O cliente pede a resposta final ao servidor. |
| **Consulta iterativa** | Cada servidor indica o próximo a consultar. |
| **Encaminhador** | Repassa consultas desconhecidas para outro DNS. |
| **Root hints** | Consulta direta aos servidores-raiz. |
| **Cache** | Guarda respostas temporariamente. |
| **TTL** | Tempo de vida da resposta no cache. |
| **Scavenging** | Remove registros antigos. |

### DNS integrado ao AD

Vantagens:

- replicação automática entre controladores;
- atualizações dinâmicas seguras;
- integração com a autenticação do domínio;
- menor dependência de arquivos de zona locais.

**Conceito importante:** em um domínio, o DNS não é apenas “traduzir sites”; ele é a base de localização dos serviços do AD.

---

## 7. DHCP no Windows Server

### Função

DHCP entrega automaticamente:

- endereço IP;
- máscara;
- gateway;
- DNS;
- sufixo de domínio;
- tempo de concessão.

### DORA

| Etapa | Significado |
| :--- | :--- |
| **Discover** | Cliente procura servidor DHCP. |
| **Offer** | Servidor oferece um endereço. |
| **Request** | Cliente solicita formalmente. |
| **Acknowledge** | Servidor confirma a concessão. |

### Conceitos

| Conceito | Definição |
| :--- | :--- |
| **Escopo** | Faixa de IPs que o servidor pode distribuir. |
| **Exclusão** | Faixa que não pode ser entregue. |
| **Reserva** | IP fixo vinculado a um MAC. |
| **Lease** | Tempo de concessão. |
| **Renovação** | Cliente renova antes de expirar. |
| **Relay** | Encaminha DHCP entre sub-redes. |

### Opções essenciais

| Opção | Função |
| :--- | :--- |
| **003** | Gateway padrão. |
| **006** | Servidor DNS. |
| **015** | Nome do domínio. |

### Autorização no AD

Em domínio Active Directory, o servidor DHCP precisa ser **autorizado** antes de distribuir endereços. Isso evita **rogue DHCP**: um servidor indevido entregando gateway ou DNS falsos.

**Conceito importante:** um DHCP com DNS errado pode quebrar a autenticação de todos os clientes, mesmo que eles tenham IP válido.

---

## 8. Compartilhamento de arquivos

### SMB

SMB é o protocolo de compartilhamento de arquivos e impressoras no Windows. O acesso ocorre por caminho UNC:

```text
\\DC01\Financeiro
```

### Permissões de compartilhamento × NTFS

| Permissão | Onde se aplica |
| :--- | :--- |
| **Compartilhamento (SMB)** | Ao acesso pela rede. |
| **NTFS** | Ao acesso local e pela rede. |

**Regra:** quando as duas são aplicadas, vale a **mais restritiva**.

### Herança e acesso efetivo

- permissões podem ser herdadas da pasta pai;
- permissões explícitas podem sobrescrever a herança;
- o **acesso efetivo** é a combinação de todas as permissões aplicáveis.

### FSRM

O File Server Resource Manager adiciona governança:

| Recurso | Função |
| :--- | :--- |
| **Cota rígida** | Bloqueia ao atingir o limite. |
| **Cota suave** | Apenas alerta. |
| **Triagem** | Bloqueia tipos de arquivo. |
| **Relatórios** | Mostram uso, duplicidade e arquivos grandes. |

### Cópias de sombra (VSS)

VSS cria versões point-in-time do volume. O usuário pode restaurar arquivos pela aba **Versões Anteriores**.

**Conceito importante:** VSS não substitui backup. Ele ajuda na recuperação rápida de exclusões e alterações, mas não protege contra falha total do armazenamento.

---

## 9. GPOs e políticas de grupo

### O que é uma GPO

GPO é um objeto que contém configurações aplicadas a usuários e computadores de um domínio.

| Parte | Aplica-se a |
| :--- | :--- |
| **Computer Configuration** | Computador, independentemente do usuário. |
| **User Configuration** | Usuário, em qualquer máquina do domínio. |

### Escopo e precedência

Ordem de aplicação:

```text
Local → Site → Domínio → OU
```

A última aplicada vence, salvo configurações especiais.

| Conceito | Efeito |
| :--- | :--- |
| **Herança** | GPO da OU pai vale nas filhas. |
| **Block Inheritance** | A OU filha ignora GPOs herdadas. |
| **Enforced** | A GPO vence as demais e não é bloqueada. |
| **Security Filtering** | Define quais objetos recebem a GPO. |
| **WMI Filter** | Aplica apenas a máquinas que atendem a uma condição. |

### Aplicações comuns

- política de senha e bloqueio de conta;
- bloqueio automático de tela;
- mapeamento de unidades;
- configuração de firewall;
- atualizações;
- restrições de software.

### Diagnóstico

- `gpupdate /force`: força atualização;
- `gpresult /r`: mostra políticas aplicadas;
- `gpresult /h`: gera relatório HTML;
- `rsop.msc`: console de resultado das políticas.

**Conceito importante:** a GPO só funciona se estiver vinculada ao local correto e se o objeto estiver no escopo (OU, filtro de segurança e herança).

---

## 10. Relações conceituais do bloco

```text
AD DS depende do DNS
DNS localiza o DC por registros SRV
Cliente precisa do DNS do DC para ingressar
DHCP precisa entregar o DNS correto
Usuários entram em grupos; grupos recebem permissões
GPOs são aplicadas por domínio/OU
FSRM e VSS governam o uso e a recuperação de arquivos
```

**Relação central:** o Windows Server não é um conjunto de serviços isolados. AD, DNS, DHCP, arquivos e GPOs formam uma cadeia de dependências.

---

## 11. Glossário essencial

| Termo | Definição |
| :--- | :--- |
| **AD DS** | Active Directory Domain Services. |
| **DC** | Controlador de domínio. |
| **OU** | Unidade Organizacional. |
| **UPN** | Nome de logon no formato usuário@domínio. |
| **LDAP** | Protocolo de acesso ao diretório. |
| **Kerberos** | Protocolo de autenticação. |
| **SRV** | Registro DNS que localiza serviços. |
| **SMB** | Protocolo de compartilhamento de arquivos. |
| **NTFS** | Sistema de arquivos com permissões. |
| **FSRM** | File Server Resource Manager. |
| **VSS** | Volume Shadow Copy Service. |
| **GPO** | Group Policy Object. |
| **LSDOU** | Ordem Local, Site, Domínio e OU. |

---

## 12. Perguntas de revisão

1. Por que o AD depende do DNS?
2. Qual a diferença entre domínio, árvore e floresta?
3. Por que o cliente precisa usar o DC como DNS?
4. Qual a diferença entre conta local e conta de domínio?
5. Por que as permissões devem ser dadas a grupos?
6. O que é o modelo AGDLP?
7. Qual a diferença entre zona direta e reversa?
8. O que é um registro SRV e por que ele é essencial?
9. Qual a diferença entre cota rígida e suave?
10. Como funciona a ordem LSDOU?

---

> Bloco anterior: [Bloco 1 - Fundamentos e Planejamento](../../bloco1/README.md)  
> Próximo bloco: [Bloco 3 - Redes, Roteamento e Firewall](../../bloco3/README.md)
