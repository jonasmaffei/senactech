# Laboratório VirtualBox — Aula 16: Instalação completa do Ubuntu Server 24.04

**Ambiente:** VirtualBox (criação manual da VM)
**Base comum:** [`laboratorio_virtual/`](../../../../laboratorio_virtual/README.md)
**Entrega da aula:** Checklist de instalação do APP01 e do DB01, com particionamento, rede, SSH e evidências.

> Este é o **primeiro laboratório do Bloco 3**. O roteiro cobre a instalação **completa** do
> Ubuntu Server 24.04 LTS, usando um **disco virtual de 14 GB** no VirtualBox. Não use a opção
> de instalação minimizada.
>
> A apresentação da aula usa 50 GB como referência de projeto. Neste laboratório, o disco é de
> **14 GB** para caber com folga no host do aluno; as partições abaixo foram ajustadas a esse
> tamanho. Registre na ficha as medidas realmente usadas.

---

## 1. Identificação

- **Tema:** instalação de servidor Linux sem interface gráfica e configuração de rede estática.
- **VMs:** `APP01` (principal) e `DB01` (repetição do processo).
- **Sistema:** Ubuntu Server 24.04 LTS (64 bits), sem GUI.
- **Disco virtual:** 14 GB, VDI, alocação dinâmica.
- **Usuário de suporte:** `suporte`, com permissões `sudo`.
- **Senha do laboratório:** `Senha@2026`.
- **Arquivo de rede:** `/etc/netplan/50-cloud-init.yaml`.
- **Rede interna:** `intnet`, segmento `192.168.10.0/24`.

### Endereçamento

| VM | Hostname | IP interno | Gateway | DNS |
| :--- | :--- | :--- | :--- | :--- |
| APP01 | `app01` | `192.168.10.20/24` | `192.168.10.1` (quando o FW01 existir) | `192.168.10.2`, `1.1.1.1` |
| DB01 | `db01` | `192.168.10.30/24` | `192.168.10.1` (quando o FW01 existir) | `192.168.10.2`, `1.1.1.1` |

---

## 2. Objetivos

1. Criar a VM no VirtualBox com disco virtual de **14 GB**.
2. Instalar o Ubuntu Server 24.04 LTS **completo** (não minimizado), sem interface gráfica.
3. Particionar o disco com EFI, `swap`, `/` e `/home`.
4. Criar o usuário `suporte` com `sudo` e a senha `Senha@2026`.
5. Instalar o OpenSSH server e configurar a rede estática com Netplan.
6. Atualizar o sistema, ativar o firewall e criar o snapshot `baseline-uc7`.

---

## 3. Antes de começar

1. Feche todas as VMs da UC que estiverem em execução.
2. Confirme que o host tem pelo menos:
   - 2 GB de RAM livres para a VM;
   - 14 GB de espaço livre em disco para o VDI;
   - virtualização VT-x/AMD-V habilitada na BIOS/UEFI.
3. Baixe a ISO oficial do **Ubuntu Server 24.04 LTS** em <https://ubuntu.com/download/server>.
4. Confira a integridade do arquivo baixado:

   ```bash
   sha256sum ubuntu-24.04*-live-server-amd64.iso
   ```

   Compare o resultado com o SHA256 publicado na página oficial de downloads.
5. Tenha em mãos o nome exato da ISO, por exemplo:
   `ubuntu-24.04.3-live-server-amd64.iso`.

> **Atenção:** o instalador apaga o disco virtual escolhido. Como a VM é nova, isso é esperado.
> Nunca aponte a instalação para um disco físico do host.

---

## 4. Criar a VM APP01 no VirtualBox

### 4.1 Assistente de criação

1. Abra o VirtualBox e clique em **Novo**.
2. Preencha:
   - **Nome:** `APP01`
   - **Pasta:** pasta do laboratório da UC7
   - **Tipo:** `Linux`
   - **Versão:** `Ubuntu (64-bit)`
