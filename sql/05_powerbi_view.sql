/*
============================================================
1. procurement overview
============================================================

provides procurement metrics grouped by year and month
for visualization in power bi.

*/

create or replace view vw_procurement_overview as

select
    year(ordered_at) as order_year,
    month(ordered_at) as order_month,
    date_format(ordered_at, '%Y-%m') as order_period,

    count(*) as total_orders,

    sum(order_value) as total_order_value,

    round(avg(order_value), 2) as average_order_value,

    sum(case when status = 'received' then 1 else 0 end)
        as received_orders,

    sum(case when status = 'partial' then 1 else 0 end)
        as partial_orders,

    sum(case when status = 'open' then 1 else 0 end)
        as open_orders,

    sum(case when status = 'cancelled' then 1 else 0 end)
        as cancelled_orders

from purchase_orders

group by
    year(ordered_at),
    month(ordered_at),
    date_format(ordered_at, '%Y-%m');
    

select *
from vw_procurement_overview
order by order_year, order_month;


/*
============================================================
2. supplier performance
============================================================

summarizes supplier characteristics and actual
purchase order quantity fulfilment.

fulfilment rate is calculated using received quantities
from received and partial purchase orders only.

*/

create or replace view vw_supplier_performance as

select
    s.supplier_id,
    s.supplier_name,
    s.country_code,
    s.lead_time_days,
    s.reliability_score,

    count(distinct po.purchase_order_id) as total_orders,

    coalesce(sum(pol.quantity_ordered), 0)
        as total_quantity_ordered,

    coalesce(sum(pol.quantity_received), 0)
        as total_quantity_received,

    coalesce(
        sum(pol.quantity_ordered - pol.quantity_received), 0
    ) as outstanding_quantity,

    round(
        coalesce(sum(pol.quantity_received), 0) * 100.0 /
        nullif(sum(pol.quantity_ordered), 0),
        2
    ) as fulfilment_rate_percentage

from suppliers s

left join purchase_orders po
    on s.supplier_id = po.supplier_id
    and po.status in ('received', 'partial')

left join purchase_order_lines pol
    on po.purchase_order_id = pol.purchase_order_id

group by
    s.supplier_id,
    s.supplier_name,
    s.country_code,
    s.lead_time_days,
    s.reliability_score;
    

select *
from vw_supplier_performance
order by fulfilment_rate_percentage asc;


/*
============================================================
3. inventory overview
============================================================

provides product-level inventory information.

opening balances and inventory movements are aggregated
separately to prevent duplicated quantities.

*/

create or replace view vw_inventory_overview as

select
    p.product_id,
    p.sku,
    p.category,
    p.unit_cost,
    p.reorder_point,

    coalesce(ob.opening_inventory, 0)
        as opening_inventory,

    coalesce(m.net_movement, 0)
        as net_movement,

    coalesce(ob.opening_inventory, 0) +
    coalesce(m.net_movement, 0)
        as estimated_closing_inventory,

    case
        when coalesce(ob.opening_inventory, 0) +
             coalesce(m.net_movement, 0) <= p.reorder_point
        then 'at_or_below_reorder_point'
        else 'above_reorder_point'
    end as reorder_status

from products p

left join (
    select
        product_id,
        sum(opening_units) as opening_inventory
    from inventory_opening_balances
    group by product_id
) ob
    on p.product_id = ob.product_id

left join (
    select
        product_id,
        sum(quantity_change) as net_movement
    from inventory_movements
    group by product_id
) m
    on p.product_id = m.product_id;
    

select *
from vw_inventory_overview
order by estimated_closing_inventory desc;


/*
============================================================
4. warehouse performance
============================================================

provides warehouse-level inventory information.

opening balances and inventory movements are aggregated
separately to prevent duplicated quantities.

*/

create or replace view vw_warehouse_performance as

select
    w.warehouse_id,
    w.warehouse_name,
    w.region,
    w.capacity_units,

    coalesce(ob.opening_inventory, 0)
        as opening_inventory,

    coalesce(m.net_movement, 0)
        as net_movement,

    coalesce(ob.opening_inventory, 0) +
    coalesce(m.net_movement, 0)
        as estimated_closing_inventory

from warehouses w

left join (
    select
        warehouse_id,
        sum(opening_units) as opening_inventory
    from inventory_opening_balances
    group by warehouse_id
) ob
    on w.warehouse_id = ob.warehouse_id

left join (
    select
        warehouse_id,
        sum(quantity_change) as net_movement
    from inventory_movements
    group by warehouse_id
) m
    on w.warehouse_id = m.warehouse_id;
    
    
select *
from vw_warehouse_performance
order by estimated_closing_inventory desc;
