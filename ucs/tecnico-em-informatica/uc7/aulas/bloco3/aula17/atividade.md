# Atividade - Aula 17: Administração e operação do Linux

- **Entrega:** Runbook de operação do Linux Server, com rotinas de APT, systemd, cron, logs, disco e permissões.
- **Formato:** individual ou em dupla, conforme orientação do docente
- **Peso sugerido:** atividade do bloco

---

## Objetivo

Operar o servidor Linux do laboratório com rotinas repetíveis: atualizar pacotes, controlar serviços, agendar tarefas com cron e systemd timer, analisar logs, verificar disco e revisar permissões.

## Contexto

O servidor Linux já está no ar, mas a equipe precisa de rotinas para saber o que está rodando, quanto disco resta, o que falhou e como agendar tarefas sem depender de lembretes.

**Dor:** O servidor Linux está no ar, mas não há rotinas de operação.  
**Impacto:** A equipe não sabe o que está rodando, quanto disco resta ou o que falhou.  
**Exemplo de solução:** Criar rotinas de processos, armazenamento, logs e agendamento de tarefas.  
**Prioridade:** Importante

> Use a VM **APP01** da Aula 16, com Ubuntu Server 24.04, usuário `suporte` e senha `Senha@2026`.
> Confirme a rede interna `intnet` antes de começar.

---

## O que deve ser entregue

Um **runbook** em Markdown ou PDF contendo:

1. As rotinas executadas, com os comandos usados.
2. O horário de cada agendamento (cron ou systemd timer).
3. As evidências de execução (saídas de comando, prints ou trechos de log).
4. O que fazer quando cada rotina falhar.
5. A comparação entre cron e systemd timer.

A entrega deve permitir que outra pessoa repita a operação sem ajuda.

---

## Roteiro prático

### Etapa 1 - Atualizar o sistema e registrar a origem dos pacotes

1. Confira os repositórios configurados:

   ```bash
   cat /etc/apt/sources.list.d/ubuntu.sources
   ```

2. Atualize a lista e instale as versões disponíveis:

   ```bash
   sudo apt update
   sudo apt upgrade -y
   sudo apt full-upgrade -y
   ```

3. Veja o que está instalado e o que pode ser removido:

   ```bash
   apt list --upgradable
   sudo apt autoremove -y
   sudo apt clean
   ```

4. Registre no runbook:

   - data e hora da atualização;
   - quantidade de pacotes atualizados;
   - espaço liberado por `apt clean` (`df -h` antes e depois);
   - qualquer erro exibido pelo APT.

> O `update` atualiza a lista de pacotes. O `upgrade` instala as versões novas. O `full-upgrade`
> também resolve mudanças de dependências. O `autoremove` remove pacotes que não são mais necessários.

---

### Etapa 2 - Criar uma rotina própria e executá-la como serviço systemd

1. Crie o diretório de logs e o script da rotina:

   ```bash
   sudo mkdir -p /var/log/nexatech
   sudo tee /usr/local/bin/rotina-nexatech.sh >/dev/null <<'EOF'
   #!/usr/bin/env bash
   set -euo pipefail
   LOG=/var/log/nexatech/rotina.log
   mkdir -p /var/log/nexatech
   {
     echo "== $(date '+%F %T') =="
     echo "host: $(hostname)"
     echo "uptime: $(uptime -p)"
     echo "disco /:"
     df -h /
   } >> "$LOG"
   EOF
   sudo chmod 750 /usr/local/bin/rotina-nexatech.sh
   ```

2. Teste o script manualmente:

   ```bash
   sudo /usr/local/bin/rotina-nexatech.sh
   sudo tail -n 20 /var/log/nexatech/rotina.log
   ```

3. Crie a unit do serviço:

   ```bash
   sudo tee /etc/systemd/system/rotina-nexatech.service >/dev/null <<'EOF'
   [Unit]
   Description=Rotina de operacao NexaTech
   After=network.target

   [Service]
   Type=oneshot
   ExecStart=/usr/local/bin/rotina-nexatech.sh
   User=root

   [Install]
   WantedBy=multi-user.target
   EOF
   ```

4. Recarregue o systemd, habilite e execute:

   ```bash
   sudo systemctl daemon-reload
   sudo systemctl enable --now rotina-nexatech.service
   sudo systemctl status rotina-nexatech.service --no-pager
   sudo journalctl -u rotina-nexatech.service --no-pager
   ```

5. Registre as saídas de `systemctl is-enabled` e `systemctl is-active`.

---

### Etapa 3 - Praticar cron com rotinas reais

O cron é indicado para tarefas simples e periódicas. Use **caminhos absolutos** e redirecione a saída para um log, porque o ambiente do cron é mínimo.

