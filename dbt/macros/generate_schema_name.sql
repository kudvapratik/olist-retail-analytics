{#
    dbt's default behaviour appends the custom schema to the target schema,
    e.g. target=staging + custom schema "marts" -> "staging_marts". that's
    not what we want here - models should land exactly in the schema
    named in dbt_project.yml (staging or marts), full stop.
#}

{% macro generate_schema_name(custom_schema_name, node) -%}

    {%- set default_schema = target.schema -%}
    {%- if custom_schema_name is none -%}

        {{ default_schema }}

    {%- else -%}

        {{ custom_schema_name | trim }}

    {%- endif -%}

{%- endmacro %}
