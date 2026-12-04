# 07 · Código

[README](../README.md) · [Visão geral](01-visao-geral.md) · [Arquitetura](02-arquitetura.md) · [Usuários](03-usuarios-e-permissoes.md) · [Dados](04-dados.md) · [Modelos](05-modelos-e-ia.md) · [Telas](06-app-telas.md) · **Código** · [Instalação](08-instalacao.md) · [Nova conta](09-nova-conta.md) · [Desenvolvimento](10-desenvolvimento.md) · [Operação](11-operacao.md)

## Pilha

| Camada | Tecnologia |
|---|---|
| Plataforma | Databricks Apps, bundle (`databricks.yml`) |
| Framework | AppKit 0.84 (`@databricks/appkit`, `@databricks/appkit-ui`): plugins `server`, `genie`, `lakebase` |
| Servidor | Node 22+, Express (via AppKit), TypeScript, zod |
| Cliente | React 19, React Router 7, AppKit UI (componentes shadcn), Tailwind, lucide-react, DM Sans |
| SDK | `@databricks/sdk-experimental` (Statement Execution, Serving, SCIM) |
| Build | `tsc`, `tsdown` (servidor), `vite` (cliente) |
| Qualidade | `npm run typecheck`, `npm run lint` (eslint + regras do AppKit) |

## Estrutura

```text
app/desafio-genie/
├── app.yaml                 Modelo neutro; o install.sh gera o real no staging
├── databricks.yml           Bundle: app, recursos (postgres, sql-warehouse, model-*), escopo genie
├── config/missoes.json      Gerado por dados/gerar_dados.py (missões, quizzes, textos, prêmios)
├── server/
│   ├── server.ts            createApp: genie(), lakebase({ pool: { max: 20 } }), server()
│   ├── missoes.ts           Núcleo: DDL, identidade, pontuação, calendário, todas as rotas do programa
│   ├── pitch.ts             Genie Pitch: rubrica, prompts, rotas, DDL das tabelas do pitch
│   ├── modelos.ts           Chamadas aos endpoints (STT, avaliação, telas, voz) com tempo limite
│   ├── usoGenie.ts          Aba Uso do Genie: tabelas de sistema, histórico, filtros, CSV; helper sqlSp
│   └── usoDemo.ts           Pessoas fictícias do modo demonstração (determinístico por empresa)
└── client/src/
    ├── main.tsx, App.tsx    Rotas (createBrowserRouter), página 404, ErrorBoundary
    ├── api.ts               Schemas zod de todas as respostas, getJson, post, postJson, hojeParam
    ├── ProgramaChat.tsx     Chat com o Genie do programa (useGenieChat), registra cada pergunta
    ├── index.css            Tokens do design system
    ├── lib/                 me.tsx (contexto, tours e useTourAuto), jornada.ts (próximo passo, novidades), tours.ts (tours na tela), nav.ts, guides.ts, pitchVoz.ts, badgePng.ts, youtube.ts
    ├── pages/               Uma por rota (Inicio, Missoes, Pitch, Ranking, Comunidade, Aprenda, Sobre, Faq, Embaixadores, Onboarding)
    └── components/          Admin* (abas dos embaixadores, incluindo AdminHoje), ProximoPasso, TourGuiado, AppHeader, BottomNav, MissionGuide, Wizard, Premios, ui.tsx...
```

## Servidor

### Conceitos centrais (`server/missoes.ts`)

| Conceito | Onde | Regra |
|---|---|---|
| Identidade | `userOf(req)` | `x-forwarded-email` ou `x-forwarded-user`; fora de produção, `LOCAL_USER` |
| Embaixador | `isEmbaixador(email)` | `EMBAIXADORES` do `.env` ou tabela `embaixador` (recarregada a cada 10 s) |
| Data | `hoje(req)` e `hojeVale(req)` | `?hoje=` só para embaixadores e só visual; vale ponto apenas com `SIMULACAO_PONTUA=1` |
| Estado da missão | `estado(m, dia)` | bloqueada, aberta, encerrada; modo manual fica "aguardando" até "Abrir agora" |
| Agenda | `carregarAgenda` | Datas de `missao_agenda` aplicadas sobre `CFG.missoes`; `sincronizarUC` atualiza `calendario_missoes` |
| Pontuação | `calcular(kit, dia)` e `calcularC` | Pontos de todos a partir de participantes, missões, ideias, pitch e destaques; cache de 20 s limpo a cada escrita |
| Guardas | middleware em `/api` e `guard` | 401 sem usuário, 503 sem banco pronto, 403 nas rotas de embaixador |
| Erros | `wrap` | 500 com "Erro interno" e log; limpa o cache do placar em escritas |

### Rotas da API

