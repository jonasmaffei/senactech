# Laboratório VirtualBox — Aula 16: Instalação completa do Ubuntu Server 24.04

**Ambiente:** VirtualBox (criação manual da VM)
**Base comum:** [`laboratorio_virtual/`](../../../../laboratorio_virtual/README.md)
**Entrega da aula:** Checklist de instalação do APP01 e do DB01, com particionamento, rede, SSH e evidências.

> Este é o **primeiro laboratório do Bloco 3**. O roteiro cobre a instalação **completa** do
> Ubuntu Server 24.04 LTS, usando um **disco virtual de 12 GB** no VirtualBox. Não use a opção
> de instalação minimizada.
>
> A apresentação e este laboratório usam o mesmo disco de **12 GB**, dimensionado para caber com
> folga no host do aluno. As partições abaixo foram ajustadas a esse tamanho. Registre na ficha as
> medidas realmente usadas.

---

## 1. Identificação

- **Tema:** instalação de servidor Linux sem interface gráfica e configuração de rede estática.
- **VMs:** `APP01` (principal) e `DB01` (repetição do processo).
- **Sistema:** Ubuntu Server 24.04 LTS (64 bits), sem GUI.
- **Disco virtual:** 12 GB, VDI, alocação dinâmica.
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

1. Criar a VM no VirtualBox com disco virtual de **12 GB**.
2. Instalar o Ubuntu Server 24.04 LTS **completo** (não minimizado), sem interface gráfica.
3. Instalar o **APP01** com disco inteiro sem LVM e o **DB01** com particionamento manual (EFI, `swap`, `/` e `/home`).
4. Criar o usuário `suporte` com `sudo` e a senha `Senha@2026`.
5. Instalar o OpenSSH server e configurar a rede estática com Netplan.
6. Atualizar o sistema, ativar o firewall e criar o snapshot `baseline-uc7`.

---

## 3. Antes de começar

1. Feche todas as VMs da UC que estiverem em execução.
2. Confirme que o host tem pelo menos:
   - 1024 MB de RAM livres para a VM;
   - 12 GB de espaço livre em disco para o VDI;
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
4. Memória RAM: **1024 MB**.
5. Processadores: **1 vCPU**.
6. Clique em **Avançar**.
7. No disco rígido, escolha **Criar um disco rígido virtual agora**.
8. Clique em **Criar**.

### 4.2 Criar o disco virtual de 12 GB

Na janela do disco:

1. Selecione **VDI (VirtualBox Disk Image)**.
2. Escolha **Dinamicamente alocado**.
3. Defina o tamanho como **14,00 GB** (aproximadamente `14336 MB`).
4. Confirme o local do arquivo, por exemplo:
   `APP01/APP01.vdi`.
5. Clique em **Criar**.

> A alocação dinâmica faz o arquivo crescer conforme o uso. O limite máximo do disco da VM,
> porém, será de 12 GB. Não pré-aloque o disco inteiro para não ocupar espaço desnecessário no host.

### 4.3 Ajustar o hardware da VM

Com a VM `APP01` selecionada, abra **Configurações**:

1. **Sistema → Placa-mãe**
   - Marque **Habilitar EFI (somente SOs especiais)**.
   - Mantenha o chipset padrão (PIIX3 ou ICH9).
2. **Sistema → Processador**
   - Confirme **1 CPU**.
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

## 5. Instalar o APP01 com disco inteiro (sem LVM)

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
   - Confirme no VirtualBox que o **Adaptador 1 (NAT)** está com o **cabo conectado** antes de iniciar a instalação.
   - Deixe o adaptador **NAT** em **DHCP** para ter internet durante a instalação.
   - No adaptador da **rede interna**, pode manter DHCP ou deixar sem configuração; se aparecer
     *timeout*, prossiga. O IP fixo será configurado depois com Netplan.
   - Anote os nomes das interfaces exibidos (ex.: `enp0s3` e `enp0s8`).
   - Se a tela de rede não mostrar IP no adaptador NAT, **não continue**: confira o cabo no
     Adaptador 1. Sem DHCP, o arquivo do Netplan pode não ser criado.
7. **Proxy HTTP:** deixe em branco.
8. **Mirror do apt:** mantenha o padrão ou use um mirror brasileiro, por exemplo
   `http://br.archive.ubuntu.com/ubuntu`.
