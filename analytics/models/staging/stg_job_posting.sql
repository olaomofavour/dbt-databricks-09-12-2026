{% set extension_keywords =[
    "Dental insurance",
    "Health insurance",
    "Paid time off",
    "No degree mentioned"
    ]
   
-%}


with source as (
select *
from {{source('jobs', 'raw_job_postings')}}
where error is not TRUE
),

parsed as (
    select 
        *,
        from_json(job_extensions_raw,'array<string>') as job_extensions
    from source
),

cleaned as (
select
    job_id,
    job_title,
    trim(company_name) as company_name,
    trim(job_location) as job_location,
    regexp_replace(trim(job_via), '^via ','') as job_via,
    job_posted_at,
    job_salary,
    {{ parse_salary('min') }} AS salary_min,
    {{ parse_salary('max') }} AS salary_max,
    ({{ parse_salary('min') }} + {{ parse_salary('max') }}) / 2 AS salary_avg,
    NULLIF(REGEXP_EXTRACT(job_salary, 'an? (year|hour|month|day|week)$', 1), '') AS salary_period,
    CASE
            WHEN job_salary IS NOT NULL
            THEN COALESCE(NULLIF(TRIM(REGEXP_EXTRACT(job_salary, '^([^0-9]+)', 1)), ''), 'USD')
    END AS salary_currency,
    job_schedule_type,
    job_work_from_home,
    search_time as searched_at,
    search_date,
    search_term,
    search_location,
    {% for keyword in extension_keywords -%}
    array_contains(
        job_extensions,
        "{{keyword}}") as has_{{ slugify(keyword) }}
        {{- "," if not loop.last}}
    {%- endfor %}
from parsed
)
select *
from cleaned