| Método e rota | Quem | O que faz |
|---|---|---|
| `GET /api/me` | todos | Usuário, empresa, marca, regras, missões com estado e status, pontos, posição |
| `POST /api/registro` | todos | Cadastro (nome, área, aceite) |
| `POST /api/pergunta` | todos | Registra uma pergunta respondida pelo Genie; conclui o registro e o passo da missão |
| `POST /api/onboarding` | todos | Marca o tour como visto |
| `POST /api/sair` | todos | Apaga todos os dados da pessoa (`{confirmo: true}`) |
| `POST /api/missao/:codigo/quiz` | todos | Responde o quiz (sem limite de tentativas; a missão só conclui com a resposta certa) |
| `POST /api/missao/:codigo/genie-one` | todos | Declara o passo no Genie One da área |
| `POST /api/missao/:codigo/tarefa` | todos | Declara a tarefa agendada (M2) |
| `POST /api/missao/:codigo/ideia` | todos | Envia a ideia (M5) |
| `GET /api/placar` | todos | Pessoas e áreas |
| `GET /api/conquistas` | todos | Badges com critério e progresso |
| `GET /api/sobre` | todos | Objetivo, regras, prêmios, regulamento, FAQ |
| `GET /api/calendario.ics` | todos | Calendário das missões (com `SEQUENCE` da agenda) |
| `GET /api/comunidade`, `POST /api/comunidade` | todos | Mural e nova publicação (vai para moderação) |
| `POST`/`DELETE /api/comunidade/:id/reacao` | todos | Botão "Útil" |
| `GET /api/aprenda`, `POST`/`DELETE /api/aprenda/:id/visto` | todos | Vídeos e cursos, marcar assistido |
| `GET /api/pitch/config` | todos | Rubrica, janela, modelos disponíveis, textos da banca |
| `POST /api/pitch` | todos | Inicia um pitch (fecha outro aberto) |
| `POST /api/pitch/:id/trecho` | dono | Áudio cru; transcreve e guarda o texto |
| `POST /api/pitch/:id/tela` | dono | Imagem; descreve e descarta |
| `POST /api/pitch/:id/fim`, `/cancelar` | dono | Avalia ou cancela |
| `GET /api/pitch/meus`, `GET /api/pitch/:id` | dono | Histórico e detalhe |
| `POST /api/pitch-voz` | todos | Voz da banca (só frases da banca) |
| `GET /api/admin/participantes`, `/pendentes.csv`, `/ideias`, `/perguntas` | embaixador | Acompanhamento e listas |
| `GET`/`POST /api/admin/moderacao[/:id]` | embaixador | Fila de moderação; aprovar, recusar, destaque |
| `GET`/`POST /api/admin/marca` | embaixador | Logo, cor, recado, canal do Teams |
| `GET`/`POST`/`DELETE /api/admin/embaixadores[/:email]` | embaixador | Equipe |
| `GET /api/admin/aprenda`, `POST .../video`, `DELETE .../video/:id`, `POST .../ocultar` | embaixador | Vídeos |
| `GET /api/admin/pitch`, `POST /api/admin/pitch/:id/anular` | embaixador | Ranking do pitch e anulação |
| `GET`/`POST /api/admin/agenda`, `POST .../:codigo/abrir`, `.../:codigo/encerrar`, `.../restaurar` | embaixador | Calendário |
| `GET /api/admin/perfis-custo` | embaixador | Perfis por intensidade e área, custo de warehouse medido por pessoa e referência de crédito (`?mes=AAAA-MM`) |
| `GET /api/admin/uso-genie`, `/uso-genie.csv` | embaixador | Uso do Genie (`?mes=AAAA-MM`, `?atualizar=1`, `?filtro=convidar\|lembrar\|trazer\|ativos\|todos`) |

O chat com o Genie usa as rotas do plugin `genie()` do AppKit (space `programa`), com a identidade da pessoa.

## Cliente

| Peça | Detalhe |
|---|---|
| Dados | `getJson(url, Schema)` valida a resposta com zod; `post` e `postJson` para escritas; `hojeParam()` repassa `?hoje=` |
| Contexto | `lib/me.tsx` carrega `/api/me` e expõe `me`, `recarregar`, `abrirTour` |
| Navegação | `lib/nav.ts` (ordem da jornada, itens restritos, "Mais" no celular) |
| Guias | `lib/guides.ts`: texto do botão "?" de cada página |
| Admin | Cada aba é um componente `Admin*.tsx` ou `Moderacao`, `Personalizacao`; `pages/Embaixadores.tsx` abre a aba de `?aba=` |
| Estados | Toda tela trata carregando (Skeleton), vazio, erro com "Tentar de novo" (`LoadError`) |

### Design system

Mesmos tokens do Process Discovery (padrão dos apps de campo da Databricks): fundo off-white, cartões brancos com borda fina, DM Sans, azul para ações e links, lava (vermelho Databricks) para o item ativo e destaque. A cor do cliente (`--cliente`) vem da Personalização e é validada com contraste mínimo de 4,5:1.

| Token | Uso |
|---|---|
| `--brand`, `--brand-soft` | Ações, links, números |
| `--lava`, `--lava-soft` | Marca, item ativo, um destaque por tela |
| `--cliente`, `--cliente-soft` | Cor da empresa (missão da vez, pódio) |
| `--ok`, `--warn`, `--bad` e `*-bg` | Estados |
| `.eyebrow`, `.font-display`, `.tnum` | Rótulo em caixa alta, títulos, números tabulares |

## Pacote e scripts

| Arquivo | O que faz |
|---|---|
| `dados/gerar_dados.py` | Lê `dados/<conta>.json` e gera `tabelas.sql` (UC), `missoes.json` (app) e `vocabulario.json` (Genie) |
| `scripts/criar_genie.py` | Cria ou atualiza o Genie do programa (instruções, perguntas e SQL de exemplo) |
| `scripts/run_sql.py` | Executa um arquivo SQL no warehouse, comando a comando |
| `lembretes/criar_alerta.py` | Alerta SQL diário às 9h que só dispara em dia de abertura de missão |
| `install.sh` | Instalação completa ou só do app (`SO_APP=1`), ver [08-instalacao.md](08-instalacao.md) |
| `uninstall.sh` | Remove tudo o que o instalador criou |
