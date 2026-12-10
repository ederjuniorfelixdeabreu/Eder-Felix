---
name: visus-collab-pendencias-por-projetista
description: Lista todas as pendências de um projetista, empresa projetista ou disciplina ATRAVÉS DE TODAS as obras do Visus Collab pelo MCP — apontamentos abertos atribuídos a ele, vencidos, sem resposta, com o link do viewer de cada um — e pode gerar a mensagem de cobrança pronta. Use quando o usuário pedir "o que o projetista de hidráulica está devendo em todas as obras", "pendências da Bruna no Collab", "apontamentos do escritório X", "o que falta a disciplina elétrica resolver", "cobrança de apontamentos por projetista" ou variações centradas em uma pessoa/disciplina em várias obras. Dentro de uma obra só, o comando nativo relatorio_por_responsavel já resolve.
---

# Pendências por projetista (Visus Collab, todas as obras)

Visão "por pessoa" que atravessa obras. Só leitura — a mensagem de cobrança é entregue como rascunho, nunca enviada.


## Como o MCP do Collab se comporta (release 2026-11)

- **Não confie no tamanho de página.** `bcf_list_topics` pode devolver mais itens do que o `page_size` pedido, numa página só. Use apenas `has_next` para saber se há mais, e não estime volume por número de páginas.
- **`creation_date` vem vazio.** Use `modified_date` como "última movimentação" e a data do primeiro comentário (`bcf_list_comments`) como data aproximada de abertura, quando precisar. Diga isso ao usuário: não é a data oficial de criação.
- **Status sem padrão.** O mesmo projeto pode misturar idiomas e conceitos ("Aberto", "New", "Reaberto", "Colisão" usado como status) e ter apontamentos com status vazio. Normalize em quatro grupos (aberto, em andamento, resolvido, sem status), usando os valores de `bcf_get_project_extensions`, e mostre o mapeamento ao usuário.
- **Disciplina costuma vir vazia ou combinada** ("Arquitetura (ARQ),Estrutura (EST)"). Separe por vírgula e conte o apontamento em cada disciplina citada. Se vier vazia, use as etiquetas (`labels`) quando forem siglas de disciplina (ARQ, EST, HID, ELE, PCI); senão, classifique como "sem disciplina".
- **Responsável pode ser várias pessoas**, separadas por vírgula, e a mesma pessoa pode aparecer pelo nome numa obra e pelo e-mail em outra. Separe os nomes e unifique usando `bcf_list_project_users`.
- **Imagens podem não carregar.** `has_snapshot=true` não garante que a imagem exista; `bcf_get_snapshot_image` e `bcf_get_snapshot_data_uri` podem falhar com "Snapshot not available". Nesse caso não insista: use o link do viewer (`viewer_url` ou `bcf_compose_viewer_url`), que abre no ponto exato.
- **Respostas são grandes.** Cada apontamento vem completo. Em obras com centenas de apontamentos, guarde só os campos que a análise usa.

## Etapa 1 — Quem

O usuário informa nome, e-mail ou disciplina. Para cada obra acessível (`bcf_list_projects`, paginando), use `bcf_list_project_users` para achar o e-mail correspondente; nome parcial que case com mais de uma pessoa → pergunte. Para disciplina, use os valores de `x_discipline` de `bcf_get_project_extensions`.

Se forem muitas obras (acima de 30), pergunte se pode limitar a obras ativas, a um cliente ou às obras em que a pessoa aparece na lista de usuários (filtro que evita consultas inúteis).

## Etapa 2 — Coletar

Em cada obra onde a pessoa tem acesso: `bcf_list_topics(assigned_to=<nome exato>, status=<cada status aberto>)` seguindo `has_next`. O filtro compara o texto exato do responsável; como um apontamento pode ter várias pessoas no mesmo campo, e a pessoa pode estar cadastrada por nome ou por e-mail, confira também listando os abertos sem filtro de responsável e procurando o nome e o e-mail dentro do campo `assigned_to`. Para disciplina, liste os abertos e filtre por `x_discipline`.

Para os vencidos e os de alta prioridade, `bcf_list_comments` para saber se a última manifestação foi do projetista ou de outra pessoa (indica se a bola está com ele). Comentários trazem autor e data. É comum só quem abriu o apontamento comentar ("já ajustou?", "ainda não recebemos"): isso é sinal claro de cobrança sem resposta.

## Etapa 3 — Organizar

Por obra:
- Abertos, vencidos (com dias de atraso), sem prazo.
- "Aguardando o projetista": último comentário não é dele, ou não há comentário.
- Top itens: vencidos de alta prioridade primeiro, com título, prazo e `viewer_url`.

Resumo geral: total de pendências, obras envolvidas, vencido mais antigo.

## Etapa 4 — Entregar

Tabela no chat ou documento, conforme o volume. Se o usuário pedir cobrança, redija um e-mail ou mensagem por projetista com a lista objetiva (obra, apontamento, prazo, link), tom cordial e direto, para o usuário revisar e enviar. Não envie nada.
