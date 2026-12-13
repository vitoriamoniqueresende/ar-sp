-- Uma linha por cidade, hora e extração.
-- A bronze guarda listas (144 horas por linha); aqui cada hora vira uma linha.

select
    origem.city,

    -- a API manda a hora local de São Paulo, sem dizer o fuso
    horas.hora::timestamp at time zone 'America/Sao_Paulo' as measured_at,

    -- pega, em cada lista, o valor da mesma posição da hora
    -- (posicao começa em 1, e a lista do JSON começa em 0)
    (origem.hourly -> 'pm2_5'            ->> (horas.posicao - 1)::int)::numeric as pm2_5,
    (origem.hourly -> 'pm10'             ->> (horas.posicao - 1)::int)::numeric as pm10,
    (origem.hourly -> 'ozone'            ->> (horas.posicao - 1)::int)::numeric as ozone,
    (origem.hourly -> 'nitrogen_dioxide' ->> (horas.posicao - 1)::int)::numeric as nitrogen_dioxide,
    (origem.hourly -> 'carbon_monoxide'  ->> (horas.posicao - 1)::int)::numeric as carbon_monoxide,
    (origem.hourly -> 'us_aqi'           ->> (horas.posicao - 1)::int)::numeric as us_aqi,

    origem._airbyte_extracted_at as extracted_at

from {{ source('bronze', 'air_quality_hourly') }} as origem

-- abre a lista de horas: 1 linha com 144 horas vira 144 linhas
cross join lateral jsonb_array_elements_text(origem.hourly -> 'time')
    with ordinality as horas (hora, posicao)
