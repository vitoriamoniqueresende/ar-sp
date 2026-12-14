# Ar de SP em tempo quase real

Pipeline de dados que acompanha a **qualidade do ar e o clima de 8 cidades do estado de São Paulo**, de hora em hora, e entrega um dashboard executivo de uma página.

**Fluxo:** Open-Meteo → Airbyte → bronze → dbt → silver e gold → Superset, orquestrado pelo Airflow.

```mermaid
flowchart LR
    A[Open-Meteo<br/>API] --> B[Airbyte]
    B --> C[(bronze<br/>Postgres)]
    C --> D[dbt]
    D --> E[(silver)]
    E --> F[(gold)]
    F --> G[Superset]
    H[Airflow<br/>a cada hora] -.dispara.-> B
    H -.dispara.-> D
```

## O que este projeto demonstra

- **Ingestão** com Airbyte e um conector próprio (YAML) com duas streams e 8 cidades.
- **Arquitetura medalhão** (bronze, silver, gold) com um papel de banco por camada, no princípio do menor privilégio.
- **Transformação com dbt:** explode os arrays da API em uma linha por hora, trata fuso horário, deduplica versões repetidas do mesmo dado e cria uma tabela fato.
- **Testes de dados** (`not_null`, `accepted_values` e um teste do grão) que travam a gold se algo quebrar.
- **Orquestração com Airflow:** uma DAG de duas tarefas, em que o dbt só roda se o Airbyte terminar bem.
- **BI com Superset:** dashboard com KPIs, escala explicada e gráficos por cidade.
- **Segredos fora do Git:** tudo em `.env`, e o repositório traz só o `.env.example`.

## Camadas

| Camada | O que contém | Onde |
|---|---|---|
| **bronze** | O dado cru da API, como o Airbyte entrega (um registro por cidade, com arrays de horas) | schema `bronze` |
| **silver** | `stg_` (uma linha por cidade e hora) e `int_` (deduplicado, ar e clima juntos) | `dbt/models/silver`, views |
| **gold** | `fct_qualidade_ar_horaria`: uma linha por cidade e hora, com a categoria do US AQI | `dbt/models/gold`, tabela |

### Decisões que valem explicar

- **Um conector, duas streams.** Qualidade do ar e clima saem da mesma API e usam as mesmas 8 cidades, então ficam num conector e numa conexão só.
- **Sync em modo Append.** Cada sync soma uma nova versão de todas as horas (a previsão muda). Quem resolve isso é a silver, que fica com a versão mais recente de cada cidade e hora (`row_number()` ordenado por `_airbyte_extracted_at`).
- **Fuso horário.** A API devolve a hora local de São Paulo, e o Airbyte grava a extração em UTC. O `stg_` converte a hora local para `timestamptz`, e a regra "a hora já passou" compara os dois sem erro de 3 horas.
- **Um papel por camada.** `airbyte_writer` escreve na bronze, `dbt_runner` lê a bronze e escreve silver e gold, `superset_reader` só lê a gold.
- **Gold em tabela, silver em view.** A gold é o que o BI consulta, então é materializada. A silver é leve e se recalcula.
- **Categoria do ar na gold.** O número do US AQI vira faixa (Boa, Moderada, Ruim para grupos sensíveis, Ruim, Muito ruim) na camada de apresentação dos dados, e não no gráfico.

## Como rodar

Pré-requisitos: Docker, `uv`, `make` e o Airbyte local (`abctl`).

```bash
cp .env.example .env        # preencha as senhas
make up-warehouse           # Postgres com schemas e papéis (warehouse/init.sql)
```

1. **Airbyte** (`abctl local install`, em http://localhost:8000): importe o conector de `ingestion/connectors/open_meteo_sp.yaml` no Builder, crie o destino Postgres (usuário `airbyte_writer`, schema `bronze`) e a conexão `Open-Meteo → Bronze` (manual, Full refresh | Append). Coloque o ID da conexão em `AIRBYTE_CONN_OPEN_METEO` no `.env`.
2. **dbt:** `make dbt-build` cria silver e gold e roda os testes. `make dbt-docs` abre a linhagem em http://localhost:8081.
3. **Superset:** `make up-bi` (http://localhost:8088). Conecte ao banco com o host `warehouse`, porta `5432` e o usuário `superset_reader`.
4. **Airflow:** preencha `AIRBYTE_CLIENT_ID` e `AIRBYTE_CLIENT_SECRET` (saem de `abctl local credentials`) e rode `make up-airflow` (http://localhost:8080). A DAG `ar_sp_horario` aparece pausada: use **Acionar** para um teste.

> No PC com pouca memória, rode um serviço por vez (Airbyte, Superset ou Airflow). Para liberar memória: `make down`.

## Estrutura

```
ingestion/connectors/   conector do Airbyte (YAML)
warehouse/init.sql      schemas, papéis e permissões
dbt/                    projeto dbt (models, tests, macros, profiles)
orchestration/          Dockerfile, compose e DAG do Airflow
bi/                     Dockerfile e compose do Superset
contracts/              contrato da bronze e amostras da API
Makefile                atalhos (make up-warehouse, dbt-build, up-airflow, up-bi)
```

## Testes de dados

- `not_null` em cidade, hora e PM2.5 (silver)
- `not_null` e `accepted_values` em `categoria_ar` (gold)
- teste do grão: **uma linha por cidade e hora** (falha se a deduplicação quebrar)
- `source freshness` na bronze: aviso em 2 h e erro em 6 h sem dado novo

## Limitações e próximos passos

- Os dados são **modelados** (Open-Meteo, modelo CAMS), e não medidos por sensor. Picos locais, como os de Ribeirão Preto, são indício e não prova.
- O período analisado é curto (poucos dias de coleta).
- Próximos passos: `dim_cidade` (com nome e região), retries e alerta de falha na DAG, mais dias de dados para a análise de chuva e poluição, CI com `dbt build` e a carga automatizada no BigQuery (a gold já foi validada no BigQuery Sandbox).

## Status

- [x] Warehouse, papéis de acesso e contrato da bronze
- [x] Ingestão com Airbyte
- [x] Transformação com dbt (silver, gold e testes)
- [x] Orquestração com Airflow e dashboard no Superset
- [ ] `dim_cidade`, retries e alertas, CI
