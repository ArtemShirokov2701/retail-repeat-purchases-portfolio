-- Находим месяц первого заказа каждого покупателя.
with first_orders as (
    select CustomerID, date_trunc('month', min(InvoiceDate)) as cohort_month
    from orders
    group by CustomerID
),
order_months as (
    select distinct CustomerID, date_trunc('month', InvoiceDate) as order_month
    from orders
),
-- Список полных календарных месяцев.
calendar as (
    select month_start
    from generate_series(
        date '2010-12-01', date '2011-11-01', interval '1 month'
    ) as months(month_start)
)
-- В числителе покупатели с заказом в этом месяце. В знаменателе вся когорта.
select strftime(f.cohort_month, '%Y-%m') as cohort,
       date_diff('month', f.cohort_month, c.month_start) as month_number,
       100.0 * count(distinct case when o.order_month = c.month_start
                                   then f.CustomerID end)
             / count(distinct f.CustomerID) as retention
from first_orders f
inner join order_months o on o.CustomerID = f.CustomerID
inner join calendar c
    on date_diff('month', f.cohort_month, c.month_start) between 1 and 6
group by f.cohort_month, month_number
order by f.cohort_month, month_number;