3. Clique em **Avançar**.
4. Memória RAM: **2048 MB**.
5. Processadores: **2 vCPU** (se o host tiver poucos núcleos, use 1).
6. Clique em **Avançar**.
7. No disco rígido, escolha **Criar um disco rígido virtual agora**.
8. Clique em **Criar**.

### 4.2 Criar o disco virtual de 14 GB

Na janela do disco:

1. Selecione **VDI (VirtualBox Disk Image)**.
2. Escolha **Dinamicamente alocado**.
3. Defina o tamanho como **14,00 GB** (aproximadamente `14336 MB`).
4. Confirme o local do arquivo, por exemplo:
   `APP01/APP01.vdi`.
5. Clique em **Criar**.

> A alocação dinâmica faz o arquivo crescer conforme o uso. O limite máximo do disco da VM,
> porém, será de 14 GB. Não pré-aloque o disco inteiro para não ocupar espaço desnecessário no host.

### 4.3 Ajustar o hardware da VM

Com a VM `APP01` selecionada, abra **Configurações**:

1. **Sistema → Placa-mãe**
   - Marque **Habilitar EFI (somente SOs especiais)**.
   - Mantenha o chipset padrão (PIIX3 ou ICH9).
2. **Sistema → Processador**
   - Confirme **2 CPUs**.
   - Se disponível, marque **Habilitar PAE/NX**.
3. **Áudio**
   - Desmarque **Habilitar áudio** (não é necessário em servidor).
4. **Armazenamento**
   - No controlador IDE/SATA, selecione a unidade óptica vazia.
   - Clique no ícone de disco e escolha **Escolher um arquivo...**.
   - Selecione a ISO do Ubuntu Server 24.04.
5. **Rede → Adaptador 1**
   - **Habilitar placa de rede:** marcado.
   - **Conectado a:** `NAT`.
   - **Cabo conectado:** marcado.
   - O NAT será usado para atualizações e acesso à internet.
6. **Rede → Adaptador 2**
   - **Habilitar placa de rede:** marcado.
   - **Conectado a:** `Rede Interna`.
   - **Nome:** `intnet` (padrão do VirtualBox; use o mesmo em todas as VMs).
   - **Cabo conectado:** marcado.
7. Clique em **OK**.

> A VM terá **dois adaptadores**: `NAT` para internet e `Rede Interna` para a LAN da NexaTech.
> Dentro do Ubuntu, os nomes normalmente aparecem como `enp0s3` (NAT) e `enp0s8` (rede interna).
> Confirme com `ip -br a` depois da instalação.

---

## 5. Instalar o Ubuntu Server 24.04

1. Selecione a VM `APP01` e clique em **Iniciar**.
2. No menu do GRUB, escolha **Try or install Ubuntu Server**.
3. **Idioma do instalador:** `English` (recomendado para servidores).
4. **Layout de teclado:**
   - Origem: `Brazil`;
   - Layout: `Portuguese (Brazil)`;
   - Use **Identify keyboard** se quiser testar as teclas.
5. **Tipo de instalação:**
   - Escolha **Ubuntu Server** (instalação padrão/completa).
   - **Não** escolha **Ubuntu Server (minimized)**.
   - Se a tela não aparecer, o instalador seguirá com a instalação padrão.
6. **Rede:**
   - O instalador deve listar as duas interfaces.
   - Deixe o adaptador **NAT** em **DHCP** para ter internet durante a instalação.
   - No adaptador da **rede interna**, pode manter DHCP ou deixar sem configuração; se aparecer
     *timeout*, prossiga. O IP fixo será configurado depois com Netplan.
   - Anote os nomes das interfaces exibidos (ex.: `enp0s3` e `enp0s8`).
7. **Proxy HTTP:** deixe em branco.
8. **Mirror do apt:** mantenha o padrão ou use um mirror brasileiro, por exemplo
   `http://br.archive.ubuntu.com/ubuntu`.
9. **Armazenamento:** escolha **Custom storage layout** (particionamento manual).

### 5.1 Entender como o disco será dividido

