
/*
============================================================
PROJECT: SUPPLY CHAIN PERFORMANCE AND INVENTORY OPTIMIZATION
FILE: 01_data_validation.sql
============================================================

purpose:
to validate the seven main tables after data import.

validation areas:
1. record counts
2. primary key uniqueness
3. missing values
4. foreign key relationships
5. logical and business rule checks

important:
- this script does not modify or delete any data.
- staging tables are intentionally excluded.
- all checks are performed on the main tables.
*/


use supply_chain_analysis;


/*
============================================================
1. RECORD COUNT VALIDATION
============================================================

compare the imported record counts against the expected
record counts established during the data audit.
*/

select
    'suppliers' as table_name, 
    count(*) as actual_records,
    250 as expected_records,
    case
        when count(*) = 250 then 'pass'
        else 'investigate'
    end as validation_status
from suppliers

union all

select
    'warehouses',
    count(*),
    12,
    case
        when count(*) = 12 then 'pass'
        else 'investigate'
    end
from warehouses

union all

select
    'products',
    count(*),
    2500,
    case
        when count(*) = 2500 then 'pass'
        else 'investigate'
    end
from products

union all

select
    'purchase_orders',
    count(*),
    18000,
    case
        when count(*) = 18000 then 'pass'
        else 'investigate'
    end
from purchase_orders

union all

select
    'purchase_order_lines',
    count(*),
    53967,
    case
        when count(*) = 53967 then 'pass'
        else 'investigate'
    end
from purchase_order_lines

union all

select
    'inventory_opening_balances',
    count(*),
    30000,
    case
        when count(*) = 30000 then 'pass'
        else 'investigate'
    end
from inventory_opening_balances

union all

select
    'inventory_movements',
    count(*),
    138436,
    case
        when count(*) = 138436 then 'pass'
        else 'investigate'
    end
from inventory_movements;


/*
============================================================
2. PRIMARY KEY UNIQUENESS
============================================================

check whether the primary key columns contain duplicate
values.

each primary key should uniquely identify a record.

a result of zero means no duplicate values were found.
*/

select
    count(*) - count(distinct supplier_id) as duplicate_ids
from suppliers;

select
    count(*) - count(distinct warehouse_id) as duplicate_ids
from warehouses;

select
    count(*) - count(distinct product_id) as duplicate_ids
from products;

select
    count(*) - count(distinct purchase_order_id) as duplicate_ids
from purchase_orders;

select
    count(*) - count(distinct purchase_order_line_id) as duplicate_ids
from purchase_order_lines;

select
    count(*) - count(distinct opening_balance_id) as duplicate_ids
from inventory_opening_balances;

select
    count(*) - count(distinct movement_id) as duplicate_ids
from inventory_movements;


/*
============================================================
3. MISSING VALUE VALIDATION
============================================================

check required columns for missing values.

optional columns such as received_at,
purchase_order_line_id and transfer_id are excluded
because blank values are expected in certain records.
*/


-- suppliers

select
    sum(supplier_id is null) as missing_supplier_ids,
    sum(supplier_name is null) as missing_supplier_names,
    sum(country_code is null) as missing_country_codes,
    sum(lead_time_days is null) as missing_lead_times,
    sum(reliability_score is null) as missing_reliability_scores
from suppliers;


-- warehouses

select
    sum(warehouse_id is null) as missing_warehouse_ids,
    sum(warehouse_name is null) as missing_warehouse_names,
    sum(region is null) as missing_regions,
    sum(capacity_units is null) as missing_capacities
from warehouses;


-- products

select
    sum(product_id is null) as missing_product_ids,
    sum(supplier_id is null) as missing_supplier_ids,
    sum(sku is null) as missing_skus,
    sum(category is null) as missing_categories,
    sum(unit_cost is null) as missing_unit_costs,
    sum(reorder_point is null) as missing_reorder_points
from products;


-- purchase_orders

select
    sum(purchase_order_id is null) as missing_purchase_order_ids,
    sum(ordered_at is null) as missing_order_dates,
    sum(expected_at is null) as missing_expected_dates,
    sum(status is null) as missing_statuses,
    sum(supplier_id is null) as missing_supplier_ids,
    sum(warehouse_id is null) as missing_warehouse_ids,
    sum(line_count is null) as missing_line_counts,
    sum(quantity_ordered is null) as missing_ordered_quantities,
    sum(quantity_received is null) as missing_received_quantities,
    sum(order_value is null) as missing_order_values
from purchase_orders;


-- purchase_order_lines