9. **Armazenamento:** escolha **Use an entire disk** e **desmarque o LVM** (detalhes abaixo).

### 5.1 Layout do APP01

O APP01 usa o **disco inteiro, sem LVM**. O instalador cria automaticamente:

| Ordem | Partição | Tamanho | Formato | Montagem |
| :---: | :--- | :--- | :--- | :--- |
| 1 | EFI (automática) | ~0,5 a 1 GB | FAT32 | `/boot/efi` |
| 2 | raiz | restante (~11 GB) | ext4 | `/` |

- **Não haverá `/home` separado** no APP01.
- **Não crie partições manualmente** no APP01.
- Em algumas versões, o instalador pode criar também uma partição `/boot`; isso não é erro.
  O que não deve existir no APP01 é um `/home` separado.
- O **DB01** usará o particionamento manual detalhado na **seção 10**.

### 5.2 Passo a passo no instalador (APP01)

Na tela **Storage configuration**:

1. Selecione **Use an entire disk**.
2. Selecione o disco virtual de **12 GB** (`VBOX HARDDISK` ou `/dev/sda`).
3. **Desmarque** a opção **Set up this disk as an LVM group**.
4. Confira o resumo: o instalador deve mostrar a **ESP** em `/boot/efi` e a **raiz ext4** em `/`
   usando o restante do disco.
5. Selecione **Done**.
6. Selecione **Continue**.
7. Na confirmação de ação destrutiva, selecione **Continue**.
8. Se o instalador pedir o dispositivo do carregador de inicialização, selecione o disco virtual
   (`/dev/sda`). Nunca selecione um disco físico do host.

> **Não escolha Custom storage layout no APP01.** O particionamento manual é exclusivo do DB01.
> Se a tela não mostrar “Use an entire disk”, escolha a opção de usar o disco inteiro e mantenha o
> LVM desmarcado.

### 5.3 Configurar usuário e serviços

1. **Seu nome:** `Suporte`
2. **Nome do servidor:** `app01`
3. **Nome de usuário:** `suporte`
4. **Senha:** `Senha@2026`
5. **Confirmar senha:** `Senha@2026`
6. **Ubuntu Pro:** selecione **Skip for now** (não é necessário para a aula).
7. **OpenSSH server:** marque **Install OpenSSH server**.
8. **Featured Server Snaps:** não marque nenhum snap opcional
   (MicroK8s, Nextcloud, etc.). O disco é de 12 GB e esses pacotes não são necessários agora.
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

### 6.1 Conferir o particionamento do APP01

Antes de atualizar, confirme que o disco ficou com o layout guiado (ESP + raiz):

```bash
lsblk -f
df -hT
findmnt /
findmnt /boot/efi
```

O resultado esperado é semelhante a este:

| Comando | O que deve mostrar |
| :--- | :--- |
| `lsblk -f` | ESP em `/boot/efi` e raiz `ext4` em `/`; se houver `/boot` separado, também é aceitável |
| `df -hT` | Sistema de arquivos `/` montado com cerca de 11 GB |
| `findmnt /` e `findmnt /boot/efi` | Os dois pontos de montagem com o dispositivo correto |

Exemplo de saída do `lsblk -f`:

```text
NAME   FSTYPE FSVER LABEL UUID                                 FSAVAIL FSUSE% MOUNTPOINTS
sda
├─sda1 vfat   FAT32       1A2B-3C4D                             900M     1% /boot/efi
└─sda2 ext4   1.0         1234abcd-5678-90ef-1234-567890abcdef  9,5G    12% /
```

> No APP01, **não** deve existir `/home` separado: o modo **Use an entire disk** cria apenas a ESP
> e a raiz. O particionamento com `/home` é feito no **DB01**, na seção 10.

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

> **Disco de 12 GB:** após a instalação completa e as atualizações, o uso do sistema deve ficar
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
>
> **Se `/etc/netplan/` estiver vazio**, o instalador não recebeu DHCP (cabo do Adaptador 1
> desconectado). Registre a evidência e siga para a **Aula 17**, que recupera esse cenário
> criando o arquivo do zero. Não tente adivinhar o nome do arquivo.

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

## 10. Instalar o DB01 com particionamento manual

O DB01 é a segunda VM e usa o **particionamento manual**. As diferenças em relação ao APP01 são:

