---
name: collab-qualidade-apontamentos
description: "Audita a qualidade dos próprios apontamentos (tópicos BCF) de uma obra no AltoQi Visus Collab pelo MCP: sem responsável, sem prazo, sem status, sem tipo, sem descrição ou com descrição vaga, sem imagem, parados há muito tempo e prováveis duplicados, com a lista do que corrigir. Só leitura (o MCP do Collab não grava). Use quando o usuário pedir \"os apontamentos estão bem feitos?\", \"qualidade dos apontamentos\", \"apontamentos sem responsável ou sem prazo\", \"tem apontamento duplicado?\", \"higiene do Collab\", \"padroniza os apontamentos da obra\" ou variações. Para contagens e prazos use os comandos nativos do Collab; para várias obras use collab-comparar-obras."
---

# Qualidade dos apontamentos (Collab)

Avalia se os apontamentos estão em condição de serem resolvidos e cobrados. Só leitura.

## Como o MCP do Collab se comporta (release 2026-11)

- **Não confie no tamanho de página.** `bcf_list_topics` pode devolver mais itens do que o `page_size` pedido, numa página só. Use apenas `has_next` para saber se há mais, e não estime volume por número de páginas.
- **`creation_date` vem vazio.** Use `modified_date` como "última movimentação" e a data do primeiro comentário (`bcf_list_comments`) como data aproximada de abertura, quando precisar. Diga isso ao usuário: não é a data oficial de criação.
- **Status sem padrão.** O mesmo projeto pode misturar idiomas e conceitos ("Aberto", "New", "Reaberto", "Colisão" usado como status) e ter apontamentos com status vazio. Normalize em quatro grupos (aberto, em andamento, resolvido, sem status), usando os valores de `bcf_get_project_extensions`, e mostre o mapeamento ao usuário.
- **Disciplina costuma vir vazia ou combinada** ("Arquitetura (ARQ),Estrutura (EST)"). Separe por vírgula e conte o apontamento em cada disciplina citada. Se vier vazia, use as etiquetas (`labels`) quando forem siglas de disciplina (ARQ, EST, HID, ELE, PCI); senão, classifique como "sem disciplina".
- **Responsável pode ser várias pessoas**, separadas por vírgula, e a mesma pessoa pode aparecer pelo nome numa obra e pelo e-mail em outra. Separe os nomes e unifique usando `bcf_list_project_users`.
- **Imagens podem não carregar.** `has_snapshot=true` não garante que a imagem exista; `bcf_get_snapshot_image` e `bcf_get_snapshot_data_uri` podem falhar com "Snapshot not available". Nesse caso não insista: use o link do viewer (`viewer_url` ou `bcf_compose_viewer_url`), que abre no ponto exato.
- **Respostas são grandes.** Cada apontamento vem completo. Em obras com centenas de apontamentos, guarde só os campos que a análise usa.


## Etapa 1 — Obra e regras

`bcf_list_projects` (com `search`) para achar a obra. `bcf_get_project_extensions` → status, tipos, prioridades e etiquetas configurados. Pergunte se o usuário quer um critério de "parado" diferente do padrão (60 dias sem movimentação).

## Etapa 2 — Coletar

`bcf_list_topics` paginando até `has_next=false`. Para "sem imagem", `bcf_list_viewpoints` só nos tópicos abertos (avise o volume).

## Etapa 3 — Verificar cada tópico aberto

| Problema | Regra |
|---|---|
| Sem responsável | `assigned_to` vazio |
| Sem prazo | `due_date` vazio |
| Sem status ou sem tipo | campo vazio |
| Descrição vaga | vazia, igual ao título ou com menos de 20 caracteres |
| Sem imagem | nenhum viewpoint |
| Parado | `modified_date` mais antigo que o critério |
| Status fora do configurado | valor que não está nas extensões do projeto |
| Provável duplicado | títulos muito parecidos (mesmas palavras principais) e mesma disciplina ou responsável |

Duplicado é só suspeita: mostre os pares lado a lado com o link do viewer de cada um.

## Etapa 4 — Entregar

1. Nota geral: % dos tópicos abertos sem nenhum problema.
2. Tabela por problema: quantidade e exemplos.
3. Lista por tópico (número, título, problemas, link do viewer), ordenada pelo número de problemas.

Como o MCP não grava, as correções são feitas no Collab: ofereça um texto de orientação para a equipe sobre como abrir apontamentos completos.
