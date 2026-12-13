-- Teste é um select que procura erro: se voltar alguma linha, falha.
-- Aqui: alguma cidade tem a mesma hora duas vezes?
select city, hora_local, count(*) as vezes
from {{ ref('fct_qualidade_ar_horaria') }}
group by city, hora_local
having count(*) > 1