| Item | APP01 | DB01 |
| :--- | :--- | :--- |
| Nome da VM | `APP01` | `DB01` |
| Nome do servidor | `app01` | `db01` |
| IP interno | `192.168.10.20/24` | `192.168.10.30/24` |
| Disco virtual | 12 GB | 12 GB |
| Armazenamento | **Use an entire disk**, sem LVM | **Custom storage layout** |
| Partições | ESP + raiz ext4 | ESP automática + swap + `/` + `/home` |
| Usuário | `suporte` | `suporte` |
| Senha | `Senha@2026` | `Senha@2026` |
| OpenSSH | instalado | instalado |
| Snapshot | `baseline-uc7` | `baseline-uc7` |

### 10.1 Criar a VM DB01 no VirtualBox

Repita a criação da VM da **seção 4**, usando:

| Item | Valor |
| :--- | :--- |
| Nome da VM | `DB01` |
| Sistema | Ubuntu Server 24.04 LTS (64 bits) |
| RAM | **1024 MB** |
| vCPU | **1** |
| Disco | VDI de **12 GB**, alocação dinâmica |
| Firmware | **EFI habilitado** |
| Adaptador 1 | **NAT** |
| Adaptador 2 | **Rede Interna** `intnet` |
| ISO | Ubuntu Server 24.04.4 |

### 10.2 Layout final do DB01 (12 GB)

> **REGRA DE OURO — Ubuntu Server 24.04.4:** no DB01, a partição EFI **não é criada no menu Add
> GPT Partition**. Esse menu não oferece `fat32` nem `vfat`. Marque o disco como **boot device** e
> o instalador cria a ESP automaticamente.
>
> **Não crie a EFI manualmente. Não procure fat32/vfat no menu. Não avance sem a ESP em
> `/boot/efi`.**

Fluxo resumido:

```text
Custom storage layout
  → marcar o disco de 12 GB como boot device
  → ESP criada automaticamente
  → Add GPT Partition: swap 1G
  → Add GPT Partition: / 8G
  → Add GPT Partition: /home com o restante
  → Done → Continue → confirmar ação destrutiva
```

| Ordem | Partição | Tamanho | Formato | Montagem |
| :---: | :--- | :--- | :--- | :--- |
| 1 | EFI (automática) | ~0,5 a 1 GB | FAT32 | `/boot/efi` |
| 2 | swap | 1 GB | swap | — |
| 3 | raiz | 8 GB | ext4 | `/` |
| 4 | home | restante (~2 GB) | ext4 | `/home` |

**Não faça:**

- não tente criar a EFI em **Add GPT Partition**;
- não escolha `fat32` nem `vfat` no campo **Format** — essas opções não existem no instalador;
- não use LVM nem `/boot` separado neste laboratório;
- não avance enquanto a tabela **File system summary** não estiver igual à tabela acima.

### 10.3 Passo a passo no instalador (DB01)

1. Selecione a VM `DB01` e clique em **Iniciar**.
2. No menu do GRUB, escolha **Try or install Ubuntu Server**.
3. **Idioma:** `English`; **teclado:** `Portuguese (Brazil)`.
4. **Tipo de instalação:** **Ubuntu Server** padrão/completo, **não** a minimizada.
5. **Rede:** deixe o adaptador NAT em DHCP; o IP fixo será configurado depois.
6. **Proxy:** em branco. **Mirror:** padrão ou `http://br.archive.ubuntu.com/ubuntu`.
7. Na tela **Storage configuration**, selecione **Custom storage layout** e pressione **Enter**.
8. Em **AVAILABLE DEVICES**, selecione o disco de **12 GB** (`VBOX HARDDISK` ou `/dev/sda`).
9. Confirme que é o **disco virtual da VM** (`DB01.vdi`), não um disco físico do host.
10. Se houver partições de uma tentativa anterior, remova todas ou reformate o disco.
11. Marque o disco como **boot device**: procure **Use as Boot Device** (ou “usar como dispositivo
    de boot”). Em algumas versões o primeiro disco já vem marcado; apenas confirme.
12. Confirme que o instalador criou a **ESP**:
    - tamanho aproximado: **538 MiB a 1 GB**;
    - formato: **FAT32** (`vfat`);
    - montagem: **`/boot/efi`**.
    > Se a ESP não aparecer, o disco não foi marcado como boot device. Corrija isso antes de
    > continuar. Se o instalador exibir “No EFI System Partition”, volte ao passo 11.
