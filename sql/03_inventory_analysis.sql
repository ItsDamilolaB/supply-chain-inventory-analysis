use supply_chain_analysis;

/*
============================================================
01. opening inventory overview
============================================================

this section examines the initial inventory position
recorded across all warehouses.

the analysis covers:
- total opening stock
- number of products represented
- number of warehouses represented
- opening stock distribution across warehouses

the objective is to establish a baseline for analysing
subsequent inventory movements.

============================================================
1.1 total opening inventory
============================================================

this query calculates the total opening stock quantity
across all products and warehouses.

it also counts the number of product records and
warehouses represented in the opening balance table.
*/

select
    count(*) as total_balance_records,
    count(distinct product_id) as total_products,
    count(distinct warehouse_id) as total_warehouses,
    sum(opening_units) as total_opening_units
from inventory_opening_balances;


/*
============================================================
1.2 opening inventory by warehouse
============================================================

this query calculates the total opening stock quantity
recorded in each warehouse.

it also counts the number of distinct products held
in each warehouse.

the results help identify warehouses with relatively
high or low opening inventory levels.
*/

select
    warehouse_id,
    count(distinct product_id) as total_products,
    sum(opening_units) as total_opening_units
from inventory_opening_balances
group by warehouse_id
order by total_opening_units desc;


/*
============================================================
1.3 opening inventory by product category
============================================================

this query joins the inventory_opening_balances table
with the products table using product_id.

it groups the opening stock quantities by product
category and calculates the total number of products
and opening inventory units in each category.

the results help identify product categories that
account for larger or smaller portions of opening stock.
*/

select
    p.category,
    count(distinct i.product_id) as total_products,
    sum(i.opening_units) as total_opening_units
from inventory_opening_balances i
join products p
    on i.product_id = p.product_id
group by p.category
order by total_opening_units desc;


/*
============================================================
1.4 opening inventory by warehouse and product category
============================================================

this query joins the inventory_opening_balances table
with the products table to examine opening stock
distribution across warehouses and product categories.

it calculates the total opening stock for each
warehouse-category combination.

the results help identify differences in category
stock distribution between warehouses.
*/

select
    i.warehouse_id,
    p.category,
    sum(i.opening_units) as total_opening_units
from inventory_opening_balances i
join products p
    on i.product_id = p.product_id
group by
    i.warehouse_id,
    p.category
order by
    i.warehouse_id,
    total_opening_units desc;
    

/*
============================================================
1.5 opening inventory value by product category
============================================================

this query joins the inventory_opening_balances table
with the products table to estimate the financial value
of opening inventory by product category.

the estimated inventory value is calculated by
multiplying opening stock quantities by product unit cost.

the results help identify categories with the highest
and lowest estimated opening inventory values.

note:
this is an estimated inventory value based on the
recorded unit costs. it is not necessarily the actual
accounting or selling value of the inventory.
*/

select
    p.category,
    sum(i.opening_units) as total_opening_units,
    round(sum(i.opening_units * p.unit_cost), 2)
        as estimated_opening_inventory_value
from inventory_opening_balances i
join products p
    on i.product_id = p.product_id
group by p.category
order by estimated_opening_inventory_value desc;


/*
============================================================
1.6 total estimated opening inventory value
============================================================

this query calculates the estimated financial value
of all opening inventory across the 12 warehouses.

the calculation multiplies each product's opening
stock quantity by its recorded unit cost.

the objective is to establish the total estimated
opening inventory value as a financial baseline
for subsequent inventory analysis.
*/

select
    sum(i.opening_units) as total_opening_units,
    round(
        sum(i.opening_units * p.unit_cost),
        2
    ) as total_estimated_inventory_value
from inventory_opening_balances i
join products p
    on i.product_id = p.product_id;
    

/*
============================================================
1.7 opening inventory value by warehouse
============================================================

this query joins the inventory_opening_balances table
with the products table to calculate the estimated
opening inventory value held in each warehouse.

the calculation multiplies opening stock quantities
by the corresponding product unit costs.

the results help identify warehouses holding the
highest and lowest estimated inventory values.
*/

select
    i.warehouse_id,
    sum(i.opening_units) as total_opening_units,
    round(
        sum(i.opening_units * p.unit_cost),
        2
    ) as estimated_inventory_value
from inventory_opening_balances i
join products p
    on i.product_id = p.product_id
group by i.warehouse_id
order by estimated_inventory_value desc;


