---
name: collab-tempo-de-resposta
description: "Mede a velocidade de resposta e de resolução dos apontamentos de uma obra no AltoQi Visus Collab pelo MCP: tempo até a primeira resposta, tempo até a resolução e apontamentos que nunca tiveram resposta, por disciplina e por responsável. Só leitura. Use quando o usuário pedir \"tempo de resposta dos projetistas\", \"quem demora mais para responder no Collab?\", \"SLA dos apontamentos\", \"quanto tempo leva para resolver um apontamento?\", \"apontamentos sem resposta\", \"velocidade de resolução por disciplina\" ou variações. Para VOLUME por responsável use o comando nativo relatorio_por_responsavel; para pendências de uma pessoa em várias obras use collab-pendencias-por-projetista."
---

# Tempo de resposta e de resolução (Collab)

Mede velocidade, não volume. Só leitura.

## Como o MCP do Collab se comporta (release 2026-11)

- **Não confie no tamanho de página.** `bcf_list_topics` pode devolver mais itens do que o `page_size` pedido, numa página só. Use apenas `has_next` para saber se há mais, e não estime volume por número de páginas.
- **`creation_date` vem vazio.** Use `modified_date` como "última movimentação" e a data do primeiro comentário (`bcf_list_comments`) como data aproximada de abertura, quando precisar. Diga isso ao usuário: não é a data oficial de criação.
- **Status sem padrão.** O mesmo projeto pode misturar idiomas e conceitos ("Aberto", "New", "Reaberto", "Colisão" usado como status) e ter apontamentos com status vazio. Normalize em quatro grupos (aberto, em andamento, resolvido, sem status), usando os valores de `bcf_get_project_extensions`, e mostre o mapeamento ao usuário.
- **Disciplina costuma vir vazia ou combinada** ("Arquitetura (ARQ),Estrutura (EST)"). Separe por vírgula e conte o apontamento em cada disciplina citada. Se vier vazia, use as etiquetas (`labels`) quando forem siglas de disciplina (ARQ, EST, HID, ELE, PCI); senão, classifique como "sem disciplina".
- **Responsável pode ser várias pessoas**, separadas por vírgula, e a mesma pessoa pode aparecer pelo nome numa obra e pelo e-mail em outra. Separe os nomes e unifique usando `bcf_list_project_users`.
- **Imagens podem não carregar.** `has_snapshot=true` não garante que a imagem exista; `bcf_get_snapshot_image` e `bcf_get_snapshot_data_uri` podem falhar com "Snapshot not available". Nesse caso não insista: use o link do viewer (`viewer_url` ou `bcf_compose_viewer_url`), que abre no ponto exato.
- **Respostas são grandes.** Cada apontamento vem completo. Em obras com centenas de apontamentos, guarde só os campos que a análise usa.


## Limite das datas (diga ao usuário)

O Collab não devolve a data de criação do apontamento. Esta skill usa:
- **Abertura:** data do primeiro comentário do tópico.
- **Primeira resposta:** primeiro comentário de um autor diferente de quem abriu.
- **Resolução:** `modified_date` dos tópicos com status resolvido (é a última movimentação, que pode ser posterior à resolução).

Os tempos são aproximados. Tópico sem comentário fica fora do cálculo e é contado à parte.

## Etapa 1 — Recorte

Obra e período. Com mais de 80 tópicos no recorte, proponha filtrar (período, status ou disciplina), porque cada tópico exige uma chamada de comentários.

## Etapa 2 — Coletar

`bcf_get_project_extensions` (status resolvidos), `bcf_list_topics` paginando, `bcf_list_comments` por tópico.

## Etapa 3 — Calcular

Por tópico: dias até a primeira resposta e dias até a resolução. Agregue por disciplina e por responsável: mediana (não a média, que distorce com poucos casos extremos), maior tempo e quantidade de tópicos. Liste os abertos sem nenhuma resposta, com dias desde a abertura.

## Etapa 4 — Entregar

Tabela por responsável e por disciplina, ordenada pela mediana de primeira resposta. Destaque quem tem tópicos sem resposta há mais de 15 dias. Use os nomes como aparecem no Collab; não faça juízo sobre pessoas, mostre os números.
