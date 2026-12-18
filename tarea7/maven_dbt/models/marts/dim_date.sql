with dates as (
    select distinct fecha as date_day
    from {{ ref('int_maven__daily_sessions_orders') }}
)

select
    date_day,
    extract(year from date_day) as year,
    extract(quarter from date_day) as quarter,
    extract(month from date_day) as month,
    extract(day from date_day) as day,
    strftime(date_day, '%Y-%m') as year_month
from dates
order by date_day
