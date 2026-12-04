# 14 · Custos

[README](../README.md) · [Instalação](08-instalacao.md) · [Modelos](05-modelos-e-ia.md) · [Operação](11-operacao.md) · **Custos**

Estimativa do que custa manter o Desafio Genie no ar num workspace, feita em 04/12/2026.

- **Preços:** de tabela (list price, em USD por DBU), tirados de `system.billing.list_prices` para **Azure, Brazil South**, antes de qualquer desconto de contrato. Em US East o total cai cerca de 15%.
- **Consumo:** medido em `system.billing.usage` numa instalação de teste (Azure). A única exceção é a GPU da transcrição, que ainda é estimativa (ver o fim da página).

## Por mês, com a solução no ar o tempo todo

| Peça | Consumo | Preço (Brazil South) | USD por mês |
|---|---|---|---|
| **App** (compute Medium, ligado 24x7) | 0,49 DBU/h (medido) | $1,09/DBU (`ALL_PURPOSE_SERVERLESS_COMPUTE`) | **~$390** |
| **Lakebase** (1 CU; suspende só após 24 h parado, então fica sempre ligado com o app) | 0,21 DBU/h (medido) | $0,83/DBU (`DATABASE_SERVERLESS_COMPUTE`) | **~$125** |
| **SQL warehouse serverless 2X-Small** (Genie dos participantes) | ~4 DBU/h, só enquanto está ligado | $1,09/DBU (`SERVERLESS_SQL_COMPUTE`) | **~$190 a $575** (de 2 a 6 h ligado por dia útil) |
| **Claude** (banca e leitura de telas do Genie Pitch) | Pay per token, alguns centavos por pitch | `ANTHROPIC_MODEL_SERVING` | **< $20** |
| **Whisper na GPU** (`missoes-stt`, só sem Gemini; escala a zero) | ~10 DBU/h, só com o pitch aberto (estimativa) | $0,11/DBU (`SERVERLESS_REAL_TIME_INFERENCE`) | **~$30 a $60**, só no mês do pitch |
| **Storage** (tabelas sintéticas e banco do app) | Alguns MB | – | ~$0 |

**Total: cerca de $700 a $1.100 por mês, ou $1.400 a $2.200 num programa de dois meses.**

O que mais varia é o warehouse. Se o Genie do programa usar um warehouse que o cliente já mantém ligado, o custo a mais dele fica perto de zero.

## Como reduzir

| Peça | O que fazer |
|---|---|
| Warehouse | Serverless 2X-Small, com desligamento automático de 5 minutos e escala máxima baixa |
| Whisper | Apagar o endpoint `missoes-stt` quando o Genie Pitch terminar. Enquanto ele estiver aberto, o app acorda a GPU sempre que alguém entra na sala do pitch (no máximo a cada 5 minutos), então ela pode ficar mais tempo ligada que o uso real |
| App e Lakebase | Parar o app fora do programa (`databricks apps stop <app>`). Com o app parado, o Lakebase também suspende. O compute Medium do app já é o menor tamanho disponível |
| Claude | Já limitado a 20 pitches por pessoa por dia |

## Como medir no workspace do cliente

O consumo real sai das tabelas de sistema (o service principal do app já lê `system.billing`, e a aba **Perfis e custo** do app mostra parte disso):

```sql
SELECT billing_origin_product, sku_name, usage_unit,
       ROUND(SUM(usage_quantity), 2) AS quantidade
FROM system.billing.usage
WHERE usage_date >= current_date() - INTERVAL 30 DAYS
  AND (usage_metadata.app_name = '<app>'
       OR usage_metadata.endpoint_name = 'missoes-stt'
       OR usage_metadata.warehouse_id = '<warehouse_id>')
GROUP BY ALL
ORDER BY quantidade DESC;
```

Para converter em dólares, cruze `sku_name` com `system.billing.list_prices` (`price_end_time IS NULL`).

## Pendências desta estimativa

- **Consumo real da GPU (`GPU_SMALL`) do Whisper large v3:** ainda não aparece no billing do teste. Quando aparecer, a linha do Whisper troca a estimativa pelo valor medido.
- **Região do cliente:** os preços acima são de Brazil South. Para outra região, troque o sufixo do `sku_name` na consulta de `list_prices`.
