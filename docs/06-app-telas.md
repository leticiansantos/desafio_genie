# 06 · Telas do app

[README](../README.md) · [Visão geral](01-visao-geral.md) · [Arquitetura](02-arquitetura.md) · [Usuários](03-usuarios-e-permissoes.md) · [Dados](04-dados.md) · [Modelos](05-modelos-e-ia.md) · **Telas** · [Código](07-codigo.md) · [Instalação](08-instalacao.md) · [Nova conta](09-nova-conta.md) · [Desenvolvimento](10-desenvolvimento.md) · [Operação](11-operacao.md)

Prints feitos no ambiente de desenvolvimento com dados sintéticos e pessoas fictícias (embaixadora "Ana Souza"), em 16/12/2026 ou 20/01/2027 por data simulada. A marca do cliente (logo e cor) é a da instalação de exemplo.

**Navegação:** Início, Missões, Genie Pitch, Ranking, Comunidade, Aprenda, Sobre e, só para embaixadores, Embaixadores. No topo: chip da data simulada (embaixadores), botão "?" com o guia da página e o menu do nome. No celular, uma barra inferior com Início, Missões, Genie Pitch, Ranking e Mais.

## Configuração (instalação pelo pacote)

Só nas instalações com `SETUP_MODO=wizard`. O primeiro embaixador cai no wizard (`/configuracao`) em seis passos:
1. empresa, logo e cor;
2. setor;
3. áreas;
4. embaixadores;
5. modelos e acessos;
6. concluir.

