# Contrato da camada bronze

Regra: uma linha por cidade a cada sync. Nada é apagado nem sobrescrito (append).

## Colunas (iguais nas duas tabelas)

| Coluna | Tipo | O que é |
|---|---|---|
| city | text | identificador da cidade, ex.: sao_paulo |
| latitude | numeric | latitude devolvida pela API |
| longitude | numeric | longitude devolvida pela API |
| hourly | jsonb | o objeto da API com as listas por hora |
| _airbyte_raw_id | text | id único da linha, criado pelo Airbyte |
| _airbyte_extracted_at | timestamptz | quando o dado foi buscado |

## bronze.air_quality_hourly
Listas em hourly: time, pm2_5, pm10, ozone, nitrogen_dioxide, carbon_monoxide, us_aqi

## bronze.weather_hourly
Listas em hourly: time,temperature_2m, relative_humidity_2m, precipitation, wind_speed_10m