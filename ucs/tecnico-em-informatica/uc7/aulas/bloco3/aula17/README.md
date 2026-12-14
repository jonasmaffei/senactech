# Aula 17 - Administração e operação do Linux

**Data sugerida:** 09/12/2026 (quarta-feira)
**Bloco:** 3 - Linux Server e Segurança
**Carga:** 3 horas

---

## Objetivo

Operar serviços, processos, armazenamento, logs e agendamentos em um servidor Linux.

---

## Situação de aprendizagem

O servidor Linux já está no ar, mas a equipe precisa de rotinas para saber o que está rodando, quanto disco resta, o que falhou e como agendar tarefas sem depender de lembretes.

## Dor da NexaTech e solução

| Dor | Impacto | Exemplo de solução | Prioridade |
| :--- | :--- | :--- | :--- |
| O servidor Linux está no ar, mas não há rotinas de operação. | A equipe não sabe o que está rodando, quanto disco resta ou o que falhou. | Criar rotinas de processos, armazenamento, logs e agendamento de tarefas. | Importante |

---

## Conteúdo

| Item | O que é |
| :--- | :--- |
| [`atividade.md`](atividade.md) | Entrega da aula: Runbook de operação do Linux Server. |
| [`apresentacao_aula17.html`](apresentacao_aula17.html) | Slides de conceito (abra no navegador) |
| [`laboratorio_virtual/`](laboratorio_virtual/README.md) | Roteiro prático com VirtualBox |
| `scripts/` | Automação e apoio (a produzir, quando necessário) |

### Tópicos

| Tópico |
| :--- |
| APT: sources.list, update, upgrade e remoção de pacotes |
| systemd: units, enable, start, status e journalctl |
| Processos: ps, top, htop e kill |
| Disco: df, du, lsblk, mount e LVM |
| Permissões: chmod, chown e umask |
| Logs em /var/log e logrotate |
| cron e systemd timers |
| Chaves SSH e sessões persistentes com tmux/screen |

### Ferramentas

systemd, journalctl, htop, cron, tmux, rsync

---

## Prática em laboratório

Rotinas de operação e um serviço próprio rodando sob systemd.

1. Configurar os repositórios e atualizar o sistema com APT
2. Criar um serviço systemd simples
3. Agendar rotinas com cron (backup, limpeza e relatório de disco)
4. Criar o equivalente de backup com systemd timer
5. Analisar logs e identificar um erro
6. Verificar uso de disco e permissões de arquivos
7. Registrar as rotinas e evidências no runbook

> Registre evidências: prints, saídas de comando, configurações e testes. Elas serão exigidas no projeto integrador.

---

## Atividade

- **Entrega:** Runbook de operação do Linux Server.
- **Enunciado:** [`atividade.md`](atividade.md)
- **Pergunta de reflexão:** Qual a diferença prática entre cron e systemd timer para uma tarefa que precisa de log e reinício automático?

---

## Relação com o projeto

Transforma a instalação da Aula 16 em operação repetível e auditável.

**O que fica em aberto:** Com a operação sob controle, é hora de publicar os serviços de rede no Linux.

**Impacto de negócio:** Rotinas documentadas reduzem dependência de pessoas e tempo de recuperação.


## Próxima aula

**Aula 18 - Usuários, grupos e permissões no Linux.** Gerenciar usuários, grupos, permissões e sudo no Ubuntu Server.

---

> Voltar para o [índice do Bloco 3](../README.md).
