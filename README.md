# Desafio Genie

App do **Programa Embaixador Genie**: um programa de adoção em que embaixadores de uma empresa cliente levam o Genie (perguntas em português aos dados, dentro do Databricks) para o dia a dia das áreas de negócio. O app é a casa do programa: registro com uma pergunta ao Genie, missões semanais com quiz, ranking, comunidade, vídeos, o **Genie Pitch** (pitch de 5 minutos avaliado por uma banca de IA) e uma área completa para os embaixadores acompanharem quem já usa o Genie e quem falta convidar.

> Repositório base, sem dados de clientes. Cada cliente recebe um kit gerado daqui: `dados/<conta>.json` + `install/<conta>-cliente.env` e `scripts/empacotar.sh --conta <conta>` (ver [docs/09-nova-conta.md](docs/09-nova-conta.md)).


## Em 30 segundos

| | |
|---|---|
| **Para quem** | Participantes (pessoas de negócio da empresa) e embaixadores (quem conduz o programa) |
| **Meta do programa** | 300 ou mais usuários ativos de Genie em dezembro de 2026 e em janeiro de 2027; mínimo de 200 em cada mês |
| **Onde roda** | Databricks App (AppKit: React + Express) no workspace do próprio cliente |
| **Dados** | Lakebase (Postgres) para o app; Unity Catalog para as tabelas sintéticas e o Genie do programa; tabelas de sistema para medir o uso do Genie |
| **Idiomas** | Português, inglês e espanhol para os participantes, com troca no globo do topo |
| **Perguntar bem** | Dicas e nota de cada pergunta no chat, e o custo estimado de warehouse logo depois da resposta (Minhas perguntas e aba Perfis e custo) |
| **IA** | Genie com a identidade de cada pessoa; Claude Sonnet e Haiku, Gemini Flash (fala) e Kokoro (voz) para o Genie Pitch |
| **Instalação** | Pelo próprio workspace: Git folder (Deploy do bundle e job `instalar`) ou zip importado e notebook **Instalar** |
| **Kits por cliente** | `scripts/empacotar.sh --conta <conta>` a partir de `dados/<conta>.json` (exemplo: `dados/exemplo.json`) |

## Telas principais

| Missões | Genie Pitch | Área dos embaixadores (Uso do Genie) |
|---|---|---|

O tour completo, tela por tela, está em [docs/06-app-telas.md](docs/06-app-telas.md).

## Início rápido

### Instalar numa empresa (pacote e wizard, recomendado)

```bash
scripts/empacotar.sh 1.0                      # gera dist/desafio-genie-1.0.zip, sem dado de cliente
# no ambiente de quem instala:
unzip desafio-genie-1.0.zip && cd desafio-genie-1.0
databricks auth login --host https://<workspace> --profile <perfil>
./instalar.sh                                 # perguntas, modelos detectados, cerca de 8 minutos
```

Depois, o primeiro embaixador abre o app e conclui o **wizard de configuração**, em cerca de 10 minutos:
1. empresa, logo e cor;
2. setor dos dados de treino;
3. áreas;
4. embaixadores;
5. modelos e acessos;
6. concluir.

Enquanto isso, os participantes veem uma página de preparação.

### Instalar com um arquivo de empresa (demos e caminho antigo)

```bash
cp install/exemplo-cliente.env install/<empresa>.env   # preencher, com EMPRESA_JSON
./install.sh install/<empresa>.env
```

Para o SA que vai replicar numa conta: [docs/13-guia-do-sa.md](docs/13-guia-do-sa.md). Wizard e operação dos embaixadores, com prints: [docs/12-guia-do-embaixador.md](docs/12-guia-do-embaixador.md). Passo a passo, pré-requisitos e conferência: [docs/08-instalacao.md](docs/08-instalacao.md). Roteiro curto para o cliente: [INSTALL.md](INSTALL.md).

### Desenvolver

```bash
cd app/desafio-genie
npm ci
cp .env.example .env          # apontar para um Lakebase e um Genie de teste
npm run dev                   # http://localhost:8000
npm run typecheck && npm run lint
```

Detalhes, variáveis e armadilhas: [docs/10-desenvolvimento.md](docs/10-desenvolvimento.md).

## Documentação

| # | Documento | O que tem |
|---|---|---|
| 01 | [Visão geral](docs/01-visao-geral.md) | O programa, metas, regra de usuário ativo, missões, Genie Pitch, prêmios, glossário |
| 02 | [Arquitetura](docs/02-arquitetura.md) | Componentes, diagramas, fluxos de pergunta e de pitch, decisões técnicas |
| 03 | [Usuários e permissões](docs/03-usuarios-e-permissoes.md) | Papéis, matriz de acesso, escopos, grants, privacidade |
| 04 | [Dados](docs/04-dados.md) | Unity Catalog, Genie do programa, Lakebase (todas as tabelas), tabelas de sistema |
| 05 | [Modelos e IA](docs/05-modelos-e-ia.md) | Endpoints, banca do pitch, rubrica, voz, contas sem Gemini |
| 06 | [Telas do app](docs/06-app-telas.md) | Tour visual de cada página e de cada aba dos embaixadores |
| 07 | [Código](docs/07-codigo.md) | Estrutura, servidor, rotas da API, cliente, design system, regras de negócio |
| 08 | [Instalação](docs/08-instalacao.md) | Pré-requisitos, `.env` campo a campo, o que o install.sh faz, desinstalar |
| 09 | [Nova conta](docs/09-nova-conta.md) | Como preparar uma empresa nova: arquivo da empresa, operação fictícia, envs |
| 10 | [Desenvolvimento](docs/10-desenvolvimento.md) | Rodar local, testar, publicar, padrões e armadilhas |
| 11 | [Operação](docs/11-operacao.md) | Rotina do programa, custos, logs, problemas comuns |
| 12 | [Guia do embaixador](docs/12-guia-do-embaixador.md) | Wizard de configuração, onboarding do participante e a operação do dia a dia, com prints |
| 13 | [Guia do SA](docs/13-guia-do-sa.md) | Replicar o programa numa conta com o zip: qualificação, checklist, dia da instalação, conferência, atualização |
| 14 | [Custos](docs/14-custos.md) | Estimativa mensal por peça (app, Lakebase, warehouse, modelos, Whisper), como reduzir e como medir |


## Estrutura do repositório

```text
.
├── app/desafio-genie/        App AppKit (React + Express), ver docs/07-codigo.md
├── dados/                    Um JSON por empresa + gerar_dados.py (tabelas sintéticas e missões)
├── install/                  Arquivos de instalação: exemplo-cliente.env e <conta>-cliente.env
├── install.sh                Instala ou atualiza tudo num workspace
├── uninstall.sh              Remove app, Genie, alerta, Lakebase e schema
├── scripts/                  run_sql.py e criar_genie.py (usados pelo install.sh)
├── lembretes/                criar_alerta.py (alerta SQL diário para o Teams)
├── docs/                     Esta documentação
```