select
    sum(purchase_order_line_id is null) as missing_line_ids,
    sum(purchase_order_id is null) as missing_purchase_order_ids,
    sum(product_id is null) as missing_product_ids,
    sum(quantity_ordered is null) as missing_ordered_quantities,
    sum(quantity_received is null) as missing_received_quantities,
    sum(unit_cost is null) as missing_unit_costs
from purchase_order_lines;


-- inventory_opening_balances

select
    sum(opening_balance_id is null) as missing_balance_ids,
    sum(product_id is null) as missing_product_ids,
    sum(warehouse_id is null) as missing_warehouse_ids,
    sum(balance_date is null) as missing_balance_dates,
    sum(opening_units is null) as missing_opening_units
from inventory_opening_balances;


-- inventory_movements

select
    sum(movement_id is null) as missing_movement_ids,
    sum(product_id is null) as missing_product_ids,
    sum(warehouse_id is null) as missing_warehouse_ids,
    sum(movement_at is null) as missing_movement_dates,
    sum(movement_type is null) as missing_movement_types,
    sum(quantity_change is null) as missing_quantity_changes
from inventory_movements;


/*
============================================================
4. FOREIGN KEY VALIDATION
============================================================

check whether child-table references have matching records
in their respective parent tables.

each query should return zero unmatched records.
*/


-- products -> suppliers

select
    count(*) as unmatched_supplier_references
from products p
left join suppliers s
    on p.supplier_id = s.supplier_id
where s.supplier_id is null;


-- purchase_orders -> suppliers

select
    count(*) as unmatched_supplier_references
from purchase_orders po
left join suppliers s
    on po.supplier_id = s.supplier_id
where s.supplier_id is null;


-- purchase_orders -> warehouses

select
    count(*) as unmatched_warehouse_references
from purchase_orders po
left join warehouses w
    on po.warehouse_id = w.warehouse_id
where w.warehouse_id is null;


-- purchase_order_lines -> purchase_orders

select
    count(*) as unmatched_purchase_order_references
from purchase_order_lines pol
left join purchase_orders po
    on pol.purchase_order_id = po.purchase_order_id
where po.purchase_order_id is null;


-- purchase_order_lines -> products

select
    count(*) as unmatched_product_references
from purchase_order_lines pol
left join products p
    on pol.product_id = p.product_id
where p.product_id is null;


-- inventory_opening_balances -> products

select
    count(*) as unmatched_product_references
from inventory_opening_balances iob
left join products p
    on iob.product_id = p.product_id
where p.product_id is null;


-- inventory_opening_balances -> warehouses

select
    count(*) as unmatched_warehouse_references
from inventory_opening_balances iob
left join warehouses w
    on iob.warehouse_id = w.warehouse_id
where w.warehouse_id is null;


-- inventory_movements -> products

select
    count(*) as unmatched_product_references
from inventory_movements im
left join products p
    on im.product_id = p.product_id
where p.product_id is null;


-- inventory_movements -> warehouses

select
    count(*) as unmatched_warehouse_references
from inventory_movements im
left join warehouses w
    on im.warehouse_id = w.warehouse_id
where w.warehouse_id is null;


-- inventory_movements -> purchase_order_lines
-- null purchase_order_line_id values are expected.

select
    count(*) as unmatched_purchase_order_line_references
from inventory_movements im
left join purchase_order_lines pol
    on im.purchase_order_line_id = pol.purchase_order_line_id
where im.purchase_order_line_id is not null
  and pol.purchase_order_line_id is null;


/*
============================================================
5. PURCHASE ORDER VALIDATION
============================================================

check date consistency, quantity consistency
and order value.
*/


-- expected date should not be earlier than order date

select
    count(*) as invalid_order_dates
from purchase_orders
where expected_at < ordered_at;


-- received date should not be earlier than order date

select
    count(*) as invalid_received_dates
from purchase_orders
where received_at < ordered_at;


-- received quantity should not exceed ordered quantity

select
    count(*) as invalid_order_quantities
from purchase_orders
where quantity_received > quantity_ordered;


-- negative order values

select
    count(*) as negative_order_values
from purchase_orders
where order_value < 0;


-- inspect status and received date consistency

select
    status,
    count(*) as total_orders,
    sum(received_at is null) as orders_without_received_date,
    sum(received_at is not null) as orders_with_received_date
from purchase_orders
group by status
order by status;


/*
============================================================
6. PURCHASE ORDER LINE VALIDATION
============================================================

check quantity and unit cost consistency.
*/


-- received quantity should not exceed ordered quantity

select
    count(*) as invalid_quantity_records
from purchase_order_lines
where quantity_received > quantity_ordered;


-- unit cost should be greater than zero

select
    count(*) as invalid_unit_costs
from purchase_order_lines
where unit_cost <= 0;