1. Crie o script de backup do `/etc`:

   ```bash
   sudo tee /usr/local/bin/backup-nexatech.sh >/dev/null <<'EOF'
   #!/usr/bin/env bash
   set -euo pipefail

   DATA=$(date +%F)
   DEST=/var/backups/nexatech
   LOG=/var/log/nexatech/backup.log

   mkdir -p "$DEST" /var/log/nexatech
   if tar -czf "$DEST/etc-$DATA.tar.gz" /etc; then
     STATUS=OK
   else
     STATUS=WARN
   fi
   find "$DEST" -type f -name 'etc-*.tar.gz' -mtime +7 -delete
   echo "$(date '+%F %T') backup $STATUS: $DEST/etc-$DATA.tar.gz" >> "$LOG"
   EOF
   sudo chmod 750 /usr/local/bin/backup-nexatech.sh
   sudo mkdir -p /var/backups/nexatech
   ```

   > O `tar` pode avisar que um arquivo de `/etc` mudou durante a leitura. Em um servidor em uso,
   > isso é normal; o backup é concluído.

2. Abra o crontab do root:

   ```bash
   sudo crontab -e
   ```

3. Adicione as rotinas abaixo. Ajuste o editor se necessário.

   ```cron
   SHELL=/bin/bash
   PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

   # Backup diário do /etc às 02:00
   0 2 * * * /usr/local/bin/backup-nexatech.sh >> /var/log/nexatech/backup.log 2>&1

   # Limpeza de arquivos antigos de /tmp todos os dias às 03:30
   30 3 * * * /usr/bin/find /tmp -type f -atime +2 -delete

   # Relatório de disco toda segunda-feira às 07:00
   0 7 * * 1 /usr/bin/df -h > /var/log/nexatech/disco-semanal.log

   # Registrar o horário de cada boot
   @reboot /usr/bin/uptime >> /var/log/nexatech/boot.log

   # Teste rápido: executar a rotina a cada 2 minutos (remova depois da evidência)
   */2 * * * * /usr/local/bin/rotina-nexatech.sh >> /var/log/nexatech/rotina-cron.log 2>&1
   ```

4. Salve e confira o crontab:

   ```bash
   sudo crontab -l
   ```

5. Aguarde alguns minutos e comprove a execução:

   ```bash
   sudo tail -n 20 /var/log/nexatech/rotina-cron.log
   sudo grep CRON /var/log/syslog | tail -n 20
   sudo journalctl -u cron --since "10 minutes ago" --no-pager
   ls -lh /var/backups/nexatech
   ```

6. Depois de registrar a evidência, remova a linha de teste de 2 minutos e deixe apenas os
   agendamentos definitivos.

#### Desafios de cron

Resolva e registre no runbook:

1. Agende a rotina `rotina-nexatech.sh` para rodar **a cada 10 minutos**.
2. Agende um relatório de uso de disco para **toda sexta-feira às 18:00**, gravando em
   `/var/log/nexatech/disco-sexta.log`.
3. Agende a limpeza de arquivos de `/tmp` com mais de **3 dias** para **todo dia às 04:15**.
4. Explique por que o cron precisa de caminhos absolutos e de `>> arquivo 2>&1`.
5. Teste o que acontece se o script não tiver permissão de execução e registre o erro.

---

### Etapa 4 - Criar o equivalente com systemd timer

O systemd timer registra a execução no journal e pode recuperar tarefas perdidas com `Persistent=true`.

1. Crie o serviço de backup:

   ```bash
   sudo tee /etc/systemd/system/backup-nexatech.service >/dev/null <<'EOF'
   [Unit]
   Description=Backup diario do /etc da NexaTech

   [Service]
   Type=oneshot
   ExecStart=/usr/local/bin/backup-nexatech.sh
   User=root
   EOF
   ```

2. Crie o timer:

   ```bash
   sudo tee /etc/systemd/system/backup-nexatech.timer >/dev/null <<'EOF'
   [Unit]
   Description=Agenda o backup diario da NexaTech

   [Timer]
   OnCalendar=daily
   Persistent=true
   Unit=backup-nexatech.service

   [Install]
   WantedBy=timers.target
   EOF
   ```

3. Ative e valide:

   ```bash
   sudo systemctl daemon-reload
   sudo systemctl enable --now backup-nexatech.timer
   systemctl list-timers --all
   systemctl is-active backup-nexatech.timer
   systemctl is-enabled backup-nexatech.timer
   sudo journalctl -u backup-nexatech.service --no-pager
   ```

4. Se o backup também estiver no cron, remova a linha do cron para não gerar duas execuções.
   Registre no runbook qual mecanismo ficou responsável por cada rotina.

---

### Etapa 5 - Analisar logs e identificar um erro

1. Consulte os logs do serviço e do sistema:

   ```bash
   sudo journalctl -u rotina-nexatech.service --no-pager
   sudo journalctl -b -p err
   sudo journalctl --since "1 hour ago"
   sudo tail -n 30 /var/log/syslog
   sudo tail -n 30 /var/log/auth.log
   ```