O disco da VM tem **14 GB**. O instalador pode mostrar o tamanho como `14.0G`, `13.9G` ou um valor
próximo: a diferença é apenas arredondamento entre GB e GiB.

Neste laboratório, o disco será dividido em **quatro partições**:

| Partição | Tamanho | Formato | Ponto de montagem | Para que serve |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `200 MB` | `fat32` | `/boot/efi` | Inicialização UEFI |
| 2 | `2 GB` | `swap` | — | Reserva para pressão de memória |
| 3 | `9 GB` | `ext4` | `/` | Sistema, pacotes e configurações |
| 4 | restante (~`2,8 GB`) | `ext4` | `/home` | Dados dos usuários |

**Por que esse desenho?**

- `/boot/efi` é obrigatório porque a VM foi criada com **EFI** habilitado. Sem essa partição, o
  Ubuntu não instala o carregador de inicialização.
- A `swap` funciona como uma reserva de memória em disco. Com 2 GB de RAM na VM, 2 GB de swap é
  suficiente para a prática.
- `/` recebe o sistema operacional, os pacotes e os serviços das próximas aulas. Os 9 GB comportam
  a instalação **completa** do Ubuntu Server e as atualizações.
- `/home` recebe os arquivos dos usuários e fica separado para facilitar backup, reinstalação e
  aplicação de cotas no futuro.

> Neste laboratório **não** usaremos LVM nem uma partição `/boot` separada. O objetivo é visualizar
> o particionamento de forma simples em um disco de 14 GB. O esquema com EFI, `swap`, `/` e `/home`
> já permite praticar a separação de dados sem complicar a instalação.

### 5.2 Criar as partições no instalador

Na tela **Storage configuration**:

1. Selecione **Custom storage layout** e pressione **Enter**.
2. Em **AVAILABLE DEVICES**, selecione o disco da VM. Ele deve aparecer como um disco de
   aproximadamente **14 GB**, normalmente `VBOX HARDDISK` ou `/dev/sda`.
3. Confirme que esse é o **disco virtual da VM** e não um disco físico do host. O arquivo do disco
   no host é o `APP01.vdi`.
4. Se o disco já tiver partições de uma tentativa anterior, remova-as ou escolha a opção de
   reformatar. Em uma VM nova, o disco aparece vazio.
5. Com o disco selecionado, escolha **Add GPT Partition**. Será aberta uma tela com os campos
   **Size**, **Format**, **Mount** e, em algumas versões, **Name**.
6. Crie a **partição EFI**:
   - **Size:** `200M`
   - **Format:** `fat32`
   - **Mount:** `/boot/efi`
   - **Name:** `EFI` (opcional)
   - Se aparecer a opção de marcar a partição como **boot/ESP**, marque.
   - Selecione **Create**.
7. Crie a **partição swap**:
   - **Size:** `2G`
   - **Format:** `swap`
   - **Mount:** deixe **vazio**
   - **Name:** `swap` (opcional)
   - Selecione **Create**.
8. Crie a **partição raiz**:
   - **Size:** `9G`
   - **Format:** `ext4`
   - **Mount:** `/`
   - **Name:** `root` (opcional)
   - Selecione **Create**.
9. Crie a **partição home**:
   - **Size:** deixe vazio para usar o restante do disco ou digite `max`
   - **Format:** `ext4`
   - **Mount:** `/home`
   - **Name:** `home` (opcional)
   - Selecione **Create**.
10. Confira a tabela **File system summary**. Ela deve mostrar, nesta ordem:
    - `/boot/efi` com cerca de 200 MB em `fat32`;
    - `swap` com cerca de 2 GB;
    - `/` com cerca de 9 GB em `ext4`;
    - `/home` com o espaço restante em `ext4`.
11. Se o espaço de `/home` não for preenchido automaticamente, volte na partição e use `max` ou o
    valor restante mostrado pelo instalador (aproximadamente `2,8G`).
12. Selecione **Done** e depois **Continue**.
13. Na tela de confirmação de ação destrutiva, escolha **Continue** para confirmar a formatação do
    disco virtual.