-- inspect purchase order line quantities

select
    min(quantity_ordered) as minimum_ordered_quantity,
    max(quantity_ordered) as maximum_ordered_quantity,
    min(quantity_received) as minimum_received_quantity,
    max(quantity_received) as maximum_received_quantity
from purchase_order_lines;


/*
============================================================
7. SUPPLIER AND WAREHOUSE VALIDATION
============================================================

check whether supplier and warehouse values fall
within reasonable ranges.
*/


-- supplier lead time

select
    count(*) as invalid_lead_times
from suppliers
where lead_time_days <= 0;


-- supplier reliability score should be between 0 and 1

select
    count(*) as invalid_reliability_scores
from suppliers
where reliability_score < 0
   or reliability_score > 1;


-- warehouse capacity should be positive

select
    count(*) as invalid_warehouse_capacities
from warehouses
where capacity_units <= 0;


/*
============================================================
8. PRODUCT VALIDATION
============================================================

check product costs and reorder points.
*/


select
    count(*) as invalid_product_costs
from products
where unit_cost <= 0;


select
    count(*) as invalid_reorder_points
from products
where reorder_point < 0;


/*
============================================================
9. INVENTORY OPENING BALANCE VALIDATION
============================================================

check for duplicate product, warehouse and balance date
combinations.

the unique constraint should already prevent duplicates.
this query independently checks the data.
*/


select
    product_id,
    warehouse_id,
    balance_date,
    count(*) as duplicate_records
from inventory_opening_balances
group by
    product_id,
    warehouse_id,
    balance_date
having count(*) > 1;


-- inspect opening stock quantities

select
    min(opening_units) as minimum_opening_units,
    max(opening_units) as maximum_opening_units,
    sum(opening_units) as total_opening_units
from inventory_opening_balances;


/*
============================================================
10. INVENTORY MOVEMENT VALIDATION
============================================================

check whether movement quantities and reference fields
are consistent with each movement type.
*/


-- inspect movement type distribution

select
    movement_type,
    count(*) as total_records,
    sum(quantity_change > 0) as positive_movements,
    sum(quantity_change < 0) as negative_movements,
    sum(quantity_change = 0) as zero_movements
from inventory_movements
group by movement_type
order by movement_type;


-- receipts should have positive quantities and a purchase
-- order line reference

select
    count(*) as invalid_receipt_records
from inventory_movements
where movement_type = 'receipt'
  and (
      quantity_change <= 0
      or purchase_order_line_id is null
  );


-- sales should have negative quantities and no purchase
-- order line reference

select
    count(*) as invalid_sale_records
from inventory_movements
where movement_type = 'sale'
  and (
      quantity_change >= 0
      or purchase_order_line_id is not null
  );


-- adjustments should have nonzero quantities and no
-- purchase order line reference

select
    count(*) as invalid_adjustment_records
from inventory_movements
where movement_type = 'adjustment'
  and (
      quantity_change = 0
      or purchase_order_line_id is not null
  );


-- transfers should have nonzero quantities, a transfer ID
-- and no purchase order line reference

select
    count(*) as invalid_transfer_records
from inventory_movements
where movement_type = 'transfer'
  and (
      quantity_change = 0
      or transfer_id is null
      or purchase_order_line_id is not null
  );


-- identify unexpected movement types

select distinct
    movement_type
from inventory_movements
where movement_type not in (
    'receipt',
    'sale',
    'adjustment',
    'transfer'
);


/*
============================================================
11. INVENTORY TRANSFER VALIDATION
============================================================

each transfer should contain two matching movement records:
one negative movement from the source warehouse and one
positive movement into the destination warehouse.

the quantities should balance to zero for each transfer
and product combination.
*/


-- identify transfers that do not have exactly two records

select
    transfer_id,
    count(*) as movement_records
from inventory_movements
where movement_type = 'transfer'
group by transfer_id
having count(*) <> 2;


-- identify transfers whose quantities do not balance

select
    transfer_id,
    product_id,
    count(*) as movement_records,
    sum(quantity_change) as net_quantity_change
from inventory_movements
where movement_type = 'transfer'
group by
    transfer_id,
    product_id
having sum(quantity_change) <> 0;


-- identify transfers involving the same warehouse

select
    transfer_id,
    product_id,
    count(distinct warehouse_id) as warehouse_count
from inventory_movements
where movement_type = 'transfer'
group by
    transfer_id,
    product_id
having count(distinct warehouse_id) <> 2;


/*
============================================================
END OF DATA VALIDATION SCRIPT
============================================================

review all query results before proceeding to analysis.

investigate any unexpected results and document findings
where necessary.

the staging tables will be retained until validation
is completed.
*/
