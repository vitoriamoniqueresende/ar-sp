{# Por padrão, o dbt junta os nomes e criaria "silver_gold".
   Esta macro usa o nome exato: silver ou gold. #}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {{ (custom_schema_name or target.schema) | trim }}
{%- endmacro %}
