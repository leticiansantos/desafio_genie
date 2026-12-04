# Mudanças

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