Os demais veem a página de preparação. O passo a passo comentado está no [guia do embaixador](12-guia-do-embaixador.md#2-configurar-o-programa-wizard).

| | |
|---|---|


## Idiomas: português, inglês e espanhol

O participante escolhe o idioma no globo do topo, ao lado do "?". O botão mostra a sigla (PT, EN ou ES) e troca a tela na hora, sem recarregar.

| O que | Como fica em inglês e espanhol |
|---|---|
| Telas do participante, onboarding, tours, guias e chat | Traduzidas (`client/src/i18n/textos/<área>.ts`, com as três versões lado a lado) |
| Conteúdo do programa (missões, quizzes, FAQ, regras, regulamento, prêmios, vídeos, cursos, boas perguntas) | Traduzido pelo catálogo `dados/traducoes/` na geração dos pacotes de setor |
| Regulamento | Traduzido, com o aviso "versão de referência; vale o texto em português" |
| Opções do quiz que são nomes dos dados (linhas, praças, desvios) | Iguais nos três idiomas, porque o Genie responde com o nome que está nos dados |
| Respostas do Genie do programa | No idioma da pergunta; nomes vindos dos dados ficam como estão |
| Genie Pitch | Rubrica, falas da banca, transcrição e avaliação no idioma da pessoa. A nota e o ranking são os mesmos para todos |
| Voz da banca | Em português, a voz servida (Kokoro). Em inglês e espanhol, a voz do navegador naquele idioma |
| Nota da pergunta | Reconhece palavras dos três idiomas; as dicas saem no idioma da tela |
| Datas, números e calendário (`.ics`) | No formato do idioma (MM/DD em inglês) |
| Área dos embaixadores, wizard e textos para o Teams | Em português (quem conduz o programa é o time no Brasil) |

Como funciona:
- **Idioma inicial:** a escolha fica gravada na conta da pessoa (tabela `preferencia`). Sem escolha, vale o idioma do navegador, e o padrão é português.
- **Servidor:** recebe o idioma em cada chamada pelo cabeçalho `X-Idioma`. Ele entrega o conteúdo e as mensagens de erro naquele idioma (`server/textos.ts`).
- **Tradução própria:** o app não usa biblioteca de tradução, porque o workspace do cliente instala pacotes por um proxy de npm restrito.

## Participante

### Onboarding, em ordem

1. **Autorização do Databricks:** na primeira vez, o app pede para usar o Genie com a identidade da pessoa. Clique em **Authorize**.
2. **Boas-vindas:** quatro telas, que abrem sozinhas (abaixo).
3. **Cadastro e primeira pergunta:** nome, área, o aceite e a primeira pergunta ao Genie do programa. O registro fica completo com a resposta e vale 50 pontos.
4. **Tour na tela do Início:** destaca o próximo passo, o chat, os pontos, o menu, a ajuda e o menu do nome.
5. **Tour da missão:** a cada missão nova, um tour curto com os passos dela.

| | |
|---|---|

### Tour de boas-vindas

Abre sozinho na primeira visita (Wizard em 4 passos) e pode ser revisto pelo menu do nome, em "Como funciona o programa". Explica o programa, o registro, as missões e o Genie Pitch, e termina no cadastro.


### Tour na tela

Além dos slides, o app mostra **onde clicar**:
- escurece a página e recorta o elemento real;
- explica cada parte num balão com Voltar, Próximo e Pular;
- fecha com Esc.

| Tour | Abre sozinho | Mostra |
|---|---|---|
| App | Uma vez, logo depois do registro | Próximo passo, missão da vez, chat, pontos, menu, "?" e menu do nome |
| Missão | Na primeira visita com uma missão nova aberta | Os passos que faltam, na ordem |
| Missões | Na primeira visita à página | Bônus de sequência, lista e calendário |
| Pitch | Na primeira visita à página | Modo, preparação, palco, botão Iniciar e rubrica |
| Embaixador | Na primeira visita à área | Aba Hoje, grupos de abas, Uso do Genie, Calendário e Personalização |

Como funciona:
- **Reabrir:** o botão "?" de cada página tem "Mostrar na tela", e o menu do nome tem "Mostrar esta página na tela".
- **Memória:** o que a pessoa já viu fica no navegador, em `localStorage`, com a chave `missoes-genie:<email>:tour:<chave>`. Não há tabela nova.
- **Quando não abre sozinho:** se a pessoa chega por um link com âncora (por exemplo, "Fazer agora" vindo de Missões), o tour automático espera a próxima visita.
- **Código:** `components/TourGuiado.tsx` e `lib/tours.ts`. Os alvos são marcados com `data-tour="..."`.



### Início

Ordem da tela:
1. Recado dos embaixadores e saudação, com área, pontos, posição e missões feitas.
2. O painel **Seu próximo passo**, sempre no topo, com um único botão principal. O botão rola até o passo, leva ao Pitch, baixa o calendário ou abre o Genie One.
3. A **missão da vez**, com os passos, o estado de cada um e as ilustrações.
4. O chat com o Genie do programa, que avisa quando a pergunta conta para a missão.
5. As próximas missões e "de onde vêm seus pontos".
6. Os indicadores.

O painel é calculado no navegador a partir do `/api/me` (`proximoPasso` em `lib/jornada.ts`). As fases são:

| Fase | Quando |
|---|---|
| cadastro | A pessoa ainda não se cadastrou |
| primeira pergunta | Cadastrada, mas sem a primeira pergunta respondida |
| passo da missão | Há uma missão aberta com passo pendente |
| missão completa | A missão aberta está toda feita |
| aguardando abertura | Missão em modo manual, ainda não aberta pelos embaixadores |
| entre missões | Nenhuma missão aberta hoje |
| fim | O programa terminou |

- **Desde a sua última visita:** até três novidades, como "A M3 abriu", "Você ganhou +40 pontos" e "Você subiu para 12º". Saem da comparação com o retrato salvo no navegador.
- **Depois de cada passo:** a tela rola sozinha até o próximo.
- **Menu:** o Início ganha um ponto azul quando há passo pendente.


### Chat: perguntar bem e saber quanto custou

O chat do Início ensina a perguntar e mostra o custo de cada pergunta, sem modelo de IA extra e sem custo adicional.

- **Dicas enquanto digita:** a partir de 3 palavras, aparecem a nota em 4 pontos e até duas dicas do que falta. Os critérios são período, métrica, recorte e foco. As dicas não bloqueiam o envio.
- **Boas práticas:** o botão no topo do chat abre os 6 hábitos de uma boa pergunta e 2 exemplos de antes e depois do setor, com "Perguntar ao Genie".
- **Esta pergunta:** uma linha abaixo da resposta com o tempo no warehouse, o custo estimado e a nota.
  - **Ver versão melhor:** aparece quando a nota é menor que 4 e preenche o campo com uma sugestão editável. Se faltar só período ou recorte, completa a própria pergunta; senão, usa o exemplo do setor mais parecido.
  - **Detalhes:** abre os bytes lidos, o custo de 100 perguntas como aquela, a média da empresa no mês e o aviso de que é uma estimativa.
- **Perguntas sobre o programa** (dica, missão, pontos, ranking, pitch, regulamento) não recebem nota: a nota vale para perguntas sobre os dados.

Como o custo é calculado:
1. A resposta do Genie traz o `statement_id` de cada consulta SQL.
2. Logo depois da resposta, o servidor lê as métricas da consulta na API de histórico de consultas (`/api/2.0/sql/history/queries`). Elas chegam em segundos, enquanto as tabelas de sistema atrasam minutos ou horas.
3. Custo = tempo da consulta × taxa do warehouse. A taxa é o DBU por hora do tamanho do warehouse vezes o preço de lista por DBU (`system.billing.list_prices`, com um valor de referência se faltar o GRANT).
4. É um custo marginal: não inclui o tempo ocioso nem o tempo de ligar o warehouse. A IA do Genie não tem custo até 31/01/2027.

O app guarda cada medida na tabela `pergunta_custo` do Lakebase. A nota usa as regras de `shared/qualidadePergunta.ts`, as mesmas no navegador e no servidor, recalculadas a partir do texto.





### Minhas perguntas

No menu do nome. É privada: cada pessoa vê só as suas perguntas feitas no app, com a nota, o que faltou, o tempo e o custo estimado de cada uma. No topo ficam os números do mês: perguntas, nota média, percentual de perguntas completas e custo, com a média da empresa ao lado.


### Missões

Linha do tempo das 7 missões por mês, com estado (concluída, aberta, abre em, encerrada, aguardando abertura) e pontos. Cada missão abre o passo a passo, mesmo antes de abrir (prévia). Botão "Todas no calendário" baixa o `.ics`.


### Genie Pitch

Sala do pitch: cenário, banca, modo (Treino ou Avaliação), rubrica com os pesos, exemplo de pitch nota 90, prêmios e o palco (tela compartilhada, microfone, legenda, cronômetro). "Iniciar" só libera com a tela do Genie One compartilhada. Fora da janela (19 a 28/01) mostra as datas.


### Ranking

Duas abas: **Placar** (pódio, sua posição, pessoas e áreas) e **Minhas conquistas** (badges com o critério e o botão para baixar e postar). O badge **Pergunta de valor** vem com 5 perguntas completas (4 de 4) sobre os dados; não vale pontos.



### Comunidade

Hall da Fama (líderes do placar e top 10 provisório do pitch), formulário para compartilhar uma descoberta ou ideia (com a pergunta feita ao Genie, obrigatória) e o mural com o botão "Útil". Tudo passa pela moderação dos embaixadores.


### Aprenda

Vídeos curtos (YouTube oficial da Databricks) com "marcar como assistido" e cursos gratuitos da Databricks Academy.

A seção **Perguntas que geram valor** traz os 6 hábitos e 5 pares de perguntas, antes e depois, do setor. Os pares vêm do pacote do setor (`boas_perguntas`, gerado por `dados/gerar_dados.py`).



### Sobre e Perguntas frequentes

Objetivo, jornada em quatro passos, Genie Pitch, prêmios, como ganhar pontos, embaixadores e o regulamento completo. O FAQ tem busca e o atalho para perguntar ao Genie.



### Celular e menu do nome


O menu do nome tem: abrir o Genie One, missões no calendário, rever o tour e "Sair do programa e apagar meus dados".


## Área dos embaixadores

Visível só para embaixadores (o servidor responde 403 para os demais). No topo, cinco indicadores: registrados, sem pergunta, perguntas no app, para aprovar e ideias da M5.

As abas ficam em três grupos, na ordem da rotina:

| Grupo | Abas |
|---|---|
| Acompanhar | Hoje, Participantes, Uso do Genie, Lembretes |
| Conteúdo | Moderação, Ideias, Perguntas, Pitch, Vídeos |
| Configurar | Calendário, Equipe, Personalização |

A aba **Hoje** abre por padrão, e `?aba=` continua valendo.

### Hoje

No topo fica a faixa do mínimo de 200 e da meta de 300. Ela mostra os registrados no app e tem um link para os ativos reais na aba Uso do Genie. Abaixo, a lista do que fazer no dia (`components/AdminHoje.tsx`), em que cada item tem o botão que resolve:

| Item | Quando aparece |
|---|---|
| Missão pronta para abrir | Missão em modo manual aguardando abertura; o botão leva ao Calendário |
| Missão abriu hoje | Dia de abertura; traz o aviso pronto para o Teams, com o prazo e o link, e o botão "Copiar" |
| Publicações para aprovar | Há fila na moderação |
| Quem ainda não fez a missão aberta | Com o lembrete pronto e o CSV |
| Cadastrados sem a primeira pergunta | Há pessoas nessa situação |
| Convidar | Antes da M1 ou abaixo de 200 registrados; convite com o link `/?tour=1` e atalho para o filtro "convidar" |
| Genie Pitch aberto | M6 ou M7 abertas |
| Revisão de sexta (15 min) | Sexta-feira |
| Encerramento | Depois do fim: ranking, CSVs, diplomas e kit |


### Participantes

Quem entrou, pontos, perguntas, missões concluídas (M1 a M7) e último acesso, com busca.


### Uso do Genie

Quem já conta como usuário ativo do Genie **na empresa** (não só no app), lido das tabelas de sistema: ativos no mês contra o mínimo de 200 e a meta de 300, mês anterior, novos em 7 dias, usuários semanais, histórico desde setembro, evolução diária e a tabela de pessoas com três filtros para agir: **convidar** (usa o Genie e não está no programa), **lembrar** (no programa e sem uso no mês) e **trazer de volta** (usou no mês anterior e ainda não neste, ordenado pelos mais engajados). CSV de cada filtro. No FEVM aparece o aviso "Dados de demonstração".


### Perfis e custo

Quem usa o Genie no mês, por perfil, e quanto isso custa de warehouse. Usa a mesma regra de mês da aba Uso (do dia 1 ao 28).

- **Perfis por intensidade:**
  - ocasional: 1 a 3 dias de uso;
  - regular: 4 a 9 dias;
  - intenso: 10 dias ou mais.

  Para cada um: pessoas, parcela, perguntas por pessoa e custo por pessoa.
- **Por área:** pessoas em cada perfil, perguntas e custo. "Sem área no app" são pessoas que usam o Genie e não se cadastraram no Desafio.
- **Custo de warehouse medido:**
  - O Genie executa as consultas com a identidade da pessoa, então `system.query.history` sabe quem perguntou.
  - O custo de lista de cada warehouse no período (`system.billing.usage` com `system.billing.list_prices`) é dividido pela parcela de tempo das consultas do Genie de cada pessoa nele.
  - Não inclui o preço do Genie depois de 31/01/2027.
- **Perguntas no app:** o custo estimado de cada pergunta feita no chat do app e a qualidade delas:
  - os números do mês: perguntas, custo, nota média e percentual de completas;
  - a distribuição do custo por pergunta, em 5 faixas;
  - a qualidade por área;
  - as 10 perguntas mais caras, com a área e sem nomes.

  O valor é menor que o custo de warehouse do topo porque mede só o tempo das consultas do app. O topo inclui todo o uso do Genie (app e Genie One) e o tempo ocioso do warehouse rateado. A diferença mostra o peso do tempo ocioso.
- **Projeção para 2027:** o embaixador informa quantas pessoas espera em cada perfil e vê o custo mensal estimado de warehouse.
- **Demonstração:** nas demos, pessoas e custos fictícios, a US$ 0,045 por pergunta.
- **Desempenho:** a primeira carga do mês leva até 30 s, e depois fica 15 minutos em cache.



### Calendário

Datas de abertura e fechamento de cada missão, modo automático ou manual, situação, "Abrir agora" (com o aviso pronto para o Teams e o CSV de quem falta), "Encerrar", "Ver no dia" e "Voltar às datas da instalação". Salvar atualiza o app, o `.ics` e a tabela `calendario_missoes` do Genie do programa.


### Moderação

Publicações pendentes, aprovadas e recusadas. Aprovar, recusar (motivo obrigatório, a pessoa vê) e dar destaque da semana (+20 pontos).


### Lembretes, Ideias e Perguntas

Lembretes: por missão, quantas pessoas faltam e o CSV para mandar o lembrete. Ideias: as ideias da M5. Perguntas: todas as perguntas feitas ao Genie do programa.




### Pitch

Ranking das maiores notas (top 10 destacado, provisório até 28/01), transcrição, telas descritas e avaliação de cada pitch, anulação com motivo e CSV dos finalistas.


### Vídeos, Equipe e Personalização

Vídeos: ocultar os do programa e incluir vídeos do YouTube. Equipe: embaixadores fixos (do `.env`) e incluídos no app. Personalização: logo, cor de destaque (contraste mínimo 4,5:1), recado do topo e canal do Teams, com pré-visualização. O cartão **Custo e qualidade das perguntas** define se os participantes veem o custo (os embaixadores sempre veem), se as dicas aparecem enquanto a pessoa digita e a moeda: dólar, ou real com o câmbio informado.




