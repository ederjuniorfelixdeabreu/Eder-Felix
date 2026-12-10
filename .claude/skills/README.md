# Skills AltoQi (Visus)

Skills oficiais da AltoQi para os produtos **Visus** (Collab/Arquivos, Cost Management/Orçamento e Workflow/Processos), instaladas a partir do repositório publicado pela AltoQi:

- Origem: https://github.com/AltoQiTec/aq-skills (pastas `skills/arquivos/`, `skills/orçamento/`, `skills/processos/` e 2 de `skills/fluxos-integrados/`)
- Commit de origem: `224b004` (27/11/2026)
- Instalação: cada pacote `.skill` (zip com `<nome>/SKILL.md`) foi extraído sem alteração. `processos-alocacao-de-recursos.md` foi copiado para `alocacao-de-recursos/SKILL.md`, como indica o README de origem.

## Pré-requisitos

Todas dependem do conector MCP do produto, ativo no Claude. Segundo o suporte da AltoQi, os MCPs do Visus Collab/Arquivos, Cost Management e Workflow/Processos estão em fase Beta.
- Configuração do conector: https://suporte.altoqi.com.br/hc/pt-br/integra%C3%A7%C3%A3o-como-configurar-conectores-de-o-mcp-conectados-com-as-solu%C3%A7%C3%B5es-do-altoqi
- Collab: https://suporte.altoqi.com.br/hc/pt-br/integra%C3%A7%C3%A3o-configurando-o-mcp-do-altoqi-visus-para-consulta-de-dados-do-projeto-no-chatgpt-0-0
- Workflow/Processos: https://suporte.altoqi.com.br/hc/pt-br/integra%C3%A7%C3%A3o-configurando-o-mcp-do-altoqi-visus-para-consulta-de-dados-do-projeto-no-chatgpt-0
- Cost Management (Orçamento): https://suporte.altoqi.com.br/hc/pt-br/integra%C3%A7%C3%A3o-configurando-o-mcp-do-altoqi-visus-para-consulta-de-dados-do-projeto-no-chatgpt

## Instaladas (52)

- Collab/Arquivos (8): collab-* e visus-collab-*
- Orçamento / Cost Management (16): orcamento-*, visus-custos-*, visus-painel-financeiro, visus-replanejamento
- Workflow/Processos (26): processos-*, alocacao-de-recursos, to-do-*, tarefas-*, horas-*, etc.
- Fluxos (2): axis-apontamentos-para-tarefas (Collab para Workflow) e axis-cronograma-para-tarefas (Visus para Workflow)

Várias gravam dados no Visus; segundo a AltoQi, pedem prévia e confirmação antes.

## Não instaladas por enquanto

- Builder (18) e Eberick (19): o MCP de ambos é beta, a partir da atualização 2026-08, só para clientes na modalidade Assinatura inscritos no programa beta.
- Fluxos que exigem Builder ou Eberick (6): conciliar-estrutura-orcamento, conciliar-instalacoes-orcamento, erros-para-tarefas, gate-de-emissao, interfaces-estrutura-instalacoes, investigar-apontamento.

O repositório de origem não traz arquivo de licença; uso interno.
