# Atividade - Aula 17: Redes e configuração de redes no Linux

- **Entrega:** Relatório de diagnóstico e configuração de rede do APP01 e do DB01, com o antes, o depois e as evidências de teste.
- **Formato:** individual ou em dupla, conforme orientação do docente
- **Peso sugerido:** atividade do bloco

---

## Objetivo

Diagnosticar uma falha de rede no Ubuntu Server, corrigir os adaptadores no VirtualBox, criar a configuração do Netplan e validar DHCP, IP fixo, rota padrão e DNS nas VMs APP01 e DB01.

## Contexto

Na Aula 16, o Ubuntu Server foi instalado com dois adaptadores: **NAT** e **Rede Interna `intnet`**. Porém, o **Adaptador 1 (NAT)** estava com o **cabo desconectado** durante a instalação. O instalador não ativou o cliente DHCP e o arquivo `/etc/netplan/50-cloud-init.yaml` **não foi criado**.

**Dor:** O servidor Linux está instalado, mas sem rede e sem arquivo de configuração do Netplan.
**Impacto:** Sem rede não há atualizações, SSH, DNS, acesso aos clientes nem publicação de serviços.
**Exemplo de solução:** Reconectar o cabo no VirtualBox, criar o arquivo do Netplan e validar DHCP, IP fixo, rota e DNS.
**Prioridade:** Essencial

> Use as VMs **APP01** e **DB01** da Aula 16, com Ubuntu Server 24.04, usuário `suporte` e senha `Senha@2026`.
> Confirme no VirtualBox os dois adaptadores e o nome da rede interna `intnet`.

---

## O que deve ser entregue

Um **relatório de rede** em Markdown ou PDF contendo:

1. O diagnóstico inicial das duas VMs.
2. A correção feita no VirtualBox.
3. O arquivo final do Netplan do APP01 e do DB01.
4. Os testes de link, rota, internet e DNS.
5. Uma tabela de **antes e depois**.
6. Os problemas encontrados e como foram resolvidos.
7. Uma conclusão sobre a importância de documentar endereçamento e configuração de rede.

A entrega deve permitir que outra pessoa reproduza a correção sem ajuda.

---

## Roteiro prático

### Etapa 1 - Registrar o estado atual antes de alterar

Ligue o APP01 e faça login no console. Execute e salve as saídas:

```bash
ip -br link
ip -br address
ip route
ls -l /etc/netplan/
resolvectl status
```

O relatório deve responder:

- O adaptador NAT recebeu endereço?
- A rede interna tem endereço?
- Existe rota padrão? Por qual interface?
- O arquivo do Netplan existe?
- Há servidor DNS configurado?

> Se o arquivo não existir, registre a saída de `ls -l /etc/netplan/` como evidência do problema.

---

### Etapa 2 - Corrigir os adaptadores no VirtualBox

Na VM desligada:

1. Abra **Configurações → Rede**.
2. Confirme:
   - **Adaptador 1:** `NAT`, **Cabo conectado** marcado;
   - **Adaptador 2:** `Rede Interna`, nome `intnet`, **Cabo conectado** marcado.
3. Registre um print da tela.

Pelo terminal do host, os comandos equivalentes são:

```powershell
VBoxManage modifyvm "APP01" --nic1 nat --cableconnected1 on
VBoxManage modifyvm "APP01" --nic2 intnet --intnet2 intnet --cableconnected2 on
VBoxManage showvminfo "APP01" | Select-String "NIC 1|NIC 2"
```

Se a VM estiver ligada:

```powershell
VBoxManage controlvm "APP01" setlinkstate1 on
```

Explique no relatório a diferença entre `modifyvm` e `controlvm`.

---

### Etapa 3 - Criar o arquivo do Netplan no APP01

1. Confira os nomes reais das interfaces:

   ```bash
   ip -br link
   ```

2. Crie o arquivo com permissão restrita:

   ```bash
   sudo install -m 600 /dev/null /etc/netplan/50-cloud-init.yaml
   sudo nano /etc/netplan/50-cloud-init.yaml
   ```

3. Preencha com a configuração abaixo, ajustando os nomes se necessário:

   ```yaml
   network:
     version: 2
     renderer: networkd
     ethernets:
       enp0s3:
         dhcp4: true
       enp0s8:
         dhcp4: false
         addresses:
           - 192.168.10.20/24
         nameservers:
           addresses: [192.168.10.2, 1.1.1.1]
   ```

4. Explique no relatório:

   - por que o adaptador NAT usa DHCP;
   - por que a rede interna usa IP fixo;
   - por que a rota padrão não deve ser declarada na rede interna nesta aula.

---

### Etapa 4 - Aplicar a configuração com segurança

```bash
sudo netplan generate
sudo netplan try
sudo netplan apply
```

Se ocorrer erro:

```bash
sudo netplan --debug apply
```

Registre a mensagem e a correção. Depois, valide:

```bash
ip -br address
ip route
networkctl status
resolvectl status
```

O APP01 deve ficar com:

| Item | Valor esperado |
| :--- | :--- |
| Adaptador NAT | Endereço DHCP, normalmente `10.0.2.15/24` |
| Adaptador interno | `192.168.10.20/24` |
| Rota padrão | `default via 10.0.2.2 dev enp0s3` |
| DNS | Servidores do DHCP ou `192.168.10.2` e `1.1.1.1` |

---

### Etapa 5 - Testar a rede em camadas

