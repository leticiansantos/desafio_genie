# Mudanças

## 2026.12.2 (04/12/2026)

- **Inglês e espanhol:** globo no topo (PT, EN, ES), com a escolha gravada na conta da pessoa e o idioma do navegador como padrão.
  - Telas do participante, onboarding, tours, guias e chat traduzidos (`client/src/i18n/`, sem biblioteca: o proxy de npm do cliente é restrito).
  - Conteúdo do programa nos três idiomas: catálogo `dados/traducoes/` aplicado por `gerar_dados.py`; regulamento com aviso de versão de referência.
  - Mensagens do servidor e badges no idioma da pessoa (`server/textos.ts`, cabeçalho `X-Idioma`); calendário `.ics` no idioma.
  - Genie do programa responde no idioma da pergunta.
  - Genie Pitch: rubrica, falas, transcrição (Whisper e Gemini) e avaliação no idioma da pessoa; voz do navegador em inglês e espanhol.
  - Nota da pergunta reconhece os três idiomas.
- A área dos embaixadores e o wizard continuam em português.

## 2026.12.1 (04/12/2026)

- **Perguntar bem:** o chat ensina a fazer perguntas que geram valor, sem modelo de IA extra:
  - dicas enquanto a pessoa digita (período, métrica, recorte e foco), com a nota em 4 pontos;
  - o botão Boas práticas, com os 6 hábitos e exemplos do setor;
  - "Ver versão melhor", que sugere uma pergunta mais completa;
  - a seção Perguntas que geram valor no Aprenda, com pares de antes e depois por setor (`boas_perguntas` nos pacotes de setor);
  - o badge Pergunta de valor (5 perguntas completas, sem pontos).
- **Custo de cada pergunta:** logo depois da resposta, o chat mostra o tempo no warehouse e o custo estimado, lidos da API de histórico de consultas pelo `statement_id` da resposta (`server/custoPergunta.ts`, tabela `pergunta_custo`).
- **Minhas perguntas:** página privada com o histórico do mês, a nota e o custo de cada pergunta.
- **Perfis e custo:** bloco Perguntas no app (distribuição do custo, qualidade por área, as 10 perguntas mais caras, sem nomes). A projeção para 2027 mostra só o custo de warehouse.
- **Personalização:** mostrar ou não o custo aos participantes, dicas ligadas ou não, moeda em dólar ou real.
- **Permissão nova:** o `install.sh` dá `CAN_MONITOR` no warehouse ao service principal do app.
- **Instalador guiado:** o `instalar.sh` quebrava ao listar os warehouses, antes da primeira pergunta; corrigido depois de um teste de instalação do zero pelo zip.
- **Demos no FEVM removidas (04/12/2026):** os 7 apps `desafio-genie-<conta>`, os Genies, os schemas e os projetos Lakebase das demos foram apagados, junto com os `install/*-fevm.env`. Uma demo nova é uma instalação do pacote, apagada depois (guia do SA, seção 12). O `deploy.sh` agora recebe o arquivo da instalação.
- **Pacote:** o zip não leva mais o build antigo do app (`dist/` e `client/dist/`); o `install.sh` compila na instalação.
- **Correções:** o Genie do programa escreve datas como dd/mm/aaaa e sem travessões; a dica "continue a conversa" usa uma linha do próprio setor.

## 2026.12 (03/12/2026)

- **Nome:** Missões Genie passa a se chamar **Desafio Genie**. Os apps de demonstração mudaram para `desafio-genie-<conta>`, com os dados copiados (`PG_COPIAR_DE`).
- **Instalação pelo pacote:** `scripts/empacotar.sh` gera o zip, sem dado de cliente, e o `instalar.sh` faz as perguntas e detecta os modelos.
- **Wizard de configuração** no primeiro acesso (`SETUP_MODO=wizard`):
  - define empresa, setor, áreas e embaixadores;
  - mostra os modelos e verifica os acessos;
  - cria as tabelas do setor e atualiza o Genie do programa.
- **Pacotes de setor** em `dados/setores/`: aços planos, aços longos, cimento, mineração e metalurgia, alumínio e concessões rodoviárias. Eles são gerados por `scripts/gerar_setores.py`.
- **Aba Perfis e custo:**
  - perfis por intensidade e por área;
  - custo de warehouse medido por pessoa;
  - projeção para 2027.
- **Genie Pitch sem Gemini:** Whisper servido no workspace, com `scripts/registrar_whisper.py` e `MODEL_STT_TIPO=whisper`.
- **Correções:**
  - o quiz não tem mais limite de tentativas, e um botão manda a pergunta da dica para o chat;
  - o botão do chat passa a funcionar;
  - a data simulada ganhou um botão de confirmar;
  - a jornada guiada ganhou tours na tela e a aba Hoje dos embaixadores.
