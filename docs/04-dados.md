# 04 · Dados

[README](../README.md) · [Visão geral](01-visao-geral.md) · [Arquitetura](02-arquitetura.md) · [Usuários](03-usuarios-e-permissoes.md) · **Dados** · [Modelos](05-modelos-e-ia.md) · [Telas](06-app-telas.md) · [Código](07-codigo.md) · [Instalação](08-instalacao.md) · [Nova conta](09-nova-conta.md) · [Desenvolvimento](10-desenvolvimento.md) · [Operação](11-operacao.md)

O app usa três lugares de dados, cada um com um papel:

| Onde | O que guarda | Quem escreve |
|---|---|---|
| Unity Catalog `<CATALOG>.<SCHEMA>` | Tabelas **sintéticas** do programa e da operação fictícia, lidas pelo Genie do programa | `install.sh` (cria e recria); o app atualiza `calendario_missoes` |
| Lakebase `<LAKEBASE_PROJECT>`, schema `<PG_SCHEMA>` | Estado do app: participantes, missões, pontos, pitches, comunidade, calendário | O app (service principal) |
| Tabelas de sistema | Uso real do Genie na empresa | A plataforma; o app só lê |

## Unity Catalog: tabelas sintéticas

Geradas por `dados/gerar_dados.py` a partir de `dados/<conta>.json`. Todas recebem o comentário `SINTÉTICO.` e são recriadas a cada instalação completa (dados reprodutíveis, `seed` no JSON).

### Programa

| Tabela | Colunas | Para quê |
|---|---|---|
| `calendario_missoes` | codigo, titulo, abre, fecha, janela, tema, pontos_missao, pontos_quiz | "Qual a missão desta semana?" (o app mantém as datas em linha com a aba Calendário) |
| `regras_pontuacao` | acao, pontos, observacao | "Quantos pontos vale cada ação?" |
| `programa` | item, valor | Datas que contam, meta, gratuidade, prêmios |
| `dicas_genie` | data, dica | "Qual a dica de hoje?" |
| `areas_programa` | area, meta_participantes | Áreas da empresa e metas |
| `perguntas_exemplo` | area, pergunta | Cardápio de perguntas por área |
| `faq` | pergunta, resposta | Perguntas frequentes (as mesmas da página FAQ) |
| `aprenda` | tipo, titulo, nivel_ou_publico, duracao, resumo, link | Vídeos e cursos da área Aprenda |

### Operação fictícia

Os nomes das tabelas e colunas mudam com o vocabulário da conta (`usina.vocabulario` no JSON). Padrão industrial e dois exemplos:

| Papel | Padrão (siderurgia, cimento, mineração, alumínio) | Rodovias (`dados/setores/rodovias.json`) | Serviços de TI |
|---|---|---|---|
| Produção | `producao_diaria` (data, linha, produto, toneladas, rendimento_pct) | `trafego_diario` (data, praca_pedagio, rodovia, veiculos_mil, disponibilidade_pistas_pct) | `chamados_diarios` (data, fila_atendimento, servico, chamados, sla_cumprido_pct) |
| Desvios | `qualidade_desvios` (data, linha, tipo_desvio, quantidade) | `ocorrencias_rodovia` (data, praca_pedagio, tipo_ocorrencia, quantidade) | `incidentes_ti` (data, fila_atendimento, tipo_incidente, quantidade) |
| Segurança | `seguranca_registros` (data, area, tipo, quantidade) | igual | igual |
| Entregas | `entregas_clientes` (data, cliente, segmento, toneladas, no_prazo) | `servicos_contratados` (data, fornecedor, tipo_servico, valor_mil_reais, concluido_no_prazo) | `entregas_projetos` (data, unidade_cliente, tipo_projeto, horas, no_prazo) |

Período padrão: 01/09/2026 a 30/11/2026. Os gabaritos dos quizzes (por exemplo, "qual linha produziu mais em novembro") são calculados desses mesmos dados e gravados em `config/missoes.json`.

### Genie do programa

Criado ou atualizado por `scripts/criar_genie.py` (título "Assistente do Programa Embaixador · `<empresa>`"):

- **Tabelas:** as do programa e as da operação fictícia.
- **Instruções:** responder em português, para uma pessoa de negócio, sem citar tabelas; dizer que os dados são sintéticos; usar `CURRENT_DATE()` para "hoje"; fórmulas do percentual no prazo e do rendimento médio, conforme o vocabulário.
- **Perguntas de exemplo e SQL de referência:** dias para o Genie Pitch, missão da semana, último dia que conta, dica de hoje.
- Em atualizações o título não é enviado (evita o erro de nome duplicado na pasta).

## Lakebase: schema do app