/*
============================================================
02. inventory movement analysis
============================================================

this section examines inventory movements recorded
after the opening inventory balance date.

the analysis covers:
- total inventory movements
- movement distribution by type
- inventory inflows and outflows
- inventory adjustments
- warehouse transfers

the objective is to understand how inventory quantities
change through recorded business activities.

============================================================
2.1 total inventory movements
============================================================

this query counts all inventory movement records
and identifies the number of distinct products
and warehouses involved.

it provides an overview of the movement data
available for analysis.
*/

select
    count(*) as total_movements,
    count(distinct product_id) as total_products,
    count(distinct warehouse_id) as total_warehouses,
    count(distinct movement_type) as movement_types
from inventory_movements;


/*
============================================================
2.2 inventory movements by type
============================================================

this query groups inventory movements by movement type
and counts the number of records in each category.

it also calculates the percentage contribution of
each movement type to total inventory movements.

the results help identify the most frequently recorded
inventory activities.
*/

select
    movement_type,
    count(*) as total_movements,
    round(
        count(*) * 100.0 / sum(count(*)) over (),
        2
    ) as percentage
from inventory_movements
group by movement_type
order by total_movements desc;


/*
============================================================
2.3 inventory inflows and outflows by movement type
============================================================

this query groups inventory movements by movement type
and calculates the total positive and negative
quantity changes.

positive quantity changes represent stock increases,
while negative quantity changes represent stock decreases.

the net quantity change is calculated by adding
the positive and negative quantity changes.

the results help quantify the inventory impact
of each movement type.
*/

select
    movement_type,
    sum(
        case
            when quantity_change > 0
            then quantity_change
            else 0
        end
    ) as total_inflow_units,
    sum(
        case
            when quantity_change < 0
            then abs(quantity_change)
            else 0
        end
    ) as total_outflow_units,
    sum(quantity_change) as net_quantity_change
from inventory_movements
group by movement_type
order by movement_type;


/*
============================================================
2.4 overall inventory movement summary
============================================================

this query calculates the total positive quantity changes,
total negative quantity changes and net quantity change
across all inventory movement records.

it provides a consolidated view of inventory inflows
and outflows across the business.

warehouse transfers are included in the calculation,
but their paired positive and negative quantities
should cancel each other out at business level.
*/

select
    sum(
        case
            when quantity_change > 0
            then quantity_change
            else 0
        end
    ) as total_inflow_units,
    sum(
        case
            when quantity_change < 0
            then abs(quantity_change)
            else 0
        end
    ) as total_outflow_units,
    sum(quantity_change) as net_quantity_change
from inventory_movements;


/*
============================================================
2.5 annual inventory movement summary
============================================================

this query groups inventory movements by calendar year.

it calculates total positive quantity changes,
total negative quantity changes and net quantity
change for each year.

the results help identify annual changes in inventory
activity and stock movement patterns.

warehouse transfers are included, but their paired
quantities should cancel each other out at business level.
*/

select
    year(movement_at) as movement_year,
    sum(
        case
            when quantity_change > 0
            then quantity_change
            else 0
        end
    ) as total_inflow_units,
    sum(
        case
            when quantity_change < 0
            then abs(quantity_change)
            else 0
        end
    ) as total_outflow_units,
    sum(quantity_change) as net_quantity_change
from inventory_movements
group by year(movement_at)
order by movement_year;


/*
============================================================
2.6 annual inventory movements by type
============================================================

this query groups inventory movements by calendar year
and movement type.

it calculates the number of movement records,
total positive quantity changes, total negative
quantity changes and net quantity change.

the results help compare the contribution of each
movement type to annual inventory activity.
*/

select
    year(movement_at) as movement_year,
    movement_type,
    count(*) as total_movements,
    sum(
        case
            when quantity_change > 0
            then quantity_change
            else 0
        end
    ) as total_inflow_units,
    sum(
        case
            when quantity_change < 0
            then abs(quantity_change)
            else 0
        end
    ) as total_outflow_units,
    sum(quantity_change) as net_quantity_change
from inventory_movements
group by
    year(movement_at),
    movement_type
order by
    movement_year,
    movement_type;
    
    
/*
============================================================
2.7 monthly inventory receipts and sales
============================================================

this query groups receipt and sale movements by
calendar month.

it calculates the total units received and sold
during each month.

the results help identify monthly inventory inflow
and sales patterns and periods of higher or lower
stock activity.

adjustments and warehouse transfers are excluded
from this comparison.
*/

