---
name: axis-apontamentos-para-tarefas
description: "Transforma apontamentos abertos de uma obra no AltoQi Visus Collab em tarefas no Visus Processos (Workflow), cruzando os dois MCPs: cada apontamento vira uma tarefa com responsável, prazo, descrição, último comentário e link do viewer 3D no ponto do problema, sem duplicar (marca cada tarefa com uma etiqueta do apontamento). Na segunda vez, mostra quais apontamentos já resolvidos no Collab ainda têm tarefa aberta. Lê o Collab e GRAVA no Processos, com aprovação. Use quando o usuário pedir \"transforma os apontamentos em tarefas\", \"leva os clashes para o Workflow\", \"cria tarefas dos apontamentos do Collab\", \"distribui as pendências da compatibilização para o time\", \"sincroniza Collab e Workflow\" ou variações."
---

# Apontamentos do Collab → tarefas no Processos

## Regras para skills que cruzam MCPs

- **Cada lado com sua sessão.** Eberick, Builder e Visus (Orçamento) abrem sessões próprias: `projects-list_sessions` lista todas; identifique a de cada programa pelo nome do projeto e confirme com o usuário que são da mesma obra. Collab e Processos não usam sessão.
- **Mesma obra, nomes diferentes.** O nome da obra costuma variar entre os sistemas (código num, nome no outro). Mostre o par encontrado e peça confirmação antes de cruzar dados.
- **MCP não conectado não vira "ok".** Se um dos MCPs da skill não estiver disponível, a parte dele aparece como "não verificado", e a skill segue com o que tiver.
- **O Collab só lê.** Nada é gravado no Collab: quando a skill precisa "devolver" algo para lá, entrega o texto para o usuário colar.
- **Gravação só com aprovação**, e só no MCP que grava nessa skill.


## Como o MCP do Collab se comporta (release 2026-11)

- **Não confie no tamanho de página.** `bcf_list_topics` pode devolver mais itens do que o `page_size` pedido, numa página só. Use apenas `has_next` para saber se há mais, e não estime volume por número de páginas.
- **`creation_date` vem vazio.** Use `modified_date` como "última movimentação" e a data do primeiro comentário (`bcf_list_comments`) como data aproximada de abertura, quando precisar. Diga isso ao usuário: não é a data oficial de criação.
- **Status sem padrão.** O mesmo projeto pode misturar idiomas e conceitos ("Aberto", "New", "Reaberto", "Colisão" usado como status) e ter apontamentos com status vazio. Normalize em quatro grupos (aberto, em andamento, resolvido, sem status), usando os valores de `bcf_get_project_extensions`, e mostre o mapeamento ao usuário.
- **Disciplina costuma vir vazia ou combinada** ("Arquitetura (ARQ),Estrutura (EST)"). Separe por vírgula e conte o apontamento em cada disciplina citada. Se vier vazia, use as etiquetas (`labels`) quando forem siglas de disciplina (ARQ, EST, HID, ELE, PCI); senão, classifique como "sem disciplina".
- **Responsável pode ser várias pessoas**, separadas por vírgula, e a mesma pessoa pode aparecer pelo nome numa obra e pelo e-mail em outra. Separe os nomes e unifique usando `bcf_list_project_users`.
- **Imagens podem não carregar.** `has_snapshot=true` não garante que a imagem exista; `bcf_get_snapshot_image` e `bcf_get_snapshot_data_uri` podem falhar com "Snapshot not available". Nesse caso não insista: use o link do viewer (`viewer_url` ou `bcf_compose_viewer_url`), que abre no ponto exato.
- **Respostas são grandes.** Cada apontamento vem completo. Em obras com centenas de apontamentos, guarde só os campos que a análise usa.


## Como o MCP do Visus Processos (Workflow) se comporta (release 2026-11)

- **Nada é inferido.** IDs vêm sempre de uma busca (`workflow_buildings_search`, `workflow_deliveries_search`, `workflow_users_search`, `workflow_tasks_search`). Nomes, datas e valores que vão ser gravados precisam ter sido ditos pelo usuário ou aprovados por ele na pré-visualização.
- **A busca de tarefas mostra poucos campos.** `workflow_tasks_search` costuma devolver só id, nome, estágio, prazo, responsáveis, empreendimento e entrega, mesmo pedindo outros campos em `fields`. Estimativa, fase, pontos e quantidade de apontamentos vêm em `workflow_get_task`, uma chamada por tarefa: avise o volume antes de abrir dezenas de tarefas.
- **Horas trabalhadas** vêm de `workflow_get_time_entries`, que exige período (`filters.date`). Pergunte o período; nunca assuma um.
- **`workflow_update_task` substitui listas.** `assignee_ids` e `tags` trocam a lista inteira: leia a tarefa antes com `workflow_get_task` e envie a lista completa, com o que deve ficar. A fase não muda por essa ferramenta.
- **Não há exclusão** de tarefa, entrega ou empreendimento pelo MCP.
- **Horas e cronômetros** sempre ficam no nome do usuário autenticado no conector.
- **Criações por template são assíncronas** e voltam com status `creating`. Confira depois com a busca correspondente.
- **Toda gravação** passa por uma tabela de pré-visualização e um "sim" explícito do usuário.


## Etapa 1 — Origem e destino

1. Obra no Collab (`bcf_list_projects`) e filtro: abertos (padrão), por disciplina, responsável, prioridade ou tipo.
2. Empreendimento e entrega no Processos (`workflow_buildings_search`, `workflow_deliveries_search`). Confirme com o usuário que são a mesma obra.
3. Regra de prazo: o prazo do apontamento (`due_date`); se vazio, um padrão que o usuário informar (ex.: 7 dias); nunca invente.

## Etapa 2 — Montar as tarefas

Para cada apontamento:
- **Nome:** `[Collab #<número>] <título>`.
- **Descrição:** descrição do apontamento, resumo do último comentário (`bcf_list_comments`) e o link do viewer (`viewer_url`).
- **Etiqueta de vínculo:** `collab-<código da obra>-<número>`. É ela que evita duplicata e permite sincronizar depois.
- **Responsável:** o Collab traz nomes de exibição e o Processos busca por nome de forma aproximada. Converta com `workflow_users_search`, mas só aceite quando o nome bater por completo; nome que não bater ou bater com várias pessoas fica para o usuário escolher. Nomes genéricos ("Projetista estrutural") também.
- **Prioridade:** mapeie as prioridades do Collab para as da conta só com o mapeamento aprovado pelo usuário.

## Etapa 3 — Evitar duplicata

`workflow_tasks_search` com `tags=[etiqueta de vínculo]` para cada apontamento. Se já existir, marque "já existe" e não crie.

## Etapa 4 — Pré-visualizar e gravar

Tabela: nº do apontamento, nome da tarefa, responsável, prazo, prioridade, situação (nova, já existe, falta dado). Após "sim", `workflow_create_task` uma a uma. No fim: criadas com link, puladas, falhas.

## Modo sincronizar (segunda execução)

1. Liste as tarefas da entrega com etiquetas `collab-<código>-*`.
2. Para cada uma, veja o status do apontamento no Collab.
3. Mostre: apontamento resolvido com tarefa aberta (oferecer mudar o estágio da tarefa para o estágio final da conta, com "sim"), tarefa concluída com apontamento ainda aberto (avisar: o Collab precisa ser atualizado à mão) e apontamentos novos sem tarefa.