14. Se o instalador pedir o dispositivo do carregador de inicialização, selecione o disco virtual
    (`/dev/sda`). Nunca selecione um disco físico do host.

**Cálculo do espaço:** 14 GB equivalem a aproximadamente 14.336 MB. A soma de 200 MB + 2.048 MB +
9.216 MB deixa cerca de 2.800 MB para `/home`. Se o instalador mostrar o disco como 13,9 GB, use o
restante para `/home` e registre as medidas reais na ficha.

> **Se faltar espaço:** se o instalador recusar a partição raiz de 9 GB, reduza para `8G` e deixe
> `/home` com o restante. O importante é manter as quatro partições e registrar a alteração.

### 5.3 Configurar usuário e serviços

1. **Seu nome:** `Suporte`
2. **Nome do servidor:** `app01`
3. **Nome de usuário:** `suporte`
4. **Senha:** `Senha@2026`
5. **Confirmar senha:** `Senha@2026`
6. **Ubuntu Pro:** selecione **Skip for now** (não é necessário para a aula).
7. **OpenSSH server:** marque **Install OpenSSH server**.
8. **Featured Server Snaps:** não marque nenhum snap opcional
   (MicroK8s, Nextcloud, etc.). O disco é de 14 GB e esses pacotes não são necessários agora.
9. Confirme e aguarde a instalação. O processo baixa e instala o conjunto padrão do Ubuntu Server.
10. Ao final, selecione **Reboot Now**.
11. Quando aparecer a mensagem para remover a mídia, pressione **Enter**.
12. Se a VM reiniciar no instalador, desligue-a, remova a ISO em
    **Configurações → Armazenamento** e inicie novamente.

---

## 6. Primeiro acesso e atualização do sistema

No console da VM, faça login:

```text
app01 login: suporte
Password: Senha@2026
```

### 6.1 Conferir o particionamento

Antes de atualizar, confirme que o disco ficou dividido como planejado:

```bash
lsblk -f
df -hT
swapon --show
findmnt /
findmnt /home
findmnt /boot/efi
```

O resultado esperado é semelhante a este:

| Comando | O que deve mostrar |
| :--- | :--- |
| `lsblk -f` | Quatro partições: `vfat` em `/boot/efi`, `swap` em `[SWAP]`, `ext4` em `/` e `ext4` em `/home` |
| `df -hT` | Sistemas de arquivos `/` e `/home` montados, com os tamanhos próximos de 9 GB e 2,8 GB |
| `swapon --show` | A partição swap ativa, com cerca de 2 GB |
| `findmnt /`, `findmnt /home` e `findmnt /boot/efi` | Os três pontos de montagem com o dispositivo correto |

Exemplo de saída do `lsblk -f`:

```text
NAME   FSTYPE FSVER LABEL UUID                                 FSAVAIL FSUSE% MOUNTPOINTS
sda
├─sda1 vfat   FAT32       1A2B-3C4D                             180M     1% /boot/efi
├─sda2 swap   1           9E8D-7C6B                              [SWAP]
├─sda3 ext4   1.0         1234abcd-5678-90ef-1234-567890abcdef    7G    12% /
└─sda4 ext4   1.0         abcdef12-3456-7890-abcd-ef1234567890  2,5G     5% /home
```

> Se `/home` não aparecer montado, revise o particionamento no instalador. Se a swap não estiver
> ativa, confira se a partição foi formatada como `swap` e reinicie a VM.

Confira o hostname e atualize o sistema:

```bash
hostnamectl
sudo timedatectl set-timezone America/Sao_Paulo
sudo apt update
sudo NEEDRESTART_MODE=a apt full-upgrade -y
```

Se o kernel ou a biblioteca base forem atualizados, reinicie:

```bash
sudo reboot
```

Instale ferramentas úteis de diagnóstico:

```bash
sudo apt install -y curl vim htop net-tools
```

