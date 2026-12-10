---
name: collab-registro-decisoes
description: "Monta o registro de decisões de projeto de uma obra no AltoQi Visus Collab a partir das conversas dos apontamentos pelo MCP: o que foi decidido, quando, por quem, em qual apontamento e com o link do viewer no ponto exato. Só leitura. Use quando o usuário pedir \"registro de decisões\", \"log de decisões do projeto\", \"o que já foi decidido na compatibilização\", \"quem aprovou a mudança do furo?\", \"histórico das decisões da obra\", \"ata de decisões do Collab\" ou variações. Para preparar a próxima reunião use collab-pauta-reuniao."
---

# Registro de decisões (Collab)

Olha para trás: o que já foi decidido. Só leitura.

## Como o MCP do Collab se comporta (release 2026-11)

- **Não confie no tamanho de página.** `bcf_list_topics` pode devolver mais itens do que o `page_size` pedido, numa página só. Use apenas `has_next` para saber se há mais, e não estime volume por número de páginas.
- **`creation_date` vem vazio.** Use `modified_date` como "última movimentação" e a data do primeiro comentário (`bcf_list_comments`) como data aproximada de abertura, quando precisar. Diga isso ao usuário: não é a data oficial de criação.
- **Status sem padrão.** O mesmo projeto pode misturar idiomas e conceitos ("Aberto", "New", "Reaberto", "Colisão" usado como status) e ter apontamentos com status vazio. Normalize em quatro grupos (aberto, em andamento, resolvido, sem status), usando os valores de `bcf_get_project_extensions`, e mostre o mapeamento ao usuário.
- **Disciplina costuma vir vazia ou combinada** ("Arquitetura (ARQ),Estrutura (EST)"). Separe por vírgula e conte o apontamento em cada disciplina citada. Se vier vazia, use as etiquetas (`labels`) quando forem siglas de disciplina (ARQ, EST, HID, ELE, PCI); senão, classifique como "sem disciplina".
- **Responsável pode ser várias pessoas**, separadas por vírgula, e a mesma pessoa pode aparecer pelo nome numa obra e pelo e-mail em outra. Separe os nomes e unifique usando `bcf_list_project_users`.
- **Imagens podem não carregar.** `has_snapshot=true` não garante que a imagem exista; `bcf_get_snapshot_image` e `bcf_get_snapshot_data_uri` podem falhar com "Snapshot not available". Nesse caso não insista: use o link do viewer (`viewer_url` ou `bcf_compose_viewer_url`), que abre no ponto exato.
- **Respostas são grandes.** Cada apontamento vem completo. Em obras com centenas de apontamentos, guarde só os campos que a análise usa.


## Etapa 1 — Recorte

Obra (`bcf_list_projects`) e período, se o usuário quiser (ex.: decisões do último mês). Pergunte se entram só apontamentos resolvidos ou todos.

## Etapa 2 — Coletar

`bcf_list_topics` paginando até o fim. Para cada tópico do recorte, `bcf_list_comments` (paginando). Avise o volume se passar de 50 tópicos e proponha filtrar por status ou período.

## Etapa 3 — Extrair decisões

Uma decisão é um comentário que fecha uma questão: aprovação, escolha entre alternativas, definição de solução ou de responsável ("fica mantido", "aprovado", "vamos desviar a tubulação", "a estrutura vai furar a viga"). Para cada decisão registre: data do comentário, autor, apontamento (número e título), a decisão em uma frase fiel ao texto e o link do viewer.

Não invente decisão a partir de comentário ambíguo. Se a conversa terminou sem fechamento, não entra no registro; liste à parte como "discussões sem decisão" (só número e título).

## Etapa 4 — Entregar

Tabela em ordem cronológica. Se o usuário quiser guardar, um documento ou planilha com a mesma tabela.
