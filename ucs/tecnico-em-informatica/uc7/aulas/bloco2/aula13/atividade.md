# Atividade - Aula 13: DHCP no Windows Server

**Entrega:** Plano de DHCP com escopo, exclusões, reservas e evidências de concessão.  
**Formato:** individual ou em dupla, conforme orientação do docente  
**Peso sugerido:** atividade do bloco

---

## Objetivo

Configurar escopos, reservas e opções DHCP no Windows Server para entregar endereçamento à rede.

## Contexto

Os clientes precisam receber IP, gateway e DNS automaticamente; configurar tudo à mão não escala.

## Dor e solução

**Dor:** Configurar IP, gateway e DNS manualmente em cada cliente não escala.  
**Impacto:** A configuração manual gera erros, conflitos e retrabalho a cada nova estação.  
**Exemplo de solução:** Criar escopo DHCP com faixa, exclusões e reservas para servidores e impressoras.  
**Prioridade:** Essencial

## O que deve ser entregue

Plano de DHCP com escopo, exclusões, reservas e evidências de concessão.

## Etapas

1. Criar o escopo `192.168.10.1`–`192.168.10.254`, com exclusão de `192.168.10.1`–`192.168.10.50`
2. Definir gateway `192.168.10.1` e DNS `192.168.10.2` nas opções
3. Reservar IPs para servidores e impressoras
4. Autorizar e ativar o escopo
5. Testar a concessão em um cliente

## Evidências esperadas

- Documento ou planilha com as decisões e justificativas.
- Capturas de tela ou saídas de comando que comprovem a execução.
- Registro das dificuldades encontradas e como foram resolvidas.

## Para refletir

Quais riscos existem ao entregar um gateway ou DNS errado via DHCP?

---

> Consulte o [guia da aula](README.md) e o [plano de aulas](../../../docs/04_plano-de-aulas.md).
