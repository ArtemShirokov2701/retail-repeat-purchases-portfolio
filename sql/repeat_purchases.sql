-- Нумеруем заказы для каждого покупателя.
with numbered_orders as (
    select CustomerID, InvoiceDate,
           row_number() over (
               partition by CustomerID order by InvoiceDate, InvoiceNo
           ) as order_number
    from orders
),
first_two_orders as (
    select CustomerID,
           min(case when order_number = 1 then InvoiceDate end) as first_order,
           min(case when order_number = 2 then InvoiceDate end) as second_order
    from numbered_orders
    where order_number <= 2
    group by CustomerID
)
-- Считаем точное число суток до второго заказа.
select CustomerID, first_order,
       extract(epoch from (second_order - first_order)) / 86400.0 as days_to_repeat
from first_two_orders
where first_order >= '2011-01-01' and first_order < '2011-11-01';