> **Disco de 14 GB:** após a instalação completa e as atualizações, o uso do sistema deve ficar
> bem abaixo do limite. Se o `apt` reclamar de espaço, confira com `df -h` e remova o cache com
> `sudo apt clean`. Não instale snaps opcionais nesta etapa.

---

## 7. Configurar a rede estática com Netplan

### 7.1 Identificar as interfaces

```bash
ip -br a
ls /etc/netplan/
```

Resultado esperado:

- `enp0s3` (ou similar) — adaptador **NAT**, com IP DHCP;
- `enp0s8` (ou similar) — adaptador da **rede interna**, que receberá o IP fixo.

> Os nomes podem variar. Use exatamente os nomes que aparecerem no `ip -br a`.
> Se o arquivo do Netplan tiver outro nome (ex.: `00-installer-config.yaml`), edite o arquivo
> listado em `/etc/netplan/` em vez do `50-cloud-init.yaml`.

### 7.2 Editar o arquivo do Netplan

Faça um backup e abra o arquivo:

```bash
sudo cp /etc/netplan/50-cloud-init.yaml /etc/netplan/50-cloud-init.yaml.bak
sudo nano /etc/netplan/50-cloud-init.yaml
```

Para o **APP01**, deixe o conteúdo assim (ajuste os nomes das interfaces se necessário):

```yaml
network:
  version: 2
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

Regras importantes:

- Use **2 espaços** para cada nível de indentação. Nunca use TAB.
- O adaptador NAT (`enp0s3`) continua com `dhcp4: true` para dar internet à VM.
- O adaptador interno (`enp0s8`) recebe o IP fixo `192.168.10.20/24`.
- Não declare duas rotas padrão ao mesmo tempo. Nesta aula, a rota padrão continua vindo do NAT.
- Quando o **FW01** (`192.168.10.1`) estiver ativo, você poderá adicionar a rota padrão na
  interface interna:

  ```yaml
      routes:
        - to: default
          via: 192.168.10.1
  ```

### 7.3 Aplicar e testar

```bash
sudo chmod 600 /etc/netplan/50-cloud-init.yaml
sudo netplan generate
sudo netplan apply
```

Confira o endereço e a rota:

```bash
ip -br a
ip route
```

Teste a conectividade:

```bash
ping -c 3 192.168.10.2
ping -c 3 1.1.1.1
```

- `192.168.10.2` é o DC01. Se ele ainda não estiver ligado, o teste pode falhar; isso não
  invalida a configuração do IP.
- `1.1.1.1` testa a saída pela NAT.
- Para testar apenas a rede interna, use `ping` para outra VM com IP `192.168.10.x`.

> Se o `netplan apply` retornar erro de YAML, revise a indentação e execute
> `sudo netplan --debug apply` para ver o detalhe.

---

## 8. SSH e firewall básico

Confira o serviço SSH:

```bash
sudo systemctl status ssh --no-pager
```

Libere o SSH **antes** de ativar o firewall:

```bash
sudo ufw allow OpenSSH
sudo ufw --force enable
sudo ufw status verbose
```

Teste o acesso remoto a partir de outra VM da rede interna:

```bash
ssh suporte@192.168.10.20
```

> Nesta aula, a autenticação por senha ainda está habilitada. O endurecimento do SSH, com chaves
> e bloqueio de root, será feito na **Aula 19**.

---

## 9. Criar o snapshot baseline

1. Desligue a VM de forma limpa:

   ```bash
   sudo poweroff
   ```

2. No VirtualBox, selecione a VM `APP01`.
3. Abra **Máquina → Tirar snapshot** (ou o ícone de snapshots).
4. Use o nome **`baseline-uc7`** e uma descrição curta, por exemplo:
   `Ubuntu Server 24.04 instalado, rede estática validada e SSH ativo`.
5. Clique em **OK**.

Pelo terminal do host, o comando equivalente é:

```powershell
VBoxManage snapshot "APP01" take "baseline-uc7"
VBoxManage snapshot "APP01" list
```

---

## 10. Repetir para o DB01

O processo é o mesmo. Crie a segunda VM com os dados abaixo:

| Item | APP01 | DB01 |
| :--- | :--- | :--- |
| Nome da VM | `APP01` | `DB01` |
| Nome do servidor | `app01` | `db01` |
| IP interno | `192.168.10.20/24` | `192.168.10.30/24` |
| Disco virtual | 14 GB | 14 GB |
| Usuário | `suporte` | `suporte` |
| Senha | `Senha@2026` | `Senha@2026` |
| OpenSSH | instalado | instalado |
| Snapshot | `baseline-uc7` | `baseline-uc7` |

No Netplan do DB01, troque apenas o endereço:

```yaml
      addresses:
        - 192.168.10.30/24