2. Provoque um erro controlado: remova temporariamente a permissão de execução do script:

   ```bash
   sudo chmod -x /usr/local/bin/rotina-nexatech.sh
   sudo systemctl start rotina-nexatech.service
   sudo systemctl status rotina-nexatech.service --no-pager
   sudo journalctl -u rotina-nexatech.service --no-pager
   ```

3. Identifique no log a mensagem de erro (por exemplo, `203/EXEC`) e corrija:

   ```bash
   sudo chmod +x /usr/local/bin/rotina-nexatech.sh
   sudo systemctl start rotina-nexatech.service
   sudo systemctl status rotina-nexatech.service --no-pager
   ```

4. Registre no runbook:

   - o erro encontrado;
   - o comando que revelou o erro;
   - a causa;
   - a correção aplicada.

---

### Etapa 6 - Verificar disco, processos e permissões

1. Verifique o espaço e as montagens:

   ```bash
   df -h
   du -sh /var/log /var/cache/apt /var/backups
   lsblk
   findmnt
   ```

2. Verifique os processos que mais consomem recursos:

   ```bash
   ps aux --sort=-%cpu | head
   ps aux --sort=-%mem | head
   free -h
   uptime
   ```

3. Confira as permissões dos scripts e dos diretórios:

   ```bash
   ls -l /usr/local/bin/rotina-nexatech.sh /usr/local/bin/backup-nexatech.sh
   namei -l /usr/local/bin/rotina-nexatech.sh
   sudo ls -ld /var/log/nexatech /var/backups/nexatech
   ```

4. Se `/` estiver acima de 80%, registre no runbook qual diretório está consumindo espaço e a
   ação tomada (limpeza de cache, rotação de logs ou aumento do disco).

---

## Modelo de runbook

Preencha a tabela abaixo no documento de entrega:

| Rotina | Comando/script | Agendamento | Evidência | Se falhar |
| :--- | :--- | :--- | :--- | :--- |
| Atualização de pacotes | `apt update/upgrade` | manual ou semanal | saída do APT e `df -h` | conferir repositórios e espaço |
| Rotina de operação | `/usr/local/bin/rotina-nexatech.sh` | systemd/cron | `journalctl` e `/var/log/nexatech/rotina.log` | `systemctl status` e permissões |
| Backup do `/etc` | `/usr/local/bin/backup-nexatech.sh` | timer diário ou cron 02:00 | `ls -lh /var/backups/nexatech` | conferir `tar`, espaço e log |
| Limpeza do `/tmp` | `find /tmp -type f -atime +2 -delete` | cron 03:30 | `grep CRON /var/log/syslog` | revisar caminho e permissão |
| Relatório de disco | `df -h` | cron segunda 07:00 | `/var/log/nexatech/disco-semanal.log` | conferir crontab e PATH |
| Registro de boot | `uptime` | `@reboot` | `/var/log/nexatech/boot.log` | conferir se o cron está ativo |

Inclua também:

- nome do servidor, IP e data;
- responsável pela operação;
- horário de início e fim da atividade;
- principais dificuldades e como foram resolvidas.

---

## Evidências esperadas

- Saída de `cat /etc/apt/sources.list.d/ubuntu.sources`.
- Saída de `apt list --upgradable` e do `apt upgrade`.
- `systemctl status` e `journalctl` do serviço `rotina-nexatech`.
- `sudo crontab -l` com as rotinas agendadas.
- Trecho de `/var/log/syslog` mostrando a execução do cron.
- Arquivo de backup em `/var/backups/nexatech` com data.
- `systemctl list-timers --all` e `journalctl -u backup-nexatech.service`.
- `df -h`, `du -sh`, `lsblk` e `namei -l` dos scripts.
- Registro do erro provocado e da correção.
- Runbook preenchido.

---

## Para refletir

1. Qual a diferença prática entre cron e systemd timer para uma tarefa que precisa de log e reinício automático?
2. Por que um script que funciona no terminal pode falhar no cron?
3. O que acontece se duas rotinas de backup rodarem ao mesmo tempo? Como evitar?
4. Por que `/` acima de 80% exige ação mesmo que o servidor ainda esteja respondendo?
5. Por que o script deve ter permissão de execução e caminho absoluto?

---

## Critérios de avaliação

| Critério | Peso sugerido |
| :--- | :---: |
| Rotinas de APT e systemd funcionando e documentadas | 20% |
| Rotinas de cron corretas, com caminhos absolutos e logs | 30% |
| Timer systemd configurado e validado | 15% |
| Análise de logs e correção do erro provocado | 15% |
| Verificação de disco, permissões e organização | 10% |
| Runbook claro, completo e reproduzível | 10% |

---

> Consulte o [guia da aula](README.md), a [apresentação](apresentacao_aula17.html) e o [roteiro de laboratório](laboratorio_virtual/README.md).
