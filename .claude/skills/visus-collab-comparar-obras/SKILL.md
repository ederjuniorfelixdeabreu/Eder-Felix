---
name: visus-collab-comparar-obras
description: Compara várias obras do Visus Collab lado a lado pelo MCP — total de apontamentos, abertos, vencidos, taxa de resolução, distribuição por disciplina e prioridade, apontamentos sem responsável ou sem prazo — para enxergar o portfólio de compatibilização de uma vez. Use quando o usuário pedir "compara as obras no Collab", "qual obra está pior na compatibilização", "ranking de obras por apontamentos", "portfólio do Collab", "visão geral de todas as obras", "qual cliente tem mais pendência" ou variações com MAIS DE UMA obra. Para uma única obra, os comandos nativos do MCP (resumo_executivo_projeto, painel_prazos_criticos, relatorio_por_responsavel) já respondem — não use esta skill.
---

# Comparar obras (Visus Collab)

Visão de portfólio. Só leitura.


## Como o MCP do Collab se comporta (release 2026-11)

- **Não confie no tamanho de página.** `bcf_list_topics` pode devolver mais itens do que o `page_size` pedido, numa página só. Use apenas `has_next` para saber se há mais, e não estime volume por número de páginas.
- **`creation_date` vem vazio.** Use `modified_date` como "última movimentação" e a data do primeiro comentário (`bcf_list_comments`) como data aproximada de abertura, quando precisar. Diga isso ao usuário: não é a data oficial de criação.
- **Status sem padrão.** O mesmo projeto pode misturar idiomas e conceitos ("Aberto", "New", "Reaberto", "Colisão" usado como status) e ter apontamentos com status vazio. Normalize em quatro grupos (aberto, em andamento, resolvido, sem status), usando os valores de `bcf_get_project_extensions`, e mostre o mapeamento ao usuário.
- **Disciplina costuma vir vazia ou combinada** ("Arquitetura (ARQ),Estrutura (EST)"). Separe por vírgula e conte o apontamento em cada disciplina citada. Se vier vazia, use as etiquetas (`labels`) quando forem siglas de disciplina (ARQ, EST, HID, ELE, PCI); senão, classifique como "sem disciplina".
- **Responsável pode ser várias pessoas**, separadas por vírgula, e a mesma pessoa pode aparecer pelo nome numa obra e pelo e-mail em outra. Separe os nomes e unifique usando `bcf_list_project_users`.
- **Imagens podem não carregar.** `has_snapshot=true` não garante que a imagem exista; `bcf_get_snapshot_image` e `bcf_get_snapshot_data_uri` podem falhar com "Snapshot not available". Nesse caso não insista: use o link do viewer (`viewer_url` ou `bcf_compose_viewer_url`), que abre no ponto exato.
- **Respostas são grandes.** Cada apontamento vem completo. Em obras com centenas de apontamentos, guarde só os campos que a análise usa.

## Etapa 1 — Escolher as obras

`bcf_list_projects` (com `search` se o usuário der nome, código ou cliente), paginando até `has_next=false`. Se a lista passar de 15 obras, proponha filtrar por cliente ou código; acima de 30, peça o recorte antes de continuar.

## Etapa 2 — Coletar por obra

Para cada obra:
1. `bcf_get_project_extensions` → nomes reais de status, prioridade e disciplina **daquela obra** (podem variar entre obras).
2. `bcf_list_topics` paginando até o fim.

Normalize os status como descrito acima, obra a obra (os vocabulários mudam entre obras), e mostre ao usuário o mapeamento feito.

## Etapa 3 — Indicadores comparáveis

Por obra:
- Total, abertos, vencidos (prazo < hoje e não resolvido).
- Taxa de resolução = (resolvidos + fechados) ÷ total.
- % de abertos sem responsável; % de abertos sem prazo; % de urgentes/alta prioridade sem responsável.
- Disciplina com mais abertos.
- Dias sem movimentação dos abertos (mediana, a partir de `modified_date`).

Obras com menos de 10 apontamentos: mostre, mas não ranqueie (amostra pequena distorce a taxa). Contas de demonstração ou de treinamento costumam ter obras de teste; se o nome indicar teste, pergunte se devem entrar.

Leia o perfil de cada obra, não só o ranking: duas obras com taxa de resolução parecida podem ter problemas diferentes — uma com a maioria dos abertos sem responsável (falta de dono), outra com a maioria vencida (falta de prazo cumprido). A conclusão deve dizer qual é o problema de cada uma.

## Etapa 4 — Entregar

1. Frase de conclusão (qual obra exige atenção e por quê).
2. Tabela comparativa ordenada por vencidos e depois por taxa de resolução.
3. Disciplina que mais aparece como gargalo no portfólio.
4. Link do viewer de cada obra (`viewer_url`).

Painel → aplique boas práticas de visualização — título que já diz a conclusão, um destaque por gráfico, sem elementos decorativos — e use a identidade visual do escritório do usuário, se ele tiver uma; ou use `generate_ui` do próprio MCP se o usuário quiser o painel dentro da conversa. Para aprofundar uma obra, indique o comando nativo `resumo_executivo_projeto`.
