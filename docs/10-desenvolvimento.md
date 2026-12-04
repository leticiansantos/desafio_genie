# 10 · Desenvolvimento

[README](../README.md) · [Visão geral](01-visao-geral.md) · [Arquitetura](02-arquitetura.md) · [Usuários](03-usuarios-e-permissoes.md) · [Dados](04-dados.md) · [Modelos](05-modelos-e-ia.md) · [Telas](06-app-telas.md) · [Código](07-codigo.md) · [Instalação](08-instalacao.md) · [Nova conta](09-nova-conta.md) · **Desenvolvimento** · [Operação](11-operacao.md)

## Preparar o ambiente

```bash
git clone git@github.com:leticiansantos/desafio_genie.git
cd desafio-genie/app/desafio-genie
npm ci
databricks auth login --host https://<workspace-de-teste> --profile <perfil>
cp .env.example .env
```

Preencha o `.env` com um ambiente de **teste** (o FEVM `<perfil-de-teste>`, por exemplo). Nunca aponte o desenvolvimento para o Lakebase de um cliente.

| Variável | Para quê |
|---|---|
| `DATABRICKS_HOST`, `DATABRICKS_CONFIG_PROFILE` | Workspace e perfil do CLI usados pelo SDK |
| `DATABRICKS_GENIE_SPACE_ID` | Genie do programa de uma instalação de teste |
| `LAKEBASE_ENDPOINT`, `PGHOST`, `PGPORT`, `PGDATABASE`, `PGSSLMODE` | Lakebase de teste |
| `PG_SCHEMA` | Use um schema só seu, por exemplo `missoes_dev` (o app cria as tabelas) |
| `EMBAIXADORES`, `LOCAL_USER` | Quem é você localmente e se é embaixador |
| `DATABRICKS_WAREHOUSE_ID`, `UC_SCHEMA` | Calendário no UC e aba Uso do Genie |
| `DATABRICKS_SERVING_ENDPOINT_NAME`, `_FAST`, `_STT`, `_TTS` | Modelos do Genie Pitch |
| `GENIE_USO_WORKSPACES`, `GENIE_USO_DEMO`, `SIMULACAO_PONTUA` | Como nas instalações de teste |

## Rodar

```bash
npm run dev                                   # http://localhost:8000
APPKIT_DEV_OBO=false LOCAL_USER=outra.pessoa@empresa.exemplo DATABRICKS_APP_PORT=8002 npm run dev
```

- `APPKIT_DEV_OBO=false` faz o Genie usar as suas credenciais locais.
- Para simular outro usuário numa chamada: cabeçalho `x-forwarded-email` (fora de produção o servidor aceita).
- Para ver o app numa data: `?hoje=2026-12-16` na URL (só embaixadores).
- O `tsx watch` reinicia o servidor a cada edição. Se você passou variáveis na linha de comando, reinicie de verdade (`pkill -f "app/desafio-genie"`) antes de testar de novo: um processo antigo pode continuar na porta.

### Exemplos de chamadas

```bash
E='x-forwarded-email: ana.souza@empresa.exemplo'; J='content-type: application/json'
curl -s -H "$E" -H "$J" -X POST localhost:8002/api/registro -d '{"nome":"Ana Souza","area":"Qualidade","consentimento":true}'
curl -s -H "$E" -H "$J" -X POST "localhost:8002/api/pergunta?hoje=2026-12-09" -d '{"pergunta":"Qual a missão desta semana?","messageId":"teste-1"}'
curl -s -H "$E" "localhost:8002/api/me?hoje=2026-12-09" | python3 -m json.tool | head
curl -s -H "$E" "localhost:8002/api/admin/uso-genie?mes=2026-12"
```

## Qualidade

```bash
npm run typecheck    # tsc do servidor e do cliente
npm run lint         # eslint + regras do AppKit
```

Antes de publicar: typecheck e lint limpos, teste da tela alterada no navegador e, se mexeu em regra de pontos ou calendário, teste com dois usuários (um participante comum recebe 403 nas rotas de embaixador).

### Teste de carga (opcional)

Um script Node com `fetch` que simula N pessoas: registro, uma pergunta e um minuto navegando por `/api/me`, `/api/placar`, `/api/comunidade`, `/api/conquistas`, `/api/sobre` e `/api/aprenda`. Referência: 50 pessoas, 0 erros, cerca de 30 req/s a partir de uma máquina local (o app publicado fica na mesma região do Lakebase e responde mais rápido).

## Publicar

```bash
./deploy.sh                                          # demo da Planos (só o app)
SO_APP=1 ./install.sh install/<conta>-fevm.env --yes  # outra demo, só o app
./install.sh install/<conta>-fevm.env --yes           # completa (dados e Genie também)
```

Logs do app publicado:

```bash
databricks apps logs desafio-genie --profile <perfil-de-teste> --tail-lines 50
```

## Convenções

| Tema | Regra |
|---|---|
| Idioma | Interface e documentação em português; código, nomes e comentários técnicos em inglês |
| Textos | Sem travessões; frases curtas; números com unidade |
| Validação | Toda entrada no servidor passa por zod; toda resposta no cliente também |
| Segurança | Embaixador conferido no servidor (`guard`); CSV com proteção de fórmula; SQL sempre parametrizado |
| Estados de tela | Carregando, vazio, erro com "Tentar de novo" |
| Commits | Mensagem em inglês descrevendo o porquê; terminar com `Co-authored-by: Isaac <no-reply@databricks.com>` |

## Armadilhas conhecidas

| Situação | O que fazer |
|---|---|
| O plugin de serving do AppKit descarta áudio e imagem | Chamar o endpoint pelo SDK (`server/modelos.ts`) |
| Endpoints Claude recusam `temperature` | Não enviar o parâmetro |
| Kokoro desligado leva mais de 20 s para acordar | O navegador fala enquanto isso; tente de novo |
| Atualizar o Genie com o título falha se houver outro space com o mesmo título na pasta | O `criar_genie.py` não envia o título no update |
| Lakebase apagado fica 7 dias na lixeira com o mesmo nome | `databricks postgres undelete-project` ou outro `LAKEBASE_PROJECT` |
| O FEVM é uma conta compartilhada | Sempre `GENIE_USO_WORKSPACES` nas demos; nunca mostrar colegas |
| Lint "setState dentro de efeito" | Separar a busca (sem setState síncrono) do handler que liga o "carregando" |
| Transcrição troca "Genie" por "GenAI" | Vocabulário no prompt do STT e instrução à banca para não punir |

Histórico completo de fases, decisões e lições: [tasks/todo.md](../tasks/todo.md).