select
    date_format(movement_at, '%Y-%m') as movement_month,
    sum(
        case
            when movement_type = 'receipt'
            then quantity_change
            else 0
        end
    ) as units_received,
    sum(
        case
            when movement_type = 'sale'
            then abs(quantity_change)
            else 0
        end
    ) as units_sold,
    sum(
        case
            when movement_type = 'receipt'
            then quantity_change
            when movement_type = 'sale'
            then quantity_change
            else 0
        end
    ) as net_receipt_sales_change
from inventory_movements
group by date_format(movement_at, '%Y-%m')
order by movement_month;


/*
============================================================
2.8 investigation of january 2023 receipt activity
============================================================

the monthly analysis showed that january 2023 had
considerably fewer receipt units than other months.

this query investigates the date range covered by
receipt movements during january 2023.

it calculates the first and last receipt dates,
the number of receipt records and total units received.

the objective is to determine whether the low receipt
quantity may be associated with incomplete date coverage.
*/

select
    min(movement_at) as first_receipt_date,
    max(movement_at) as last_receipt_date,
    count(*) as total_receipt_records,
    sum(quantity_change) as total_units_received
from inventory_movements
where movement_type = 'receipt'
  and movement_at >= '2023-01-01'
  and movement_at < '2023-02-01';
  
  
/*
============================================================
2.9 monthly net inventory change
============================================================

this query calculates monthly inventory inflows,
outflows and net quantity changes from receipts,
sales and adjustments.

warehouse transfers are excluded because their
paired quantities cancel out at business level.

the results help identify months with the highest
and lowest net inventory increases.
*/

select
    date_format(movement_at, '%Y-%m') as movement_month,

    sum(
        case
            when movement_type = 'receipt'
            then quantity_change
            else 0
        end
    ) as units_received,

    sum(
        case
            when movement_type = 'sale'
            then abs(quantity_change)
            else 0
        end
    ) as units_sold,

    sum(
        case
            when movement_type = 'adjustment'
            then quantity_change
            else 0
        end
    ) as net_adjustment_units,

    sum(
        case
            when movement_type in ('receipt', 'sale', 'adjustment')
            then quantity_change
            else 0
        end
    ) as net_inventory_change

from inventory_movements
group by date_format(movement_at, '%Y-%m')
order by movement_month;


/*
============================================================
2.10 inventory movements by product category
============================================================

this query joins inventory_movements with products
to analyse inventory activity by product category.

it calculates total receipts, sales and net quantity
changes for each category.

warehouse transfers are excluded because they
redistribute stock without changing total business
inventory.

the results help identify categories experiencing
the largest inventory increases or decreases.
*/

select
    p.category,

    sum(
        case
            when im.movement_type = 'receipt'
            then im.quantity_change
            else 0
        end
    ) as units_received,

    sum(
        case
            when im.movement_type = 'sale'
            then abs(im.quantity_change)
            else 0
        end
    ) as units_sold,

    sum(
        case
            when im.movement_type in ('receipt', 'sale', 'adjustment')
            then im.quantity_change
            else 0
        end
    ) as net_inventory_change

from inventory_movements im
join products p
    on im.product_id = p.product_id

group by p.category
order by net_inventory_change desc;


/*
============================================================
2.11 inventory movements by warehouse
============================================================

this query groups inventory movements by warehouse
to examine stock inflows and outflows at warehouse level.

it calculates total receipts, sales, net adjustments
and overall net inventory changes for each warehouse.

warehouse transfers are excluded from the net calculation
because they redistribute stock between warehouses.

the results help identify warehouses experiencing
the largest inventory increases or decreases.
*/

select
    im.warehouse_id,

    sum(
        case
            when im.movement_type = 'receipt'
            then im.quantity_change
            else 0
        end
    ) as units_received,

    sum(
        case
            when im.movement_type = 'sale'
            then abs(im.quantity_change)
            else 0
        end
    ) as units_sold,

    sum(
        case
            when im.movement_type = 'adjustment'
            then im.quantity_change
            else 0
        end
    ) as net_adjustment_units,

    sum(
        case
            when im.movement_type in ('receipt', 'sale', 'adjustment')
            then im.quantity_change
            else 0
        end
    ) as net_inventory_change

from inventory_movements im
group by im.warehouse_id
order by net_inventory_change desc;


/*
============================================================
2.12 net inventory movement by warehouse
============================================================

this query calculates the total net quantity change
for each warehouse using all four movement types.

unlike the previous warehouse analysis, this query
includes transfers because they affect the stock
position of individual warehouses.

the results help establish the net stock movement
within each warehouse after receipts, sales,
adjustments and transfers.
*/

