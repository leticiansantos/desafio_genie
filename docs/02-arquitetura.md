# 02 · Arquitetura

[README](../README.md) · [Visão geral](01-visao-geral.md) · **Arquitetura** · [Usuários](03-usuarios-e-permissoes.md) · [Dados](04-dados.md) · [Modelos](05-modelos-e-ia.md) · [Telas](06-app-telas.md) · [Código](07-codigo.md) · [Instalação](08-instalacao.md) · [Nova conta](09-nova-conta.md) · [Desenvolvimento](10-desenvolvimento.md) · [Operação](11-operacao.md)

## Visão de componentes

Tudo roda dentro do workspace Databricks da empresa. Nenhum dado sai dele.

```mermaid
flowchart TB
  subgraph Usuario[Navegador da pessoa]
    UI[React + AppKit UI<br/>client/dist]
  end
  subgraph App[Databricks App: desafio-genie]
    EX[Express AppKit<br/>server/*.ts]
  end
  subgraph WS[Workspace Databricks da empresa]
    GN[Genie do programa<br/>space sobre tabelas sintéticas]
    UC[(Unity Catalog<br/>catalogo.schema sintético)]
    SYS[(Tabelas de sistema<br/>billing.usage, access.audit)]
    WH[SQL warehouse serverless]
    LB[(Lakebase Postgres<br/>schema do app)]
    MS[Model Serving<br/>Sonnet, Haiku, Gemini Flash, Kokoro]
    AL[Alerta SQL diário]
  end
  TEAMS[Canal do Teams]

  UI -- HTTPS, login SSO --> EX
  EX -- Genie API com a identidade da pessoa OBO --> GN
  GN --> WH --> UC
  EX -- service principal --> LB
  EX -- service principal --> WH
  WH --> SYS
  EX -- CAN_QUERY --> MS
  AL --> WH
  AL --> TEAMS
```

| Componente | Papel | Identidade usada |
|---|---|---|
| Databricks App `desafio-genie` | Serve o cliente compilado e a API | Service principal do app (criado pela plataforma) |
| Genie do programa | Responde perguntas sobre o programa e a operação fictícia | **A pessoa** (escopo `genie`, OBO): cada pergunta conta para ela |
| Lakebase | Participantes, missões, pontos, pitches, comunidade, calendário | Service principal (recurso `postgres` do app) |
| Unity Catalog | Tabelas sintéticas lidas pelo Genie; calendário atualizado pelo app | Pessoa (via Genie) e service principal (atualização do calendário) |
| Tabelas de sistema | Uso real do Genie na empresa (aba Uso do Genie) | Service principal (precisa de grant do admin do metastore) |
| SQL warehouse | Executa as consultas do Genie, do calendário e do uso | Recurso `sql-warehouse` do app (CAN_USE) |
| Model Serving | Fala para texto, avaliação, descrição de tela e voz do Genie Pitch | Recursos `model-*` do app (CAN_QUERY) |
| Alerta SQL | Lembrete das 9h no dia de abertura de cada missão | Dono do alerta (quem instalou) |

## Fluxo: uma pergunta ao Genie do programa

A pergunta precisa contar como uso do Genie **da pessoa**, por isso a chamada vai com o token do usuário (OBO), nunca com o service principal.

```mermaid
sequenceDiagram
  participant P as Pessoa (navegador)
  participant A as App (Express)
  participant G as Genie API
  participant L as Lakebase
  P->>A: pergunta no chat (useGenieChat)
  A->>G: start conversation, token da pessoa
  G-->>A: resposta (texto, SQL, resultado)
  A-->>P: mensagem em streaming
  P->>A: POST /api/pergunta (messageId)
  A->>L: evento "pergunta" + registro + missão
  A-->>P: registrouAgora / missão atual
```

## Fluxo: um Genie Pitch avaliado

```mermaid
sequenceDiagram
  participant P as Pessoa
  participant A as App
  participant M as Model Serving
  participant L as Lakebase
  P->>A: POST /api/pitch (modo avaliação)
  A->>L: cria pitch em_andamento (fecha outro aberto)
  A-->>P: abertura da banca (voz)
  loop a cada 60 s de fala
    P->>A: POST /api/pitch/:id/trecho (WAV 16 kHz)
    A->>M: Gemini Flash: fala para texto
    A->>L: guarda só o texto (áudio descartado)
  end
  loop a cada 45 s com a tela
    P->>A: POST /api/pitch/:id/tela (imagem)
    A->>M: Haiku descreve a tela
    A->>L: guarda só a descrição
  end
  P->>A: POST /api/pitch/:id/fim
  A->>M: Sonnet avalia (rubrica, tetos, evidências)
  A->>L: nota, critérios, feedback, pontos
  A-->>P: resultado
```

## Decisões técnicas e por quês

| Decisão | Por quê |
|---|---|
| Genie com a identidade da pessoa (`user_api_scopes: genie`) | O uso precisa contar para quem perguntou e respeitar as permissões dela |
| Modelos chamados pelo SDK (`server/modelos.ts`), não pelo plugin de serving | O plugin de serving do AppKit descarta partes de áudio e imagem |
| Cliente compilado na máquina de quem instala (`sync.include client/dist/**`) | O proxy npm da plataforma não tem todos os pacotes só do cliente |
| Lakebase para o estado do app | Escritas frequentes e transacionais (pontos, pitches, moderação) |
| Tabelas sintéticas no Unity Catalog | O Genie do programa precisa de tabelas; nenhuma informação sensível |
| Cache do placar (20 s) e do uso (15 min) | O ranking e as tabelas de sistema são caros; escritas limpam o cache do placar |
| Datas efetivas na tabela `missao_agenda` aplicadas em memória | Todas as regras (pontos, ics, pitch) passam a usar as datas editadas sem reinício |
| Um pacote para todas as contas | O que muda por empresa fica em `dados/<conta>.json` e `install/<conta>-*.env` |
| `GENIE_USO_WORKSPACES` e `GENIE_USO_DEMO` | No FEVM (conta compartilhada) não se mostra colegas da Databricks; a demo usa pessoas fictícias |

## Limites e escala

- Testado com 50 pessoas simultâneas por 1 minuto (cerca de 2.000 requisições) sem erro.
- Pool de 20 conexões no Lakebase; leituras de cada página em paralelo.
- Pitch: até 5 minutos, trechos de até 3 MB, até 12 telas, até 20 pitches por pessoa por dia.
- Para mais de 300 pessoas no mesmo dia não é preciso mudar nada; se ficar lento em dia de abertura, aumente o tamanho do app (Compute size).