13. Selecione o espaço livre restante e crie a **swap** com **Add GPT Partition**:
    - **Size:** `1G`
    - **Format:** `swap`
    - **Mount:** deixe **vazio**
    - **Name:** `swap` (opcional)
    - **Create**.
14. Crie a **raiz** com **Add GPT Partition**:
    - **Size:** `8G`
    - **Format:** `ext4`
    - **Mount:** `/`
    - **Name:** `root` (opcional)
    - **Create**.
15. Crie a **home** com **Add GPT Partition**:
    - **Size:** deixe vazio ou digite `max` para usar todo o restante
    - **Format:** `ext4`
    - **Mount:** `/home`
    - **Name:** `home` (opcional)
    - **Create**.
16. Confira a tabela **File system summary**. Ela deve mostrar exatamente:

    | Ordem | Montagem | Tamanho esperado | Formato |
    | :---: | :--- | :--- | :--- |
    | 1 | `/boot/efi` | 0,5 a 1 GB | FAT32 |
    | 2 | — (swap) | 1 GB | swap |
    | 3 | `/` | 8 GB | ext4 |
    | 4 | `/home` | restante (~2 GB) | ext4 |

    Se faltar qualquer uma das quatro linhas, volte e corrija **antes** de continuar.

17. Selecione **Done** e depois **Continue**.
18. Na confirmação de ação destrutiva, selecione **Continue** para formatar o disco virtual.
19. Se o instalador pedir o dispositivo do carregador de inicialização, selecione `/dev/sda`.
20. Continue a instalação.

**Cálculo do espaço:** 12 GB equivalem a aproximadamente 12.288 MB. Com ESP de 1 GB, swap de 1 GB e
raiz de 8 GB, sobram cerca de 2 GB para `/home`. Se a ESP for criada com 538 MiB, `/home` fica um
pouco maior. Registre as medidas reais na ficha.

> **Se faltar espaço:** se o instalador recusar a raiz de 8 GB, reduza para `7G` e deixe `/home`
> com o restante. Mantenha as quatro partições e registre a alteração.

### 10.4 Configurar usuário e serviços do DB01

1. **Seu nome:** `Suporte`
2. **Nome do servidor:** `db01`
3. **Nome de usuário:** `suporte`
4. **Senha:** `Senha@2026`
5. **Confirmar senha:** `Senha@2026`
6. **Ubuntu Pro:** **Skip for now**.
7. **OpenSSH server:** **Install OpenSSH server**.
8. **Featured Server Snaps:** não marque nenhum snap opcional.
9. Aguarde a instalação, selecione **Reboot Now** e remova a ISO quando solicitado.

### 10.5 Conferir o particionamento do DB01

Faça login no DB01 (`suporte` / `Senha@2026`) e confira:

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
| `df -hT` | `/` com cerca de 8 GB e `/home` com cerca de 2 GB |
| `swapon --show` | A partição swap ativa, com cerca de 1 GB |
| `findmnt /`, `findmnt /home` e `findmnt /boot/efi` | Os três pontos de montagem corretos |

Exemplo de saída do `lsblk -f`:

```text
NAME   FSTYPE FSVER LABEL UUID                                 FSAVAIL FSUSE% MOUNTPOINTS
sda
├─sda1 vfat   FAT32       1A2B-3C4D                             900M     1% /boot/efi
├─sda2 swap   1           9E8D-7C6B                              [SWAP]
├─sda3 ext4   1.0         1234abcd-5678-90ef-1234-567890abcdef  6,5G    12% /
└─sda4 ext4   1.0         abcdef12-3456-7890-abcd-ef1234567890  1,8G     5% /home
```

> Se `/home` não aparecer montado, revise o particionamento no instalador. Se a swap não estiver
> ativa, confira se a partição foi formatada como `swap` e reinicie a VM.

### 10.6 Configurar a rede do DB01

Repita a seção 7 no DB01, trocando apenas o endereço e o hostname:

```yaml
network:
  version: 2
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

Aplique e teste:

```bash
sudo chmod 600 /etc/netplan/50-cloud-init.yaml
sudo netplan generate
sudo netplan apply
ip -br a
ping -c 3 192.168.10.2
ping -c 3 1.1.1.1
```

### 10.7 Snapshot do DB01

Desligue a VM e crie o snapshot:

```bash
sudo poweroff
```

```powershell
VBoxManage snapshot "DB01" take "baseline-uc7"
VBoxManage snapshot "DB01" list
```

> Se o host tiver apenas 8 GB de RAM, instale e configure uma VM por vez. Não mantenha APP01 e
> DB01 ligados simultaneamente durante a instalação.

---

## 11. Evidências da aula

Registre no documento do projeto integrador:

- Print da tela de criação das VMs com o disco de **12 GB**.
- Print das configurações de rede (dois adaptadores: NAT e `intnet`).
- **APP01:** print da opção **Use an entire disk** com o **LVM desmarcado**.
- **APP01:** saída de `lsblk -f` mostrando apenas `vfat` em `/boot/efi` e `ext4` em `/`.
- **DB01:** print da tabela **File system summary** com as quatro partições (`/boot/efi`, swap, `/` e `/home`).
- **DB01:** saída de `lsblk -f`, `df -hT` e `swapon --show` mostrando as quatro partições.
- Print da tela de perfil com os hostnames `app01` e `db01`.
- Print do OpenSSH marcado durante as duas instalações.
- Saída de `ip -br a`, `ip route`, `ping` para o DC01 e `ping 1.1.1.1`.
- Saída de `sudo ufw status verbose`.
- Print dos snapshots `baseline-uc7` do APP01 e do DB01.

---

## 12. Problemas comuns

| Problema | Causa provável | Solução |
| :--- | :--- | :--- |
| A VM não inicia pela ISO | ISO não anexada ou ordem de boot errada | Confira **Armazenamento** e a ordem de boot |
| Tela preta com EFI | ISO ou modo de firmware incompatível | Confira se a ISO é a de 64 bits; teste desmarcar EFI apenas se necessário |
| Instalador não encontra o disco | Controlador ou VDI não anexado | Confira **Armazenamento → Controlador SATA/IDE** |
| APP01 criou LVM | Opção LVM ficou marcada | Refaça a instalação com **Use an entire disk** e LVM desmarcado |
| DB01 sem ESP ou erro “No EFI System Partition” | Disco não foi marcado como boot device | Volte ao passo 11 da seção 10.3 e marque **Use as Boot Device** |
| DB01 sem `/home` | Partição não criada com mount `/home` | Recrie com **Add GPT Partition**, ext4 e mount `/home` |
| Falta espaço durante o `apt` | Snaps opcionais ou cache acumulado | `sudo apt clean`; não instale snaps opcionais; confira `df -h` |
| `netplan apply` falha | Indentação com TAB ou nomes de interface errados | Use 2 espaços, confira `ip -br a` e rode `sudo netplan --debug apply` |
| Sem internet na VM | Adaptador NAT desconectado | Confira **Adaptador 1 = NAT** e **Cabo conectado** |
| `/etc/netplan/` vazio após a instalação | Instalador sem DHCP porque o cabo do NAT estava desconectado | Reconectar o cabo e criar o arquivo na Aula 17 |
| Outra VM não responde ao ping | Rede interna diferente ou firewall | Confira o nome `intnet` nas duas VMs e o `ufw` |
| SSH recusado | Serviço parado ou porta bloqueada | `sudo systemctl status ssh` e `sudo ufw allow OpenSSH` |
| Teclado com teclas trocadas | Layout incorreto no instalador | `sudo dpkg-reconfigure keyboard-configuration` |

> **Se o disco de 12 GB ficar muito apertado** para o seu conjunto de pacotes, aumente o VDI para
> 16 GB e repita o modo correspondente: APP01 com disco inteiro sem LVM; DB01 com as quatro
> partições manuais. Registre as medidas usadas na ficha.

---

## 13. Relação com o projeto

Esta aula entrega o servidor Linux base da NexaTech. O APP01 será usado para Apache/PHP, DNS e
DHCP de prática; o DB01 receberá o banco de dados. A instalação documentada e o snapshot
`baseline-uc7` permitem voltar a um estado conhecido antes das próximas configurações.

**O que fica em aberto:** diagnosticar e configurar a rede do servidor Linux.

**Impacto de negócio:** padronizar a instalação reduz erros, facilita a recuperação e garante que
todos os alunos partam do mesmo ambiente.

---

> Consulte também o [guia da aula](../README.md), a [apresentação](../apresentacao_aula16.html) e a [atividade](../atividade.md).