Execute e registre:

```bash
ping -c 3 10.0.2.2
ping -c 3 1.1.1.1
getent hosts archive.ubuntu.com
dig +short archive.ubuntu.com
```

Interpretação:

- Se o gateway `10.0.2.2` responde, o link e o endereço estão corretos.
- Se `1.1.1.1` responde, a rota e o NAT estão corretos.
- Se o nome não resolve, o problema está no DNS.
- Se nada responde, volte ao `ip route` e ao estado do cabo.

Teste também a comunicação com o DB01:

```bash
ping -c 3 192.168.10.30
```

> Se o DB01 ainda estiver desligado ou sem configuração, registre a limitação e repita o teste depois da Etapa 6.

---

### Etapa 6 - Repetir no DB01

No DB01, crie o arquivo com o endereço `192.168.10.30/24`:

```yaml
network:
  version: 2
  renderer: networkd
  ethernets:
    enp0s3:
      dhcp4: true
    enp0s8:
      dhcp4: false
      addresses:
        - 192.168.10.30/24
      nameservers:
        addresses: [192.168.10.2, 1.1.1.1]
```

Aplique e valide:

```bash
sudo chmod 600 /etc/netplan/50-cloud-init.yaml
sudo netplan generate
sudo netplan try
sudo netplan apply
ip -br address
ip route
ping -c 3 10.0.2.2
ping -c 3 192.168.10.20
```

---

### Etapa 7 - Comprovar a persistência

Reinicie as VMs:

```bash
sudo reboot
```

Depois do boot, execute novamente:

```bash
ip -br address
ip route
resolvectl status
```

A configuração deve voltar automaticamente. Se não voltar, investigue:

- o arquivo está em `/etc/netplan/`?
- a permissão é `600`?
- o YAML tem TAB ou indentação incorreta?
- há outro arquivo de Netplan conflitante?
- o renderer ativo é o `networkd`?

---

### Etapa 8 - Provocar e diagnosticar uma falha controlada

Com a VM ligada, desconecte o cabo do Adaptador 1 pelo menu do VirtualBox ou pelo terminal do host:

```powershell
VBoxManage controlvm "APP01" setlinkstate1 off
```

No Ubuntu, observe:

```bash
ip -br link
ip -br address
ip route
ping -c 3 1.1.1.1
```

Reconecte:

```powershell
VBoxManage controlvm "APP01" setlinkstate1 on
```

Explique no relatório:

- o que mudou em `ip -br link`;
- se o endereço DHCP permaneceu ou foi perdido;
- por que esse teste se parece com o problema da Aula 16.

---

## Modelo de relatório

Preencha a tabela no documento de entrega:

| Item | APP01 (antes) | APP01 (depois) | DB01 (antes) | DB01 (depois) |
| :--- | :--- | :--- | :--- | :--- |
| Adaptador NAT | | | | |
| Cabo do Adaptador 1 | | | | |
| Interface interna | | | | |
| IP da rede interna | | | | |
| Rota padrão | | | | |
| Arquivo do Netplan | | | | |
| DNS | | | | |
| Internet (`ping 1.1.1.1`) | | | | |
| Resolução de nomes | | | | |
| Comunicação entre VMs | | | | |

Inclua também:

- nome do servidor, IP e data;
- responsável pela atividade;
- horário de início e fim;
- principais dificuldades e como foram resolvidas;
- print dos adaptadores do VirtualBox.

---

## Evidências esperadas

- Print dos dois adaptadores no VirtualBox, com o cabo conectado.
- `ip -br link` e `ip -br address` antes da correção.
- `ls -l /etc/netplan/` comprovando a ausência do arquivo.
- Conteúdo final de `/etc/netplan/50-cloud-init.yaml` nas duas VMs.
- Saída de `netplan try` e `netplan apply`.
- `ip route` com a rota padrão pelo NAT.
- `ping 10.0.2.2`, `ping 1.1.1.1`, `getent hosts` e `dig`.
- Teste de comunicação entre APP01 e DB01.
- Saída após o reinício.
- Teste de desconexão e reconexão do cabo.
- Relatório preenchido.

---

## Para refletir

1. Por que uma VM pode estar ligada e mesmo assim não ter rede? Cite duas camadas diferentes envolvidas no problema.
2. Qual a diferença entre um endereço fornecido por DHCP e um endereço configurado manualmente no Netplan?
3. Por que duas rotas padrão podem quebrar a saída para a internet?
4. Se `ping 1.1.1.1` funciona, mas `ping archive.ubuntu.com` falha, qual é o problema provável?
5. Por que o arquivo do Netplan deve ter permissão `600`?
6. O que deve ser documentado para que outra pessoa consiga reconstruir a rede do laboratório?

---

## Critérios de avaliação

| Critério | Peso sugerido |
| :--- | :---: |
| Diagnóstico inicial correto do APP01 e do DB01 | 20% |
| Correção dos adaptadores e do cabo no VirtualBox | 15% |
| Arquivo do Netplan correto, com DHCP no NAT e IP fixo na rede interna | 25% |
| Testes de endereço, rota, internet e DNS documentados | 20% |
| Persistência após reinício e teste de falha controlada | 10% |
| Relatório claro, com antes e depois e conclusão | 10% |

---

> Consulte o [guia da aula](README.md), a [apresentação](apresentacao_aula17.html) e o [roteiro de laboratório](laboratorio_virtual/README.md).
