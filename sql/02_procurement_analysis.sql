use supply_chain_analysis;

/*
============================================================
01. purchase order overview
============================================================

this section examines the overall volume and distribution
of purchase orders in the supply_chain_analysis database.

the analysis covers:
- total number of purchase orders
- purchase order distribution by status
- percentage distribution of order statuses
- annual purchase order volume
- monthly purchase order trends
- average monthly purchase order volume

the objective is to understand purchasing activity over
time and establish a baseline for further procurement
analysis.

============================================================
1.1 total purchase orders
============================================================

this query counts all purchase orders in the database.

it provides an overview of the total number of purchase
orders available for analysis.
*/

select
    count(*) as total_purchase_orders
from purchase_orders;


/*
============================================================
1.2 purchase orders by status
============================================================

this query groups purchase orders according to their
current status and counts the number of orders in each
category.

the results help identify how purchase orders are
distributed across received, partial, open and cancelled
statuses.
*/

select
    status,
    count(*) as total_orders
from purchase_orders
group by status
order by total_orders desc;


/*
============================================================
1.3 percentage distribution of purchase order statuses
============================================================

this query calculates the percentage of total purchase
orders represented by each status.

the percentage is calculated by dividing the number
of orders in each status by the total number of orders
and multiplying by 100.

this provides a clearer understanding of the relative
proportion of each order status.
*/

select
    status,
    count(*) as total_orders,
    round(
        count(*) * 100.0 / sum(count(*)) over (),
        2
    ) as percentage
from purchase_orders
group by status
order by total_orders desc;


/*
============================================================
1.4 annual purchase order volume
============================================================

this query calculates the number of purchase orders
placed in each year using the ordered_at column.

the results help identify changes in purchasing activity
over the years covered by the dataset.
*/

select
    year(ordered_at) as order_year,
    count(*) as total_orders
from purchase_orders
group by year(ordered_at)
order by order_year;


/*
============================================================
1.5 monthly purchase order volume
============================================================

this query groups purchase orders by year and month
to examine monthly purchasing activity.

the results help identify months with relatively high
or low purchase order volumes.
*/

select
    date_format(ordered_at, '%Y-%m') as order_month,
    count(*) as total_orders
from purchase_orders
group by date_format(ordered_at, '%Y-%m')
order by order_month;


/*
============================================================
1.6 investigation of december 2025 order volume
============================================================

the monthly analysis showed that december 2025 had
a noticeably lower purchase order count than the
other months.

this query investigates the date range covered by
the december 2025 records to determine whether the
month contains complete or partial data.

the results showed that records only covered
december 1 to december 15, 2025, with 225 orders.

therefore, december 2025 should not be directly
compared with complete months when interpreting
monthly purchasing trends.
*/

select
    min(ordered_at) as first_order_date,
    max(ordered_at) as last_order_date,
    count(*) as total_orders
from purchase_orders
where ordered_at >= '2025-12-01'
  and ordered_at < '2026-01-01';


/*
============================================================
1.7 monthly purchase order comparison across years
============================================================

this query groups purchase orders by year and calendar
month to make it easier to compare purchasing activity
across the three years.

the results provide a month-by-month view of order
volume and help identify differences in purchasing
patterns across years.

december 2025 remains a partial month and should be
interpreted accordingly.
*/

select
    year(ordered_at) as order_year,
    monthname(ordered_at) as order_month,
    count(*) as total_orders
from purchase_orders
group by
    year(ordered_at),
    month(ordered_at),
    monthname(ordered_at)
order by
    order_year,
    month(ordered_at);


/*
============================================================
1.8 average monthly purchase order volume
============================================================

this query uses a subquery to calculate the average
number of purchase orders placed per month for each year.

the inner query calculates the total number of orders
for each year and month.

the outer query calculates the average of those monthly
totals for each year.

the result provides an overview of average monthly
purchasing activity.

note:
the 2025 average includes december, which contains
only 15 days of data. this affects the comparison
with the other years.
*/

select
    order_year,
    round(avg(monthly_orders), 2) as avg_monthly_orders
from (
    select
        year(ordered_at) as order_year,
        month(ordered_at) as order_month,
        count(*) as monthly_orders
    from purchase_orders
    group by
        year(ordered_at),
        month(ordered_at)
) as monthly_summary
group by order_year
order by order_year;