select
    warehouse_id,
    sum(
        case
            when quantity_change > 0
            then quantity_change
            else 0
        end
    ) as total_inflow_units,
    sum(
        case
            when quantity_change < 0
            then abs(quantity_change)
            else 0
        end
    ) as total_outflow_units,
    sum(quantity_change) as net_inventory_change
from inventory_movements
group by warehouse_id
order by net_inventory_change desc;


/*
============================================================
2.13 estimated closing inventory by warehouse
============================================================

this query combines opening inventory balances
with all inventory movements to estimate closing
inventory quantities for each warehouse.

all four movement types are included, including
transfers, because transfers affect individual
warehouse stock positions.

the calculation assumes that the opening balances
represent stock at the beginning of the movement period
and that the movement records cover the period
through the final reporting date.
*/

select
    ob.warehouse_id,
    sum(ob.opening_units) as opening_inventory_units,
    sum(coalesce(mv.net_movement_units, 0)) as net_movement_units,
    sum(ob.opening_units) +
        sum(coalesce(mv.net_movement_units, 0))
        as estimated_closing_inventory_units
from inventory_opening_balances ob
left join (
    select
        product_id,
        warehouse_id,
        sum(quantity_change) as net_movement_units
    from inventory_movements
    group by product_id, warehouse_id
) mv
    on ob.product_id = mv.product_id
    and ob.warehouse_id = mv.warehouse_id
group by ob.warehouse_id
order by estimated_closing_inventory_units desc;


/*
============================================================
2.14 inventory movement date coverage
============================================================

this query identifies the earliest and latest
inventory movement timestamps in the dataset.

it helps establish the period covered by the movement
records before treating estimated closing inventory
as a confirmed reporting-date balance.
*/

select
    min(movement_at) as first_movement_date,
    max(movement_at) as last_movement_date,
    count(*) as total_movement_records,
    count(distinct date(movement_at)) as distinct_movement_dates
from inventory_movements;


/*
============================================================
2.15 inventory movements on opening balance date
============================================================

this query examines inventory movements recorded
on 2023-01-01, the same date as the opening balances.

it helps determine whether movements occurred on
the opening balance date and whether their timing
needs to be considered when calculating closing stock.
*/

select
    movement_type,
    count(*) as movement_records,
    sum(quantity_change) as net_quantity_change,
    min(movement_at) as first_movement_time,
    max(movement_at) as last_movement_time
from inventory_movements
where date(movement_at) = '2023-01-01'
group by movement_type
order by movement_type;


/*
============================================================
2.16 opening-date movements by warehouse
============================================================

this query calculates the net inventory movement
recorded in each warehouse on 2023-01-01.

it helps identify how the opening-date movements
affect individual warehouse stock positions.
*/

select
    warehouse_id,
    count(*) as movement_records,
    sum(quantity_change) as net_quantity_change
from inventory_movements
where date(movement_at) = '2023-01-01'
group by warehouse_id
order by net_quantity_change;


/*
============================================================
2.17 estimated closing inventory by product
============================================================

this query combines opening inventory balances
with all recorded inventory movements for each product.

it calculates the estimated closing stock quantity
and estimated inventory value using the recorded
unit cost of each product.

all four movement types are included, including transfers.
*/

select
    p.product_id,
    p.category,
    p.unit_cost,
    sum(ob.opening_units) as opening_inventory_units,
    sum(coalesce(mv.net_movement_units, 0)) as net_movement_units,
    sum(ob.opening_units) +
        sum(coalesce(mv.net_movement_units, 0))
        as estimated_closing_units,
    (sum(ob.opening_units) +
        sum(coalesce(mv.net_movement_units, 0)))
        * p.unit_cost as estimated_closing_value
from products p
join inventory_opening_balances ob
    on p.product_id = ob.product_id
left join (
    select
        product_id,
        warehouse_id,
        sum(quantity_change) as net_movement_units
    from inventory_movements
    group by product_id, warehouse_id
) mv
    on ob.product_id = mv.product_id
    and ob.warehouse_id = mv.warehouse_id
group by
    p.product_id,
    p.category,
    p.unit_cost
order by estimated_closing_units desc
limit 10;


/*
============================================================
2.18 products with the lowest estimated closing stock
============================================================

this query identifies the 10 products with the lowest
estimated closing inventory quantities.

it combines opening balances with all recorded
inventory movements and calculates estimated
closing inventory value using product unit cost.

the results help identify products with potentially
low stock positions.
*/

