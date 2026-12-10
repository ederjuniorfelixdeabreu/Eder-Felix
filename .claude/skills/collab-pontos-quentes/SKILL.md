---
name: collab-pontos-quentes
description: "Mostra onde os problemas de compatibilização se concentram numa obra do AltoQi Visus Collab pelo MCP: agrupa os apontamentos por tipo, por par de disciplinas envolvidas e por local (pavimento, ambiente ou elemento citado), usando os campos do Collab e, quando vazios, o texto dos apontamentos e a altura da câmera do viewpoint. Só leitura. Use quando o usuário pedir \"onde estão os conflitos?\", \"pontos quentes da obra\", \"qual pavimento tem mais clash?\", \"quais disciplinas mais conflitam?\", \"concentração de apontamentos\", \"mapa de calor da compatibilização\" ou variações. Para a qualidade dos apontamentos use collab-qualidade-apontamentos."
---

# Pontos quentes da compatibilização (Collab)

Só leitura.

## Como o MCP do Collab se comporta (release 2026-11)

- **Não confie no tamanho de página.** `bcf_list_topics` pode devolver mais itens do que o `page_size` pedido, numa página só. Use apenas `has_next` para saber se há mais, e não estime volume por número de páginas.
- **`creation_date` vem vazio.** Use `modified_date` como "última movimentação" e a data do primeiro comentário (`bcf_list_comments`) como data aproximada de abertura, quando precisar. Diga isso ao usuário: não é a data oficial de criação.
- **Status sem padrão.** O mesmo projeto pode misturar idiomas e conceitos ("Aberto", "New", "Reaberto", "Colisão" usado como status) e ter apontamentos com status vazio. Normalize em quatro grupos (aberto, em andamento, resolvido, sem status), usando os valores de `bcf_get_project_extensions`, e mostre o mapeamento ao usuário.
- **Disciplina costuma vir vazia ou combinada** ("Arquitetura (ARQ),Estrutura (EST)"). Separe por vírgula e conte o apontamento em cada disciplina citada. Se vier vazia, use as etiquetas (`labels`) quando forem siglas de disciplina (ARQ, EST, HID, ELE, PCI); senão, classifique como "sem disciplina".
- **Responsável pode ser várias pessoas**, separadas por vírgula, e a mesma pessoa pode aparecer pelo nome numa obra e pelo e-mail em outra. Separe os nomes e unifique usando `bcf_list_project_users`.
- **Imagens podem não carregar.** `has_snapshot=true` não garante que a imagem exista; `bcf_get_snapshot_image` e `bcf_get_snapshot_data_uri` podem falhar com "Snapshot not available". Nesse caso não insista: use o link do viewer (`viewer_url` ou `bcf_compose_viewer_url`), que abre no ponto exato.
- **Respostas são grandes.** Cada apontamento vem completo. Em obras com centenas de apontamentos, guarde só os campos que a análise usa.


## Limite dos dados (diga ao usuário)

Os campos `location` e `discipline` costumam vir vazios. Quando vierem, use-os. Quando não, esta skill infere:
- **Disciplinas:** siglas e palavras no título, na descrição, nas etiquetas e no primeiro comentário (EST, ARQ, HID, ELE, PCI, "viga", "eletroduto", "tubulação").
- **Local:** nomes de pavimento ou ambiente citados no texto; se não houver, faixa de altura pela coordenada z da câmera do viewpoint (aproximação de pavimento, não posição do elemento).
Toda classificação inferida é marcada como tal no resultado.

## Etapa 1 — Coletar

Obra (`bcf_list_projects`), `bcf_get_project_extensions`, `bcf_list_topics` paginando. Pergunte se entram só os abertos (padrão) ou todos. Para inferir local pela câmera, `bcf_list_viewpoints` e `bcf_get_viewpoint` nos tópicos sem local no texto (avise o volume).

## Etapa 2 — Classificar

Para cada tópico: tipo, par de disciplinas (ordem alfabética, ex.: EST × HID), local e a origem de cada classificação (campo do Collab ou inferido).

Para a faixa de altura, agrupe as coordenadas z das câmeras em faixas e peça ao usuário o pé-direito típico para nomear as faixas como pavimentos; sem isso, mostre as faixas em metros.

## Etapa 3 — Entregar

1. Matriz disciplina × disciplina com a contagem.
2. Ranking de locais.
3. Os cinco cruzamentos mais frequentes (par de disciplinas + local), com três exemplos de cada e o link do viewer.
4. Percentual de tópicos classificados por inferência.
