-- Tabela que o Superset lê: uma linha por cidade e hora, pronta para gráfico
select
    city,
    measured_at at time zone 'America/Sao_Paulo' as hora_local,
    pm2_5,
    pm10,
    us_aqi,

    -- faixa do índice americano de qualidade do ar
    case
        when us_aqi <= 50  then 'Boa'
        when us_aqi <= 100 then 'Moderada'                    -- como se chama a faixa de 51 a 100?
        when us_aqi <= 150 then 'Ruim para grupos sensíveis'
        when us_aqi <= 200 then 'Ruim'
        when us_aqi <= 300 then 'Muito ruim'
        else 'Perigosa'
    end as categoria_ar,

    temperature_2m       as temperatura_c,
    relative_humidity_2m as umidade_pct,
    precipitation        as chuva_mm,
    precipitation > 0    as choveu,
    wind_speed_10m       as vento_kmh

from {{ ref('int_air_weather__hourly') }}