select
    p.product_id,
    p.category,
    p.unit_cost,
    sum(ob.opening_units) as opening_inventory_units,
    sum(coalesce(mv.net_movement_units, 0)) as net_movement_units,
    sum(ob.opening_units) +
        sum(coalesce(mv.net_movement_units, 0))
        as estimated_closing_units,
    (sum(ob.opening_units) +
        sum(coalesce(mv.net_movement_units, 0)))
        * p.unit_cost as estimated_closing_value
from products p
join inventory_opening_balances ob
    on p.product_id = ob.product_id
left join (
    select
        product_id,
        warehouse_id,
        sum(quantity_change) as net_movement_units
    from inventory_movements
    group by product_id, warehouse_id
) mv
    on ob.product_id = mv.product_id
    and ob.warehouse_id = mv.warehouse_id
group by
    p.product_id,
    p.category,
    p.unit_cost
order by estimated_closing_units asc
limit 10;


/*
============================================================
2.19 estimated closing inventory versus reorder point
============================================================

this query compares estimated business-wide closing
inventory quantities with the reorder points defined
for each product.

products are classified according to whether their
estimated closing stock is below, equal to or above
their reorder point.

the comparison assumes reorder_point applies
across all warehouses for each product.
*/

select
    p.product_id,
    p.category,
    p.reorder_point,
    sum(ob.opening_units) +
        sum(coalesce(mv.net_movement_units, 0))
        as estimated_closing_units,

    (sum(ob.opening_units) +
        sum(coalesce(mv.net_movement_units, 0)))
        - p.reorder_point as stock_above_reorder_point,

    case
        when sum(ob.opening_units) +
             sum(coalesce(mv.net_movement_units, 0))
             < p.reorder_point
            then 'below reorder point'

        when sum(ob.opening_units) +
             sum(coalesce(mv.net_movement_units, 0))
             = p.reorder_point
            then 'at reorder point'

        else 'above reorder point'
    end as stock_status

from products p
join inventory_opening_balances ob
    on p.product_id = ob.product_id

left join (
    select
        product_id,
        warehouse_id,
        sum(quantity_change) as net_movement_units
    from inventory_movements
    group by product_id, warehouse_id
) mv
    on ob.product_id = mv.product_id
    and ob.warehouse_id = mv.warehouse_id

group by
    p.product_id,
    p.category,
    p.reorder_point

order by stock_above_reorder_point asc;


/*
============================================================
2.20 overall inventory status against reorder points
============================================================

this query summarizes the number of products
below, at or above their reorder points.

it provides an overall view of inventory positions
across all 2,500 products.
*/

select
    stock_status,
    count(*) as number_of_products,
    round(
        count(*) * 100.0 /
        (select count(*) from products),
        2
    ) as percentage_of_products
from (
    select
        p.product_id,
        case
            when sum(ob.opening_units) +
                 sum(coalesce(mv.net_movement_units, 0))
                 < p.reorder_point
                then 'below reorder point'

            when sum(ob.opening_units) +
                 sum(coalesce(mv.net_movement_units, 0))
                 = p.reorder_point
                then 'at reorder point'

            else 'above reorder point'
        end as stock_status

    from products p
    join inventory_opening_balances ob
        on p.product_id = ob.product_id

    left join (
        select
            product_id,
            warehouse_id,
            sum(quantity_change) as net_movement_units
        from inventory_movements
        group by product_id, warehouse_id
    ) mv
        on ob.product_id = mv.product_id
        and ob.warehouse_id = mv.warehouse_id

    group by p.product_id, p.reorder_point
) inventory_status
group by stock_status
order by number_of_products desc;

/*
============================================================
2.21 inventory surplus above reorder points
============================================================

this query calculates the total estimated closing
inventory, total reorder point units and the
difference between both quantities across all products.

it also calculates the average stock surplus
per product.
*/

select
    sum(estimated_closing_units) as total_estimated_closing_units,
    sum(reorder_point) as total_reorder_point_units,
    sum(estimated_closing_units - reorder_point)
        as total_stock_above_reorder_points,
    round(
        avg(estimated_closing_units - reorder_point),
        2
    ) as average_stock_surplus_per_product
from (
    select
        p.product_id,
        p.reorder_point,
        sum(ob.opening_units) +
            sum(coalesce(mv.net_movement_units, 0))
            as estimated_closing_units
    from products p
    join inventory_opening_balances ob
        on p.product_id = ob.product_id
    left join (
        select
            product_id,
            warehouse_id,
            sum(quantity_change) as net_movement_units
        from inventory_movements
        group by product_id, warehouse_id
    ) mv
        on ob.product_id = mv.product_id
        and ob.warehouse_id = mv.warehouse_id
    group by p.product_id, p.reorder_point
) inventory_summary;