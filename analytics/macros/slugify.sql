{% macro slugify(string) -%}
  {{ string | lower | replace(' ', '_') }}
{% endmacro %}
