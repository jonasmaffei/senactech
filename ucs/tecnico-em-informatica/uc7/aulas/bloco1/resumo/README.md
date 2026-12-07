# Resumo teórico - Bloco 1: Fundamentos e Planejamento

**Aulas:** 01 a 07  
**Carga:** 21 h  
**Foco:** conceitos de redes, endereçamento, protocolos, hardware, virtualização e planejamento.

---

## 1. Ideia central do bloco

Antes de instalar qualquer servidor, é necessário compreender **como a comunicação acontece**, **como os endereços são organizados** e **quais recursos físicos e lógicos sustentam os serviços**.

O Bloco 1 responde a quatro perguntas:

1. Como os dados saem de uma máquina e chegam a outra?
2. Como identificar cada máquina e cada serviço na rede?
3. Qual infraestrutura física e virtual é necessária?
4. Como planejar a implantação com riscos controlados?

---

## 2. Modelos de rede: OSI e TCP/IP

### Modelo OSI

O modelo OSI é uma referência teórica em **sete camadas**:

| Camada | Função |
| :--- | :--- |
| **7 - Aplicação** | Interface com o usuário e protocolos de serviço. |
| **6 - Apresentação** | Codificação, compressão e criptografia. |
| **5 - Sessão** | Início, manutenção e encerramento de sessões. |
| **4 - Transporte** | Entrega fim a fim, portas e controle de fluxo. |
| **3 - Rede** | Endereçamento lógico e roteamento (IP). |
| **2 - Enlace** | Endereçamento físico (MAC) e acesso ao meio. |
| **1 - Física** | Bits, cabos, sinais e interfaces. |

### Modelo TCP/IP

Na prática, usa-se o modelo TCP/IP:

| Camada | Equivalência aproximada |
| :--- | :--- |
| **Aplicação** | OSI 5, 6 e 7 |
| **Transporte** | OSI 4 |
| **Internet** | OSI 3 |
| **Acesso à rede** | OSI 1 e 2 |

### Encapsulamento

Cada camada adiciona informações de controle:

```text
Dados → Segmento (TCP/UDP) → Pacote (IP) → Quadro (Ethernet) → Bits
```

**Conceito importante:** o endereço IP identifica a máquina na rede; a porta identifica o serviço; o MAC identifica a interface no segmento local.

---

## 3. Endereçamento IPv4

### Estrutura

Um IPv4 tem **32 bits**, divididos em quatro octetos:

```text
192.168.10.2
```

Cada octeto varia de 0 a 255.

### Máscara de sub-rede

A máscara separa a parte de **rede** e a parte de **host**:

```text
IP:      192.168.10.2
Máscara: 255.255.255.0
Rede:    192.168.10.0
Host:    .2
```

### CIDR

A notação CIDR indica quantos bits pertencem à rede:

| CIDR | Máscara | Hosts utilizáveis |
| :---: | :--- | :---: |
| `/24` | `255.255.255.0` | 254 |
| `/25` | `255.255.255.128` | 126 |
| `/26` | `255.255.255.192` | 62 |
| `/30` | `255.255.255.252` | 2 |

### Conceitos essenciais

| Conceito | Significado |
| :--- | :--- |
| **Endereço de rede** | Primeiro endereço da faixa; identifica a rede. |
| **Broadcast** | Último endereço; fala com todos os hosts da rede. |
| **Gateway padrão** | Roteador que permite sair da rede local. |
| **IP privado** | Faixas reservadas para uso interno (ex.: `192.168.x.x`). |
| **IP público** | Endereço roteável na internet. |
| **NAT** | Tradução entre IPs privados e públicos. |
| **Loopback** | `127.0.0.1`; a própria máquina. |

### Faixas privadas

| Faixa | Máscara padrão |
| :--- | :--- |
| `10.0.0.0` | `255.0.0.0` (`/8`) |
| `172.16.0.0` | `255.240.0.0` (`/12`) |
| `192.168.0.0` | `255.255.0.0` (`/16`) |

---

## 4. Modelos de rede e papel do servidor

### Cliente/servidor

- o **cliente** solicita um serviço;
- o **servidor** oferece o serviço;
- a comunicação é centralizada e permite controle de acesso.

### Ponto a ponto (P2P)

- máquinas compartilham recursos diretamente;
- não há controle central;
- é simples, mas não escala bem para muitos usuários.

### Tipos de servidor

| Tipo | Serviço principal |
| :--- | :--- |
| Arquivos | Compartilhamento SMB. |
| Autenticação | AD DS, LDAP e Kerberos. |
| DNS | Resolução de nomes. |
| DHCP | Distribuição de configuração IP. |
| Web | HTTP/HTTPS. |
| Banco de dados | Armazenamento e consulta de dados. |
| Virtualização | Execução de VMs. |

