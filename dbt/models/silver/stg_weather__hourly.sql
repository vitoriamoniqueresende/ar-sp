-- Uma linha por cidade, hora e extração, com os dados do clima
select
    origem.city,
    horas.hora::timestamp at time zone 'America/Sao_Paulo' as measured_at,

    (origem.hourly -> 'temperature_2m'       ->> (horas.posicao - 1)::int)::numeric as temperature_2m,
    (origem.hourly -> 'relative_humidity_2m' ->> (horas.posicao - 1)::int)::numeric as relative_humidity_2m,
    (origem.hourly -> 'precipitation'        ->> (horas.posicao - 1)::int)::numeric as precipitation,
    (origem.hourly -> 'wind_speed_10m'       ->> (horas.posicao - 1)::int)::numeric as wind_speed_10m,

    origem._airbyte_extracted_at as extracted_at

from {{ source('bronze', 'weather_hourly') }} as origem
cross join lateral jsonb_array_elements_text(origem.hourly -> 'time')
    with ordinality as horas (hora, posicao)
