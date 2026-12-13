-- Uma linha por cidade e hora: a versão válida do ar, com o clima
with ar as (
    select
        *,
        row_number() over (
            partition by city, measured_at   -- uma hora única = cidade + hora
            order by extracted_at desc       -- a extração mais nova recebe o 1
        ) as versao
    from {{ ref('stg_air_quality__hourly') }}
    where measured_at <= extracted_at     -- só horas que já passaram
),

clima as (
    select
        *,
        row_number() over (
            partition by city, measured_at
            order by extracted_at desc
        ) as versao
    from {{ ref('stg_weather__hourly') }}
    where measured_at <= extracted_at
)

select
    ar.city, ar.measured_at,
    ar.pm2_5, ar.pm10, ar.ozone, ar.nitrogen_dioxide, ar.carbon_monoxide, ar.us_aqi,
    clima.temperature_2m, clima.relative_humidity_2m, clima.precipitation, clima.wind_speed_10m,
    ar.extracted_at
from ar
left join clima
    on  clima.city = ar.city
    and clima.measured_at = ar.measured_at
    and clima.versao = 1
where ar.versao = 1                       -- fica só a mais nova
