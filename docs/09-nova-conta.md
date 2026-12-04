# 09 · Nova conta

[README](../README.md) · [Visão geral](01-visao-geral.md) · [Arquitetura](02-arquitetura.md) · [Usuários](03-usuarios-e-permissoes.md) · [Dados](04-dados.md) · [Modelos](05-modelos-e-ia.md) · [Telas](06-app-telas.md) · [Código](07-codigo.md) · [Instalação](08-instalacao.md) · **Nova conta** · [Desenvolvimento](10-desenvolvimento.md) · [Operação](11-operacao.md)

> No cliente, prefira o pacote com wizard ([08-instalacao.md](08-instalacao.md#dois-caminhos)): ele não precisa de nenhum destes arquivos. Os arquivos abaixo servem para as demos no FEVM e para criar um **setor novo**. Para isso, copie um `dados/setores/<setor>.json`, ajuste e rode `python3 -I scripts/gerar_setores.py`.

O código é o mesmo para todas as empresas. Uma conta de demo são três arquivos:

```text
dados/<conta>.json             a empresa: nome, embaixadores, áreas, operação fictícia, exemplo de pitch
install/<conta>-fevm.env       demonstração no FEVM (dados sintéticos)
install/<conta>-cliente.env    instalação no workspace do cliente
```

## 1. O arquivo da empresa (`dados/<conta>.json`)

Copie `dados/exemplo.json` (indústria) ou o setor mais parecido em `dados/setores/` e troque os marcadores `__EMPRESA__`, `__EMPRESA_CURTA__`, `__EMBAIXADORES__` e `__CANAL__`.

| Campo | Obrigatório | Exemplo | Uso |
|---|---|---|---|
| `empresa` | sim | `"Empresa Exemplo S.A."` | Nome completo (regulamento, Genie) |
| `empresa_curta` | sim | `"Empresa Exemplo"` | Nome no app |
| `embaixadores` | sim | `["Pessoa Embaixadora 1", "Pessoa Embaixadora 2"]` | Nomes mostrados no Sobre e no FAQ |
| `canal_teams` | sim | `"Genie Empresa Exemplo"` | Canal sugerido |
| `seed` | sim | `2027` | Semente dos dados sintéticos |
| `meta` | não | `300` | Meta mensal de ativos |
| `areas[]` | sim | `{ "area", "meta", "perguntas": [] }` | Áreas do cadastro, metas e perguntas de exemplo |
| `usina.rotulo` | não (padrão "usina fictícia") | `"fábrica de cimento fictícia"` | Como o app chama a operação fictícia |
| `usina.descricao` | não (padrão "usina siderúrgica") | `"fábrica de cimento"` | Usado nas instruções do Genie |
| `usina.linhas[]` | sim | `{ "linha", "produto", "ton_dia", "rend" }` | Linhas e volumes base |
| `usina.desvios[]`, `areas_seguranca[]`, `tipos_seguranca[]` | sim | | Valores das tabelas sintéticas |
| `usina.clientes[]` | sim | `{ "cliente", "segmento" }` | Clientes fictícios |
| `usina.prazo_segmentos` | não | `{ "Concreto": 0.87 }` | Probabilidade de entrega no prazo por segmento novo |
| `usina.inicio`, `usina.fim` | sim | `"2026-09-01"`, `"2026-11-30"` | Período dos dados |
| `usina.vocabulario` | não | ver abaixo | Troca nomes de tabelas, colunas e textos para outros setores |
| `exemplo_pitch` | recomendado | texto | Pitch nota 90 do setor, usado pela banca e na página |
| `uso_demo` | só para a demo | `{ "2026-09": 19, "2026-10": 13, "2026-11": 28 }` | Ativos reais por mês (Logfood), base do modo demonstração |

### Vocabulário (setores que não são indústria)

```json
"vocabulario": {
  "tabelas":  { "producao": "trafego_diario", "desvios": "ocorrencias_rodovia", "entregas": "servicos_contratados" },
  "colunas":  { "linha": "praca_pedagio", "produto": "rodovia", "medida": "veiculos_mil", "rendimento": "disponibilidade_pistas_pct",
                "tipo_desvio": "tipo_ocorrencia", "cliente": "fornecedor", "segmento": "tipo_servico",
                "entrega_medida": "valor_mil_reais", "no_prazo": "concluido_no_prazo" },
  "comentarios": { "producao": "...", "desvios": "...", "entregas": "..." },
  "textos": { "resumo": "...", "pergunta_exemplo": "...", "pergunta_entregas": "...", "formulas": "...",
              "m2": "...", "m2_dica": "...", "m3": "...", "m3_dica": "...", "m4": "...", "m4_dica": "...",
              "m5": "...", "m5_dica": "...", "ilustracao": "com o maior tráfego" }
}
```

Os textos `m2` a `m5` são as perguntas dos quizzes; os gabaritos são calculados dos dados. Exemplo completo: `dados/setores/rodovias.json`.

Confira a saída antes de instalar:

```bash
python3 -I dados/gerar_dados.py dados/<conta>.json /tmp/saida catalogo.schema
# imprime as contagens e o gabarito, por exemplo:
# gabarito: {'M1': '28/12/2026', 'M2': 'Forno 1', 'M3': 'Ensacadeira', ...}
```

## 2. Os arquivos de instalação

- `install/<conta>-fevm.env`: copie um existente e troque `EMPRESA_JSON`, `APP_NAME` (`desafio-genie-<conta>`), `SCHEMA` (`embaixador_<conta>`) e `PG_SCHEMA` (`<conta>`). Mantém `SIMULACAO_PONTUA=1`, `GENIE_USO_DEMO=1` e `GENIE_USO_WORKSPACES` do FEVM.
- `install/<conta>-cliente.env`: copie `install/exemplo-cliente.env`, aponte `EMPRESA_JSON` e preencha com o admin no dia. Sem Gemini, deixe `MODEL_STT` vazio.

## 3. Instalar a demo

```bash
./install.sh install/<conta>-fevm.env --yes
```

## 4. Kit do cliente

```bash
scripts/empacotar.sh --conta <conta>   # dist/clientes/<conta>/: pasta (para um repositório do cliente) e .zip
```

A pasta gerada é o repositório do cliente (Git folder) e o .zip é a alternativa quando a rede bloqueia o GitHub. Os dados de cada cliente ficam só no kit dele, nunca neste repositório.