Criado pelo próprio app ao iniciar (`DDL` em `server/missoes.ts` e `PITCH_DDL` em `server/pitch.ts`, idempotente).

```mermaid
erDiagram
  participante ||--o{ evento : gera
  participante ||--o{ missao_status : cumpre
  participante ||--o| ideia : envia
  participante ||--o{ publicacao : publica
  publicacao ||--o{ reacao : recebe
  participante ||--o{ pitch : apresenta
  pitch ||--o{ pitch_trecho : tem
  participante ||--o{ video_visto : assiste
```

| Tabela | Colunas principais | Para quê |
|---|---|---|
| `participante` | email (PK), nome, area, criado_em, registrado_em | Cadastro; `registrado_em` só com a primeira pergunta respondida |
| `evento` | id, email, tipo, missao, texto, conversation_id, message_id (único), detalhe (jsonb), criado_em | Diário: pergunta, cadastro, acesso (1 por dia), onboarding, agenda, moderação... |
| `missao_status` | (email, missao) PK, pergunta_ok, quiz_resposta, quiz_ok, quiz_tentativas, genie_one, genie_one_texto, tarefa, concluida_em | Progresso de cada pessoa em cada missão |
| `ideia` | email (PK), titulo, problema, pergunta, resultado | Ideia da M5 |
| `publicacao` | id, email, tipo (descoberta, ideia), titulo, texto, pergunta, status (pendente, aprovada, recusada), motivo, destaque_em, moderado_por | Comunidade, com moderação |
| `reacao` | (publicacao_id, email) PK | Botão "Útil" |
| `pitch` | id, email, modo (treino, avaliacao), status (em_andamento, avaliando, avaliado, sem_fala, cancelado, abandonado, anulado, erro), duracao_s, caso, transcricao, telas (jsonb), avaliacao (jsonb), nota, motivo | Genie Pitch |
| `pitch_trecho` | (pitch_id, ordem) PK, texto, segundos | Transcrição em partes (o áudio não é guardado) |
| `missao_agenda` | missao (PK), abre, fecha, modo (auto, manual), aberta_em, aberta_por, atualizado_por, versao | Datas editadas na aba Calendário |
| `embaixador` | email (PK), nome, adicionado_por | Embaixadores incluídos pelo app |
| `config` | chave (PK), valor | Logo, cor de destaque, recado, canal do Teams |
| `video_extra` | id_youtube (PK), titulo, resumo, nivel, adicionado_por | Vídeos incluídos pelos embaixadores |
| `video_visto` | (email, id_youtube) PK | Vídeos marcados como assistidos |
| `hackday` | email (PK), participou, posicao | Legado do formato antigo (não usado) |

Índices: `evento_msg_uq`, `evento_email_ix`, `evento_tipo_ix`, `publicacao_status_ix`, `reacao_email_ix`, `pitch_email_ix`.

Um mesmo projeto Lakebase pode servir várias instalações: cada uma usa o seu `PG_SCHEMA`. Atenção: o `uninstall.sh` apaga o projeto inteiro, então use um projeto compartilhado só se for desinstalar à mão.

## Tabelas de sistema

Lidas pela aba **Uso do Genie** (`server/usoGenie.ts`), com o service principal:

| Tabela | Filtro | Uso |
|---|---|---|
| `system.billing.usage` | `billing_origin_product = 'GENIE'`, `usage_metadata.genie.surface IN ('GENIE_ONE','GENIE_AGENTS')`, `identity_metadata.run_as` com `@`, `usage_quantity > 0`, dias 1 a 28 | Quem está ativo, dias de uso, onde usou (`channel = 'API'` indica app ou API), usuários semanais (15 DBU ou mais numa semana) |
| `system.access.audit` | `action_name` em genieStartConversationMessage, genieCreateConversationMessage, createConversationMessage, regenerateConversationMessage, createGenieChatResponse; `response.status_code = 200` | Número de perguntas por pessoa no mês |
| `system.query.history` | Consultas do Genie (`query_source.genie_space_id` ou `client_application` Genie) por `executed_by`, com `total_duration_ms` e o warehouse | Custo por pessoa na aba Perfis e custo |
| `system.billing.list_prices` | Preço de lista do SKU do warehouse no período | Custo do warehouse em US$ |

- O uso gratuito do Genie aparece em `system.billing.usage` a partir de 20/07/2026; o histórico da aba começa em setembro.
- `GENIE_USO_WORKSPACES` limita a leitura a alguns workspaces (obrigatório no FEVM, que é compartilhado).
- A métrica do app exige pelo menos uma pergunta; o número oficial da Databricks conta também quem só abriu o Genie One, então pode ser um pouco maior.