```

> Se o host tiver apenas 8 GB de RAM, instale e configure uma VM por vez. Não mantenha APP01 e
> DB01 ligados simultaneamente durante a instalação.

---

## 11. Evidências da aula

Registre no documento do projeto integrador:

- Print da tela de criação da VM com o disco de **14 GB**.
- Print das configurações de rede (dois adaptadores: NAT e `intnet`).
- Print do particionamento com `/boot/efi`, `swap`, `/` e `/home`.
- Print da tela de perfil com o hostname `app01`.
- Print do OpenSSH marcado durante a instalação.
- Saída de `ip -br a`, `ip route`, `lsblk -f`, `df -hT` e `swapon --show`.
- Saída de `ping` para o DC01 e para `1.1.1.1`.
- Saída de `sudo ufw status verbose`.
- Print do snapshot `baseline-uc7` no VirtualBox.
- Ficha do DB01 com as mesmas evidências e o IP `192.168.10.30`.

---

## 12. Problemas comuns

| Problema | Causa provável | Solução |
| :--- | :--- | :--- |
| A VM não inicia pela ISO | ISO não anexada ou ordem de boot errada | Confira **Armazenamento** e a ordem de boot |
| Tela preta com EFI | ISO ou modo de firmware incompatível | Confira se a ISO é a de 64 bits; teste desmarcar EFI apenas se necessário |
| Instalador não encontra o disco | Controlador ou VDI não anexado | Confira **Armazenamento → Controlador SATA/IDE** |
| Falta espaço durante o `apt` | Snaps opcionais ou cache acumulado | `sudo apt clean`; não instale snaps opcionais; confira `df -h` |
| `netplan apply` falha | Indentação com TAB ou nomes de interface errados | Use 2 espaços, confira `ip -br a` e rode `sudo netplan --debug apply` |
| Sem internet na VM | Adaptador NAT desconectado | Confira **Adaptador 1 = NAT** e **Cabo conectado** |
| Outra VM não responde ao ping | Rede interna diferente ou firewall | Confira o nome `intnet` nas duas VMs e o `ufw` |
| SSH recusado | Serviço parado ou porta bloqueada | `sudo systemctl status ssh` e `sudo ufw allow OpenSSH` |
| Teclado com teclas trocadas | Layout incorreto no instalador | `sudo dpkg-reconfigure keyboard-configuration` |

> **Se o disco de 14 GB ficar muito apertado** para o seu conjunto de pacotes, aumente o VDI para
> 20 GB e refaça o particionamento. O importante é manter a instalação **completa**, com
> `/boot/efi`, `swap`, `/` e `/home`, e registrar as medidas usadas na ficha.

---

## 13. Relação com o projeto

Esta aula entrega o servidor Linux base da NexaTech. O APP01 será usado para Apache/PHP, DNS e
DHCP de prática; o DB01 receberá o banco de dados. A instalação documentada e o snapshot
`baseline-uc7` permitem voltar a um estado conhecido antes das próximas configurações.

**O que fica em aberto:** operar serviços, processos, logs e agendamentos no Linux.

**Impacto de negócio:** padronizar a instalação reduz erros, facilita a recuperação e garante que
todos os alunos partam do mesmo ambiente.

---

> Consulte também o [guia da aula](../README.md), a [apresentação](../apresentacao_aula16.html) e a [atividade](../atividade.md).
