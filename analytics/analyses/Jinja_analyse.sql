
{% set roles = dbt_utils.get_column_values(table=ref('stg_job_posting'), column='search_term') %}

{% for role in roles -%}

select  
    search_term,
    count(*) as postings
from {{ ref('stg_job_posting') }}
where lower(search_term) = '{{ role }}'
group by search_term
{{ 'union all' if not loop.last}}
{%- endfor %}