/*
============================================================
1.9 average monthly purchase order volume
    (january to november comparison)
============================================================

this query recalculates the average monthly purchase
order volume using january to november for all three
years.

december is excluded from each year to ensure that
the comparison uses the same 11-month period.

this provides a fairer comparison of average monthly
purchasing activity across the three years.
*/

select
    order_year,
    round(avg(monthly_orders), 2) as avg_monthly_orders
from (
    select
        year(ordered_at) as order_year,
        month(ordered_at) as order_month,
        count(*) as monthly_orders
    from purchase_orders
    where month(ordered_at) between 1 and 11
    group by
        year(ordered_at),
        month(ordered_at)
) as monthly_summary
group by order_year
order by order_year;

/*
============================================================
02. procurement spending analysis
============================================================

this section examines the financial value of purchase
orders recorded in the database.

the analysis covers:
- total purchase order value
- average purchase order value
- monthly procurement value trends
- purchase order value by status
- supplier-level procurement value

the objective is to understand procurement value over
time and identify patterns in purchasing expenditure.

============================================================
2.1 annual purchase order value
============================================================

this query calculates the total and average purchase
order value for each year.

sum(order_value) calculates the combined value of
purchase orders, while avg(order_value) calculates
the average value of an individual purchase order.

the results help examine changes in the financial
value of procurement activity over time.
*/

select
    year(ordered_at) as order_year,
    round(sum(order_value), 2) as total_order_value,
    round(avg(order_value), 2) as avg_order_value
from purchase_orders
group by year(ordered_at)
order by order_year;

/*
============================================================
2.2 monthly procurement order value
============================================================

this query calculates the total purchase order value
for each month across the three years.

the results help identify months with relatively high
or low procurement values and reveal changes in
monthly purchasing activity.

the order values are based on the recorded order_value
column in the purchase_orders table.
*/

select
    date_format(ordered_at, '%Y-%m') as order_month,
    round(sum(order_value), 2) as monthly_order_value
from purchase_orders
group by date_format(ordered_at, '%Y-%m')
order by order_month;


/*
============================================================
2.3 average monthly purchase order value
============================================================

this query calculates the average value of individual
purchase orders for each month.

the average is obtained by dividing the total recorded
order value by the number of purchase orders in each
month.

the results help identify months where individual
purchase orders had relatively higher or lower values.

this also allows comparison between monthly order
volume and average order value.
*/

select
    date_format(ordered_at, '%Y-%m') as order_month,
    count(*) as total_orders,
    round(sum(order_value), 2) as total_order_value,
    round(avg(order_value), 2) as avg_order_value
from purchase_orders
group by date_format(ordered_at, '%Y-%m')
order by order_month;


/*
============================================================
2.4 purchase order value by status
============================================================

this query groups purchase orders by their status and
calculates the number of orders, total recorded order
value and average order value for each category.

the results help examine how the recorded procurement
value is distributed across received, partial, open
and cancelled purchase orders.

note:
the recorded order value is not necessarily the amount
already paid or the final procurement expenditure.
cancelled and open orders are also included in this
analysis.
*/

select
    status,
    count(*) as total_orders,
    round(sum(order_value), 2) as total_order_value,
    round(avg(order_value), 2) as avg_order_value
from purchase_orders
group by status
order by total_order_value desc;


/*
============================================================
2.5 annual purchase order value by status
============================================================

this query groups purchase orders by year and status.

it calculates the number of orders and total recorded
order value for each status within each year.

the results help identify changes in procurement activity
and order status distribution over time.

this also makes it possible to compare the recorded
value of received, partial, open and cancelled orders
across the three years.
*/

select
    year(ordered_at) as order_year,
    status,
    count(*) as total_orders,
    round(sum(order_value), 2) as total_order_value,
    round(avg(order_value), 2) as avg_order_value
from purchase_orders
group by
    year(ordered_at),
    status
order by
    order_year,
    total_order_value desc;
    
    
/*
============================================================
2.6 annual procurement performance summary
============================================================

this query summarizes annual purchasing activity by
calculating the total number of purchase orders,
total recorded order value and average order value.

the results provide a consolidated view of procurement
volume and value across the three years.

this summary helps compare changes in order frequency
with changes in recorded procurement value.
*/

select
    year(ordered_at) as order_year,
    count(*) as total_orders,
    round(sum(order_value), 2) as total_order_value,
    round(avg(order_value), 2) as avg_order_value
from purchase_orders
group by year(ordered_at)
order by order_year;