# Aula 15 - GPOs e políticas de segurança

**Data sugerida:** 04/12/2026 (sexta-feira)
**Bloco:** 2 - Windows Server
**Carga:** 3 horas

---

## Objetivo

Aplicar políticas de grupo para padronizar segurança e configurações nos clientes do domínio.

---

## Situação de aprendizagem

A auditoria interna apontou senhas fracas, telas que não bloqueiam e unidades de rede mapeadas manualmente. A equipe precisa padronizar isso sem visitar cada computador.

## Dor da NexaTech e solução

| Dor | Impacto | Exemplo de solução | Prioridade |
| :--- | :--- | :--- | :--- |
| A auditoria interna apontou senhas fracas, telas que não bloqueiam e unidades mapeadas manualmente. | O ambiente fica vulnerável e as configurações se perdem a cada troca de máquina. | Aplicar GPOs de senha, bloqueio de tela e mapeamento de unidades por política. | Essencial |

---

## Conteúdo

| Item | O que é |
| :--- | :--- |
| [`atividade.md`](atividade.md) | Entrega da aula: Catálogo de GPOs com objetivo, escopo, configuração e evidência de aplicação. |
| [`apresentacao_aula15.html`](apresentacao_aula15.html) | Slides de conceito (abra no navegador) |
| [`laboratorio_virtual/`](laboratorio_virtual/README.md) | Roteiro prático com VirtualBox |
| `scripts/` | Automação e apoio (a produzir, quando necessário) |

### Tópicos

| Tópico |
| :--- |
| Objetos de GPO, escopo e herança |
| Ordem de precedência e filtragem de segurança |
| Política de senha e bloqueio de conta |
| Firewall, atualizações e restrições de software |
| Mapeamento de unidades e impressoras |
| Auditoria e diagnóstico com gpresult e RSOP |

### Ferramentas

Group Policy Management Console, gpresult, RSOP

---

## Prática em laboratório

GPOs aplicadas em OUs específicas e validadas em clientes.

1. Criar GPO de política de senha e bloqueio de tela
2. Mapear unidades de rede e impressoras por setor
3. Aplicar configurações de firewall e atualizações
4. Validar com gpresult e testar com usuários de OUs diferentes

> **Prática mínima do laboratório:** política de senha, bloqueio de tela e mapeamento da unidade `Z:`. Firewall, atualizações e impressoras são complementos conceituais dos slides e podem ser aplicados como atividade extra.

> Registre evidências: prints, saídas de comando, configurações e testes. Elas serão exigidas no projeto integrador.

---

## Atividade

- **Entrega:** Catálogo de GPOs com objetivo, escopo, configuração e evidência de aplicação.
- **Enunciado:** [`atividade.md`](atividade.md)
- **Pergunta de reflexão:** Como a herança e a precedência de GPOs podem fazer uma política funcionar em um setor e falhar em outro?

---

## Relação com o projeto

Aplica em escala as permissões e padrões definidos nas aulas anteriores.

**O que fica em aberto:** O ambiente interno está padronizado; falta publicar serviços e permitir administração remota segura.

**Impacto de negócio:** Políticas centralizadas reduzem falhas humanas e custo de suporte.


## Próxima aula

**Aula 16 - Instalação e configuração inicial do Ubuntu Server.** Instalar o Ubuntu Server sem interface gráfica, particionar o disco e configurar rede, SSH e atualizações.

---

> Voltar para o [índice do Bloco 2](../README.md).
