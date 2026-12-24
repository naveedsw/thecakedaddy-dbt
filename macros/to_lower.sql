{#- trim spaces and convert text to lower case -#}
{% macro to_lower(column_name) %}
    lower(trim({{ column_name }}))
{% endmacro %}