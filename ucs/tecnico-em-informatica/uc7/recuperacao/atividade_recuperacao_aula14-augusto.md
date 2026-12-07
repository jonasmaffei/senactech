# Atividade de Recuperação - Aula 14 (simplificada)

**Aluno:** Augusto  
**Entrega:** relatório com 5 prints e os testes feitos.  
**Formato:** individual  
**Laboratório:** `DC01`, domínio `nexatech.local`, volume `D:`.

---

## Objetivo

Fazer o básico da Aula 14:

1. instalar o **FSRM**;
2. criar uma **cota de 500 MB** na pasta Financeiro;
3. bloquear **áudio e vídeo** na pasta Secretaria;
4. habilitar **cópias de sombra** no disco `D:`;
5. testar o bloqueio e a restauração de um arquivo.

---

## Antes de começar

No `DC01`, confira se existem as pastas:

- `D:\Compartilhamento\Financeiro`
- `D:\Compartilhamento\Secretaria`

Se não existirem, crie as duas e compartilhe com o mesmo nome. Se já existirem da aula anterior, siga direto.

---

## Passo 1 - Instalar o FSRM

1. Abra **Gerenciador do Servidor → Adicionar Funções e Recursos**.
2. Vá até **Serviços de Arquivo e Armazenamento → Serviços de Arquivo e iSCSI**.
3. Marque **File Server Resource Manager**.
4. Instale e abra **Ferramentas → File Server Resource Manager**.

**Print 1:** console do FSRM aberto.

---

## Passo 2 - Criar a cota de 500 MB

1. No FSRM, abra **Quota Management → Quotas**.
2. Botão direito → **Create Quota**.
3. Caminho: `D:\Compartilhamento\Financeiro`.
4. Marque **Define custom quota properties**.
5. Limite: **500 MB**.
6. Tipo: **Hard Quota**.
7. Clique em **Create**.

**Print 2:** cota de 500 MB configurada.

---

## Passo 3 - Bloquear áudio e vídeo

1. Abra **File Screening Management → File Screens**.
2. Botão direito → **Create File Screen**.
3. Caminho: `D:\Compartilhamento\Secretaria`.
4. Modelo: **Block Audio and Video Files**.
5. Clique em **Create**.

**Print 3:** regra de bloqueio criada.

---

## Passo 4 - Ativar cópias de sombra

1. Abra **Este Computador**.
2. Botão direito no disco **D:** → **Configure Shadow Copies**.
3. Selecione `D:` e clique em **Enable**.
4. Confirme e clique em **Create Now**.

**Print 4:** disco `D:` com cópia de sombra criada.

---

## Passo 5 - Testes

### Teste A - Bloqueio de vídeo/áudio

No `CLI01`:

1. Abra `\\DC01\Secretaria`.
2. Tente copiar um arquivo `musica.mp3` ou `video.mp4`.
3. Deve aparecer **acesso negado**.

**Print 5:** mensagem de acesso negado.

### Teste B - Restaurar arquivo apagado

1. No `CLI01`, crie `\\DC01\Financeiro\teste.txt`.
2. No `DC01`, clique em **Create Now** nas cópias de sombra.
3. No `CLI01`, apague `teste.txt`.
4. Botão direito na pasta `Financeiro` → **Propriedades → Versões Anteriores**.
5. Abra a versão mais recente e copie o `teste.txt` de volta.

**Print 6:** arquivo restaurado.

> Se a cota também for testada, copie um arquivo maior que 500 MB para `\\DC01\Financeiro` e registre o bloqueio. Esse teste é opcional.

---

## Tabela de testes

| Teste | Esperado | Obtido |
| :--- | :--- | :--- |
| FSRM instalado | Console abre | |
| Cota no Financeiro | 500 MB, Hard Quota | |
| Bloqueio na Secretaria | `.mp3`/`.mp4` negado | |
| Cópia de sombra no D: | Criada | |
| Arquivo apagado | Restaurado | |

---

## O que entregar

- Prints 1 a 6.
- Tabela de testes preenchida.
- Respostas:

1. Qual a diferença entre cota rígida e cota suave?
2. Para que serve a cópia de sombra?

---

## Checklist

- [ ] FSRM instalado;
- [ ] cota de 500 MB no Financeiro;
- [ ] bloqueio de áudio/vídeo na Secretaria;
- [ ] cópia de sombra habilitada no D:;
- [ ] `.mp3`/`.mp4` bloqueado no cliente;
- [ ] arquivo apagado restaurado;
- [ ] prints e tabela entregues.

---

> Materiais de apoio: [guia da Aula 14](../aulas/bloco2/aula14/README.md) e [laboratório da Aula 14](../aulas/bloco2/aula14/laboratorio_virtual/README.md).