### Serviços essenciais, importantes e opcionais

- **Essenciais:** autenticação, arquivos, DNS e DHCP.
- **Importantes:** backup, impressão e monitoramento.
- **Opcionais:** web interna, banco e nuvem.

### Ciclo de vida do servidor

```text
Planejar → Instalar → Configurar → Proteger → Monitorar → Manter
```

---

## 5. Topologias e infraestrutura física

### Topologias

| Topologia | Característica |
| :--- | :--- |
| **Estrela** | Todos conectam a um switch central; é a mais comum. |
| **Barramento** | Todos compartilham o mesmo meio; praticamente obsoleta. |
| **Anel** | Cada nó conecta ao próximo; usada em redes antigas. |
| **Malha** | Muitas interligações; alta redundância e custo. |

### Componentes

| Componente | Função |
| :--- | :--- |
| **Switch** | Conecta dispositivos na mesma LAN. |
| **Roteador** | Encaminha pacotes entre redes diferentes. |
| **Firewall** | Filtra tráfego e aplica políticas de segurança. |
| **Access point** | Oferece acesso Wi-Fi. |
| **Patch panel** | Organiza o cabeamento. |
| **Rack** | Abriga equipamentos e cabeamento. |

### Meios físicos

- **Cat5e/Cat6:** cobre, comum em LANs;
- **fibra óptica:** maior alcance e imunidade a interferência;
- **Wi-Fi:** mobilidade, mas sofre interferência e compartilha o meio.

### VLAN

VLAN é uma segmentação **lógica** da rede. Permite separar setores no mesmo switch, melhorando segurança e organização, sem exigir um switch físico por setor.

---

## 6. Protocolos, portas e serviços

### TCP × UDP

| TCP | UDP |
| :--- | :--- |
| Orientado à conexão | Sem conexão |
| Confirma entrega | Não confirma entrega |
| Mais confiável | Mais rápido |
| Usado em HTTP, SMB, SSH | Usado em DNS, DHCP, voz e vídeo |

### Portas essenciais

| Serviço | Porta | Transporte |
| :--- | :---: | :--- |
| DNS | 53 | UDP/TCP |
| DHCP | 67/68 | UDP |
| HTTP | 80 | TCP |
| HTTPS | 443 | TCP |
| SMB | 445 | TCP |
| SSH | 22 | TCP |
| RDP | 3389 | TCP |
| LDAP | 389 | TCP |
| LDAPS | 636 | TCP |

### DNS: conceito

DNS é um sistema **hierárquico e distribuído** que traduz nomes em endereços IP.

```text
nome → consulta → resposta → IP
```

Conceitos:

- **FQDN:** nome completo, como `dc01.nexatech.local`;
- **zona:** parte do namespace administrada por um servidor;
- **resolução direta:** nome → IP;
- **resolução reversa:** IP → nome;
- **cache:** armazenamento temporário de respostas;
- **TTL:** tempo de vida da resposta no cache.

### DHCP: conceito

DHCP entrega configuração de rede automaticamente.

O processo é chamado **DORA**:

| Etapa | Significado |
| :--- | :--- |
| **D** | Discover: cliente procura servidor. |
| **O** | Offer: servidor oferece um IP. |
| **R** | Request: cliente pede o IP. |
| **A** | Acknowledge: servidor confirma. |

Além do IP, o DHCP pode entregar máscara, gateway, DNS e sufixo de domínio.

---

## 7. Hardware de servidor

### Componentes

| Componente | Importância |
| :--- | :--- |
| **CPU** | Processa requisições; núcleos e threads afetam concorrência. |
| **Memória ECC** | Detecta/corrige erros de memória; essencial em servidores. |
| **Discos** | SAS, SATA e NVMe variam em desempenho e confiabilidade. |
| **Rede** | Placas e redundância afetam disponibilidade. |
| **Fonte** | Redundância evita parada por falha de energia. |

### RAID

RAID combina discos para melhorar desempenho e/ou tolerância a falhas.

| RAID | Tolerância | Característica |
| :---: | :--- | :--- |
| **0** | Nenhuma | Desempenho, sem proteção. |
| **1** | 1 disco | Espelhamento. |
| **5** | 1 disco | Paridade distribuída; bom custo-benefício. |
| **6** | 2 discos | Dupla paridade; mais proteção. |
| **10** | 1 por espelho | Espelhamento + desempenho. |

