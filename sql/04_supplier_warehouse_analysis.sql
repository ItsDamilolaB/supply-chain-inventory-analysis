/*
============================================================
FILE: 04_supplier_warehouse_analysis.sql

PURPOSE:
analyze supplier performance and warehouse operations
using procurement, supplier and inventory data.

============================================================
*/

/*
============================================================
1.1 supplier performance overview
============================================================

this query summarizes procurement activity
and supplier characteristics for each supplier.

it examines purchase order volumes, recorded order
values, order statuses, lead times and reliability scores.

*/

select
    s.supplier_id,
    s.supplier_name,
    s.country_code,
    s.lead_time_days,
    s.reliability_score,

    count(po.purchase_order_id) as total_purchase_orders,

    sum(po.order_value) as total_order_value,

    round(avg(po.order_value), 2) as average_order_value,

    sum(case when po.status = 'received' then 1 else 0 end)
        as received_orders,

    sum(case when po.status = 'partial' then 1 else 0 end)
        as partial_orders,

    sum(case when po.status = 'open' then 1 else 0 end)
        as open_orders,

    sum(case when po.status = 'cancelled' then 1 else 0 end)
        as cancelled_orders

from suppliers s

left join purchase_orders po
    on s.supplier_id = po.supplier_id

group by
    s.supplier_id,
    s.supplier_name,
    s.country_code,
    s.lead_time_days,
    s.reliability_score

order by total_purchase_orders desc;


/*
============================================================
1.2 supplier order fulfilment analysis
============================================================

this query evaluates supplier fulfilment using
actual ordered and received quantities.

only received and partial purchase orders are included
to avoid treating open and cancelled orders as
failed deliveries.

*/

select
    s.supplier_id,
    s.supplier_name,

    count(distinct po.purchase_order_id) as total_orders,

    sum(pol.quantity_ordered) as total_quantity_ordered,

    sum(pol.quantity_received) as total_quantity_received,

    sum(pol.quantity_ordered - pol.quantity_received)
        as outstanding_quantity,

    round(
        sum(pol.quantity_received) * 100.0 /
        nullif(sum(pol.quantity_ordered), 0),
        2
    ) as fulfilment_rate_percentage

from suppliers s

join purchase_orders po
    on s.supplier_id = po.supplier_id

join purchase_order_lines pol
    on po.purchase_order_id = pol.purchase_order_id

where po.status in ('received', 'partial')

group by
    s.supplier_id,
    s.supplier_name

order by fulfilment_rate_percentage asc;


/*
/*
============================================================
2.1 warehouse opening inventory overview
============================================================

this query calculates the total opening inventory
held by each warehouse.

*/

select
    w.warehouse_id,
    w.warehouse_name,
    w.region,
    w.capacity_units,

    coalesce(sum(ob.opening_units), 0)
        as opening_inventory

from warehouses w

left join inventory_opening_balances ob
    on w.warehouse_id = ob.warehouse_id

group by
    w.warehouse_id,
    w.warehouse_name,
    w.region,
    w.capacity_units

order by opening_inventory desc;


/*
============================================================
2.2 warehouse inventory movement and estimated closing stock
============================================================

opening balances and inventory movements are aggregated
separately before joining to prevent duplicated totals.

estimated closing stock =
opening inventory + net inventory movement.

*/

select
    w.warehouse_id,
    w.warehouse_name,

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
    on w.warehouse_id = m.warehouse_id

order by estimated_closing_inventory desc;