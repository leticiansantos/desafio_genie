# 01 · Visão geral

[README](../README.md) · **Visão geral** · [Arquitetura](02-arquitetura.md) · [Usuários](03-usuarios-e-permissoes.md) · [Dados](04-dados.md) · [Modelos](05-modelos-e-ia.md) · [Telas](06-app-telas.md) · [Código](07-codigo.md) · [Instalação](08-instalacao.md) · [Nova conta](09-nova-conta.md) · [Desenvolvimento](10-desenvolvimento.md) · [Operação](11-operacao.md)

## O problema

A plataforma de dados da empresa já está pronta: dados governados no Unity Catalog e agentes Genie em uso. O que falta é **adoção**: quantas pessoas de negócio de fato perguntam aos dados no dia a dia. Comunicados não criam hábito; colegas criam. O Programa Embaixador Genie coloca embaixadores internos e multiplicadores por área no centro, e o app dá a eles o roteiro, os lembretes, o placar e a visão de quem falta.

## Metas e janelas

| Item | Valor | Observação |
|---|---|---|
| Meta do programa | **300+** usuários ativos por mês | Em dezembro de 2026 e mantida em janeiro de 2027 |
| Mínimo | **200** em dezembro **e** 200 em janeiro | Abaixo disso o programa não se qualifica e o kit dos embaixadores não é liberado |
| Janela de dezembro | 01/12 a 28/12 | O mês fecha no dia 28 |
| Janela de janeiro | 01/01 a 28/01 | O uso de dezembro não vale para janeiro |
| Gratuidade do Genie | Até 31/01/2027 | Genie One e Genie Agents sem custo de IA para usuários nomeados |

### O que conta como usuário ativo

| Conta | Não conta |
|---|---|
| Pessoa nomeada, com login corporativo (SSO) | Contas de serviço (service principals) |
| Pelo menos uma pergunta ao Genie ou uso do Genie One no mês | Abrir apenas dashboards AI/BI |
| Navegador, celular e o próprio app Desafio Genie (o Genie roda com o login da pessoa) | |

No app, a aba **Uso do Genie** mede exatamente isso pelas tabelas de sistema (ver [04-dados.md](04-dados.md#tabelas-de-sistema)).

## A jornada do participante

```mermaid
flowchart LR
  A[Abre o app<br/>login da empresa] --> B[Cadastro<br/>nome, área, aceite]
  B --> C[Primeira pergunta<br/>ao Genie do programa]
  C -->|resposta do Genie| D[Registrado<br/>+50 pts]
  D --> E[Missão da semana<br/>pergunta + quiz + Genie One]
  E --> F[Ranking e Comunidade]
  F --> E
  E --> G[Genie Pitch<br/>19 a 28/01]
  G --> H[Top 10<br/>kit Databricks]
```

### As 7 missões

| Missão | Janela | O que a pessoa faz | Pontos |
|---|---|---|---|
| M1 Registro e primeira pergunta | 08 a 12/12 | Entrar no programa; quiz "o que conta como usuário ativo" | 50 + 20 + 10 |
| M2 Genie no bolso | 15 a 19/12 | App Genie no celular e uma tarefa agendada semanal no Genie One | 20 + 10 + 15 |
| M3 Desafio de fim de ano (bônus) | 22/12 a 02/01 | Quiz sobre a operação fictícia durante o recesso | 25 |
| M4 Volta com Genie | 05 a 09/01 | Primeira pergunta do ano; o placar do mês recomeça | 20 + 10 |
| M5 Ideia para o Genie Pitch | 12 a 16/01 | Enviar a ideia: problema, pergunta, resultado | 20 + 30 |
| M6 Treino do pitch | 19 a 28/01 | Treinar com a banca de IA, sem nota, e o quiz das regras | 20 + 10 |
| M7 Genie Pitch | 19 a 28/01 | Pitch de até 5 minutos avaliado, com a tela do Genie One | 30 + até 50 + top 10 |

Cada missão tem três passos: uma pergunta ao Genie do programa (dentro do app), um quiz cuja resposta se descobre perguntando, e um passo fora do app, no Genie One da área da pessoa (com dados reais). As datas são editáveis pelos embaixadores na aba **Calendário**, com abertura automática ou manual.

### Pontuação completa

| Ação | Pontos |
|---|---|
| Registro e primeira pergunta no app | 50 |
| Missão concluída (M1, M2, M4, M5, M6) | 20 cada |
| Quiz certo na missão | 10 |
| Pergunta no Genie One da área (por mês) | 15 |
| Tarefa agendada no Genie One (M2) | 15 |
| Bônus de recesso (M3) | 25 |
| Todas as missões do mês | 30 |
| Destaque da semana na Comunidade | 20 |
| Ideia enviada (M5) | 30 |
| Primeiro Genie Pitch avaliado | 30 |
| Metade da maior nota do pitch | até 50 |
| Top 10 em 28/01 | 1º 150, 2º 120, 3º 100, 4º ao 10º 60 |

## Genie Pitch

Sem dia de evento. Entre 19 e 28/01, cada pessoa apresenta seu caso de uso do Genie em até 5 minutos para uma **banca de IA**, dentro do app, compartilhando a tela do Genie One. A banca dá nota de 0 a 100 por cinco critérios (dor do negócio, caso de uso, resultados, demonstração no Genie One, clareza). O treino é livre e só dá feedback; na avaliação vale a maior nota. O áudio e a tela não são gravados: ficam só o texto transcrito e a avaliação. Detalhes em [05-modelos-e-ia.md](05-modelos-e-ia.md#banca-do-genie-pitch).

## Reconhecimento

| Para quem | O quê | Regra |
|---|---|---|
| Top 10 do Genie Pitch | Kit Databricks (mochila e garrafa térmica), badge Top 10, diploma com o badge | Maiores notas às 23h59 de 28/01 |
| Participantes | Diploma de participação, badges no app | Registro e uso do Genie em dezembro e em janeiro |
| Embaixadores | Kit (voucher de certificação, jaqueta e mochila The North Face, boné Nike), diploma e badge | Só com 200+ em dezembro **e** 200+ em janeiro |

Os materiais (apresentação, diplomas, badges) ficam fora deste repositório, em `Reutilizaveis/Programa-Embaixador-Genie` e `Clientes/<Conta>/Programa-Embaixador-Genie`.

## Glossário

| Termo | Significado |
|---|---|
| Genie | Assistente do Databricks que responde perguntas em linguagem natural sobre os dados, mostrando a consulta |
| Genie One | Experiência do Genie para usuários de negócio (Databricks One), no navegador e no celular |
| Genie Agents (spaces) | Agentes Genie configurados por área, com tabelas e instruções próprias |
| Genie do programa | Space criado pelo instalador, sobre as tabelas sintéticas do programa e de uma operação fictícia |
| Embaixador | Pessoa da empresa que conduz o programa; vê a área dos embaixadores |
| Multiplicador | Pessoa por área que puxa 20 a 25 colegas |
| Operação fictícia | Usina, fábrica, mina, rodovia ou central de TI inventada, usada para treinar perguntas sem dados sensíveis |
| BMAU / ativo no mês | Pessoa com uso de Genie One ou Genie Agents no mês (dia 1 a 28) |
| FEVM | Workspaces de demonstração da Databricks (Field Engineering); nunca recebe dados de cliente |
| OBO | On behalf of the user: a chamada roda com a identidade de quem está logado |