**Conceito importante:** RAID não substitui backup. Ele protege contra falha de disco, não contra exclusão acidental, ransomware ou desastre.

### Alta disponibilidade

- fontes redundantes;
- discos hot swap;
- RAID;
- gerenciamento remoto;
- monitoramento.

---

## 8. Virtualização

### Hipervisores

| Tipo | Característica | Exemplo |
| :--- | :--- | :--- |
| **Tipo 1** | Roda diretamente no hardware. | Hyper-V, ESXi. |
| **Tipo 2** | Roda sobre um sistema operacional. | VirtualBox, VMware Workstation. |

### Conceitos de VM

- **vCPU:** processadores virtuais;
- **RAM:** memória dedicada à VM;
- **disco virtual:** arquivo que representa o disco;
- **snapshot:** estado pontual da VM;
- **rede virtual:** NAT, bridge ou rede interna.

### Modos de rede no VirtualBox

| Modo | Uso |
| :--- | :--- |
| **NAT** | Acesso à internet; a VM não é acessível diretamente pela LAN. |
| **Bridge** | A VM entra na rede física como se fosse uma máquina real. |
| **Rede interna** | Isola as VMs em uma LAN virtual; ideal para laboratório de servidores. |

**Conceito importante:** no modo **rede interna**, as VMs só se comunicam se estiverem no **mesmo nome de rede**. O nome padrão do VirtualBox é `intnet`, mas o laboratório pode adotar outro, como `rede-nexatech`.

### Snapshots

Snapshot registra o estado da VM em um instante. É útil para:

- testar alterações com segurança;
- voltar antes de uma configuração arriscada;
- separar etapas do laboratório.

**Limitação:** snapshot não é backup externo. Se o disco da VM ou o host falhar, o snapshot pode ser perdido.

---

## 9. Planejamento e plano diretor

### Por que planejar

Sem planejamento, a implantação vira improviso:

- IPs conflitantes;
- compras inadequadas;
- serviços sem documentação;
- dificuldade de diagnosticar falhas;
- risco de retrabalho.

### Elementos do plano diretor

| Elemento | Conteúdo |
| :--- | :--- |
| **Escopo** | O que será entregue e o que está fora. |
| **Requisitos** | Necessidades técnicas e de negócio. |
| **Topologia** | Desenho físico e lógico. |
| **Plano de IPs** | Faixas, reservas e gateways. |
| **Cronograma** | Etapas e marcos. |
| **Riscos** | Probabilidade, impacto e mitigação. |
| **Licenciamento** | Edições, CALs e custos. |
| **Critérios de aceite** | Como provar que funciona. |
| **Documentação** | Inventário, runbooks e evidências. |

### Licenciamento

- **Windows Server:** edições Standard e Datacenter;
- **CALs:** licenças de acesso de usuário/dispositivo;
- **software livre:** alternativa sem custo de licença, mas com custo operacional.

---

## 10. Relações conceituais importantes

```text
IP + máscara + gateway = comunicação na LAN e saída para outras redes
DNS = tradução de nomes e localização de serviços
DHCP = entrega automática de IP, gateway e DNS
RAID = disponibilidade do armazenamento
Virtualização = uso eficiente do hardware
Plano diretor = organização e previsibilidade da implantação
```

**Relação central do bloco:** não existe servidor confiável sem rede bem endereçada, hardware adequado e planejamento documentado.

---

## 11. Glossário essencial

| Termo | Definição |
| :--- | :--- |
| **LAN** | Rede local. |
| **WAN** | Rede de longa distância. |
| **IP** | Endereço lógico de uma interface. |
| **MAC** | Endereço físico da interface. |
| **Gateway** | Porta de saída da rede. |
| **DNS** | Sistema de nomes. |
| **DHCP** | Configuração automática de rede. |
| **SMB** | Protocolo de compartilhamento de arquivos. |
| **RAID** | Conjunto redundante de discos. |
| **VM** | Máquina virtual. |
| **Hipervisor** | Software que executa VMs. |
| **Snapshot** | Estado pontual de uma VM. |

---

## 12. Perguntas de revisão

1. Qual a diferença entre endereço de rede, host e broadcast?
2. Por que o gateway é necessário para sair da LAN?
3. Qual a diferença entre TCP e UDP?
4. Por que o DNS é essencial para os serviços de rede?
5. Como o DHCP entrega configuração sem intervenção manual?
6. Por que RAID não substitui backup?
7. Qual a diferença entre hipervisor tipo 1 e tipo 2?
8. Por que o planejamento e a documentação fazem parte da infraestrutura?

---

> Próximo bloco: [Bloco 2 - Windows Server](../../bloco2/README.md)
