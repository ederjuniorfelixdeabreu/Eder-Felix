---
name: collab-inventario-modelos
description: "Lista os modelos IFC de uma obra no AltoQi Visus Collab pelo MCP, organizados por disciplina e revisão a partir do nome dos arquivos, aponta disciplinas esperadas sem modelo e revisões possivelmente desatualizadas, e entrega o link do viewer de cada modelo e do federado. Só leitura. Use quando o usuário pedir \"quais modelos estão no Collab?\", \"tem modelo de hidráulica na obra?\", \"qual revisão do estrutural está carregada?\", \"falta alguma disciplina no federado?\", \"inventário de IFCs\", \"abre o modelo de elétrica\" ou variações."
---

# Inventário de modelos (Collab)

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

O MCP devolve de cada modelo só o identificador, o nome do arquivo e o link do viewer: não há data de envio, autor, versão nem disciplina como campo. Disciplina e revisão são lidas do nome do arquivo (ex.: `AQI-EST-Estrutural-R01.ifc` → disciplina EST, revisão R01). Quando o nome não seguir um padrão, a disciplina fica "não identificada". Os apontamentos também não indicam a qual modelo se referem.

## Etapa 1 — Coletar

Obra (`bcf_list_projects`), `bcf_get_project` (link do federado) e `bcf_list_related_documents` paginando.

## Etapa 2 — Organizar

1. Leia do nome de cada arquivo: sigla ou palavra da disciplina e marcador de revisão (R01, Rev02, _v3, datas).
2. Se houver mais de um arquivo da mesma disciplina, ordene pela revisão e marque os anteriores como "possivelmente substituídos". Não afirme que estão desatualizados: pode haver modelos parciais (por bloco ou pavimento).
3. Pergunte quais disciplinas o usuário espera na obra (ou use o padrão: ARQ, EST, HID, SAN, ELE, PCI) e liste as que não têm modelo.

## Etapa 3 — Entregar

Tabela: disciplina, arquivo, revisão lida, situação, link do viewer. Abaixo: disciplinas sem modelo e o link do federado (`bcf_compose_viewer_url` com `view_mode="federated"`). Se o usuário pedir para abrir uma combinação de modelos, monte o link com `view_mode="model"` e os identificadores escolhidos.
