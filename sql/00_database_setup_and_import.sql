/*
============================================================
supply chain performance and inventory optimization analysis
database creation and data import
============================================================

project objective:
to analyze procurement performance, inventory movements,
stock levels, supplier performance and warehouse operations.

database: supply_chain_analysis
sql platform: mysql

important:
- the cleaned csv files are imported through mysql workbench.
- run this script section by section.
- do not rerun insert statements after a successful transfer,
  as this may create duplicate records or primary key errors.
- staging tables are temporary and should be retained until
  all database validation checks have been completed.

*/


/*
============================================================
1. database creation
============================================================
*/

create database supply_chain_analysis;

use supply_chain_analysis;


/*
============================================================
2. warehouses table
============================================================

stores information about the warehouses in the supply chain.

primary key:
- warehouse_id

*/

create table warehouses (
    warehouse_id varchar(10) primary key,
    warehouse_name varchar(100),
    region varchar(50),
    capacity_units int
);


/*
============================================================
3. suppliers table
============================================================

stores supplier information, including their country,
expected procurement lead time and reliability score.

primary key:
- supplier_id

*/

create table suppliers (
    supplier_id varchar(50) primary key,
    supplier_name varchar(255),
    country_code char(2),
    lead_time_days int,
    reliability_score decimal(5,3)
);


/*
============================================================
4. products table
============================================================

stores product information, including product category,
supplier, unit cost and reorder point.

primary key:
- product_id

foreign key:
- supplier_id references suppliers(supplier_id)

the foreign key ensures that each product is associated
with an existing supplier.

*/

create table products (
    product_id varchar(10) primary key,
    supplier_id varchar(10),
    sku varchar(50),
    category varchar(100),
    unit_cost decimal(12,2),
    reorder_point int,

    constraint fk_products_supplier
        foreign key (supplier_id)
        references suppliers(supplier_id)
);


/*
============================================================
5. purchase_orders table
============================================================

stores purchase order information, including order dates,
supplier details, warehouse details, quantities and order value.

primary key:
- purchase_order_id

foreign keys:
- supplier_id references suppliers(supplier_id)
- warehouse_id references warehouses(warehouse_id)

received_at allows null values because open and cancelled
purchase orders may not have a receipt date.

*/

create table purchase_orders (
    purchase_order_id varchar(15) primary key,
    ordered_at date,
    expected_at date,
    received_at date,
    status varchar(20),
    supplier_id varchar(10),
    supplier_country char(2),
    warehouse_id varchar(10),
    warehouse_region varchar(100),
    line_count int,
    quantity_ordered int,
    quantity_received int,
    order_value decimal(14,2),

    constraint fk_purchase_orders_supplier
        foreign key (supplier_id)
        references suppliers(supplier_id),

    constraint fk_purchase_orders_warehouse
        foreign key (warehouse_id)
        references warehouses(warehouse_id)
);


/*
============================================================
6. purchase_order_lines table
============================================================

stores individual product lines belonging to purchase orders.

one purchase order can contain multiple product lines.

primary key:
- purchase_order_line_id

foreign keys:
- purchase_order_id references purchase_orders
- product_id references products

*/

create table purchase_order_lines (
    purchase_order_line_id varchar(15) primary key,
    purchase_order_id varchar(15),
    product_id varchar(10),
    quantity_ordered int,
    quantity_received int,
    unit_cost decimal(12,2),

    constraint fk_pol_purchase_order
        foreign key (purchase_order_id)
        references purchase_orders(purchase_order_id),

    constraint fk_pol_product
        foreign key (product_id)
        references products(product_id)
);


/*
============================================================
7. inventory_opening_balances table
============================================================

stores the opening stock quantity of each product
at each warehouse on a particular date.

primary key:
- opening_balance_id

foreign keys:
- product_id references products
- warehouse_id references warehouses

unique constraint:
- product_id, warehouse_id and balance_date

this prevents duplicate opening balance records for the
same product, warehouse and date.

*/

create table inventory_opening_balances (
    opening_balance_id varchar(20) primary key,
    product_id varchar(10),
    warehouse_id varchar(10),
    balance_date date,
    opening_units int,

    constraint fk_iob_product
        foreign key (product_id)
        references products(product_id),

    constraint fk_iob_warehouse
        foreign key (warehouse_id)
        references warehouses(warehouse_id),

    constraint uq_product_warehouse_date
        unique (product_id, warehouse_id, balance_date)
);


/*
============================================================
8. inventory_movements table
============================================================

records inventory movements such as:
- receipts
- sales
- adjustments
- warehouse transfers

primary key:
- movement_id

foreign keys:
- product_id references products
- warehouse_id references warehouses
- purchase_order_line_id references purchase_order_lines

purchase_order_line_id allows null values because sales,
adjustments and transfers are not directly linked to
purchase order lines.

transfer_id identifies paired warehouse transfer records.
it does not reference a separate transfer table.

*/

create table inventory_movements (
    movement_id varchar(15) primary key,
    product_id varchar(10),
    warehouse_id varchar(10),
    movement_at datetime,
    movement_type varchar(20),
    quantity_change int,
    purchase_order_line_id varchar(15),
    transfer_id varchar(15),

    constraint fk_im_product
        foreign key (product_id)
        references products(product_id),

    constraint fk_im_warehouse
        foreign key (warehouse_id)
        references warehouses(warehouse_id),

    constraint fk_im_purchase_order_line
        foreign key (purchase_order_line_id)
        references purchase_order_lines(purchase_order_line_id)
);


/*
============================================================
9. warehouses data import
============================================================

the warehouses table stores information about the
12 warehouses included in the supply chain dataset.

the table contains:
- 12 records
- warehouse_id as the primary key
- warehouse_name
- region
- capacity_units

the cleaned csv file, warehouses_cleaned.csv,
was successfully imported into mysql workbench.

all 12 records were imported successfully.

the warehouse records are required by other tables,
including purchase_orders, inventory_opening_balances
and inventory_movements.

the following query checks the imported record count
and the number of unique warehouse identifiers.
*/

select
    count(*) as total_records,
    count(distinct warehouse_id) as unique_warehouse_ids,
    count(distinct warehouse_name) as unique_warehouse_names
from warehouses;


/*
============================================================
10. suppliers data import
============================================================

the suppliers table stores information about the
250 suppliers included in the dataset.

the table contains:
- 250 records
- supplier_id as the primary key
- supplier_name
- country_code
- lead_time_days
- reliability_score

the cleaned csv file, suppliers_cleaned.csv,
was successfully imported into mysql workbench.

all 250 records were imported successfully.

supplier information is referenced by the products
and purchase_orders tables.

the following query checks the imported record count
and the number of unique supplier identifiers.
*/

select
    count(*) as total_records,
    count(distinct supplier_id) as unique_supplier_ids,
    count(distinct supplier_name) as unique_supplier_names
from suppliers;


/*
============================================================
11. products data import
============================================================

the products table stores information about the
2,500 products included in the dataset.

the table contains:
- 2,500 records
- product_id as the primary key
- supplier_id as a foreign key referencing suppliers
- sku
- category
- unit_cost
- reorder_point

the cleaned csv file, products_cleaned.csv,
was successfully imported into mysql workbench.

all 2,500 records were imported successfully.

the supplier foreign key ensures that each product
references an existing supplier.

product information is required by purchase_order_lines,
inventory_opening_balances and inventory_movements.

the following query checks the imported record count
and the number of unique product identifiers.
*/

select
    count(*) as total_records,
    count(distinct product_id) as unique_product_ids,
    count(distinct sku) as unique_skus
from products;


/*
============================================================
12. purchase orders data import issue and resolution
============================================================

during the initial import of purchase_orders_cleaned.csv,
mysql workbench returned an incorrect date value error
for the received_at column.

investigation confirmed that:
- received_at was correctly defined as a date column.
- the column allowed null values.
- the csv contained 873 empty received_at fields.
- the import wizard interpreted these empty fields as
  empty strings instead of sql null values.

resolution:
a staging table was created with received_at defined as
varchar(20). this allowed the csv to be imported without
date conversion errors.

the staging table successfully received all 18,000 records.
the empty received_at values were then converted to sql null
during the transfer into the main purchase_orders table.

the partially imported records from the initial attempt
were cleared before the successful staging import.

note: the deletion was a one-time corrective action.
the deletion commands are intentionally not included here
to prevent accidental removal of valid project data.
*/


/*
============================================================
13. purchase orders staging table
============================================================

the staging table temporarily holds imported purchase order
data before it is transferred into the main table.

create table ... like copies the table structure and indexes,
but does not copy foreign key constraints.

received_at is modified to varchar(20) to accommodate
empty date fields during csv import.

*/

create table purchase_orders_staging
like purchase_orders;

alter table purchase_orders_staging
modify received_at varchar(20) null;


/*
============================================================
14. purchase orders staging data verification
============================================================

the following checks were performed after importing
purchase_orders_cleaned.csv into the staging table.

verified results:
- total imported records: 18,000
- blank received_at values: 873
- null received_at values: 0

the main purchase_orders table was also confirmed empty
before transferring the staging records.
*/

select
    count(*) as total_records,
    sum(nullif(trim(received_at), '') is null) as blank_received_at,
    sum(received_at is null) as null_received_at
from purchase_orders_staging;


/*
============================================================
15. transfer data into purchase_orders
============================================================

nullif converts empty received_at strings into sql null.
str_to_date converts valid date strings into mysql dates.

all other columns are transferred directly from the
staging table.
*/

insert into purchase_orders (
    purchase_order_id,
    ordered_at,
    expected_at,
    received_at,
    status,
    supplier_id,
    supplier_country,
    warehouse_id,
    warehouse_region,
    line_count,
    quantity_ordered,
    quantity_received,
    order_value
)
select
    purchase_order_id,
    ordered_at,
    expected_at,
    str_to_date(nullif(trim(received_at), ''), '%Y-%m-%d'),
    status,
    supplier_id,
    supplier_country,
    warehouse_id,
    warehouse_region,
    line_count,
    quantity_ordered,
    quantity_received,
    order_value
from purchase_orders_staging;


/*
============================================================
16. purchase orders transfer verification
============================================================

the transfer was successful.

verified results:
- total records in purchase_orders: 18,000
- null received_at values: 873

this confirms that all purchase order records were
transferred and the missing receipt dates were correctly
represented as sql null values.
*/

select
    count(*) as total_records,
    sum(received_at is null) as null_received_at
from purchase_orders;


/*
the staging table is retained temporarily until all
purchase order data checks have been completed.
*/


/*
============================================================
17. purchase_order_lines data import
============================================================

the purchase_order_lines table stores individual product
lines associated with each purchase order.

each record represents a specific product ordered,
including its ordered quantity, received quantity
and unit cost.

the table contains:
- 53,967 records
- purchase_order_line_id as the primary key
- purchase_order_id as a foreign key referencing
  purchase_orders(purchase_order_id)
- product_id as a foreign key referencing products(product_id)

the cleaned csv file, purchase_order_lines_cleaned.csv,
was successfully imported into mysql workbench.

all 53,967 records were imported successfully.

the foreign key constraints help ensure that each purchase
order line references an existing purchase order and product.

the following query checks the imported record count,
unique line identifiers and number of purchase orders.
*/

select
    count(*) as total_records,
    count(distinct purchase_order_line_id) as unique_line_ids,
    count(distinct purchase_order_id) as unique_purchase_orders
from purchase_order_lines;


/*
============================================================
18. inventory_opening_balances data import
============================================================

the inventory_opening_balances table stores the initial
stock quantities of products across different warehouses.

each record represents the opening stock of a product
at a specific warehouse and balance date.

the table contains:
- 30,000 records
- opening_balance_id as the primary key
- product_id as a foreign key referencing products
- warehouse_id as a foreign key referencing warehouses
- a unique constraint on product_id, warehouse_id
  and balance_date

the cleaned csv file, inventory_opening_balances_cleaned.csv,
was successfully imported into mysql workbench.

all 30,000 records were imported successfully.

the following query checks the imported record count,
unique balance identifiers, products and warehouses.
*/

select
    count(*) as total_records,
    count(distinct opening_balance_id) as unique_balance_ids,
    count(distinct product_id) as unique_products,
    count(distinct warehouse_id) as unique_warehouses
from inventory_opening_balances;


/*
============================================================
19. inventory movements data import issue
============================================================

during the initial import of inventory_movements_cleaned.csv,
mysql workbench returned error 1452 (foreign key constraint
failure) involving purchase_order_line_id.

the purchase_order_line_id column in inventory_movements
references purchase_order_lines(purchase_order_line_id).

the initial import was cancelled after approximately
50,000 records had been processed.

all partially imported records were subsequently deleted.

a staging table was created to investigate the issue
before transferring records into the main table.

the staging table was used because it allows the data
to be imported and investigated before applying the
main table's foreign key constraints.
*/


/*
============================================================
20. inventory movements staging and investigation
============================================================

create table ... like copies the table structure and indexes,
but does not copy foreign key constraints.

this allowed the inventory movements csv to be imported
into the staging table before checking its references.

the staging table successfully received all 138,436 records.
*/

create table inventory_movements_staging
like inventory_movements;


/*
check the total number of imported staging records.
*/

select
    count(*) as total_records
from inventory_movements_staging;


/*
check blank and populated purchase_order_line_id values.

nullif and trim treat both empty strings and
whitespace-only values as blank.
*/

select
    count(*) as total_records,
    sum(nullif(trim(purchase_order_line_id), '') is null) as blank_line_ids,
    sum(nullif(trim(purchase_order_line_id), '') is not null) as populated_line_ids
from inventory_movements_staging;


/*
check whether any populated purchase_order_line_id values
are missing from the purchase_order_lines parent table.
*/

select
    count(*) as unmatched_line_ids
from inventory_movements_staging im
left join purchase_order_lines pol
    on trim(im.purchase_order_line_id) = pol.purchase_order_line_id
where nullif(trim(im.purchase_order_line_id), '') is not null
  and pol.purchase_order_line_id is null;


/*
examine blank and null purchase_order_line_id values
for each movement type.
*/

select
    movement_type,
    count(*) as total_records,
    sum(purchase_order_line_id = '') as empty_strings,
    sum(purchase_order_line_id is null) as null_values
from inventory_movements_staging
group by movement_type
order by movement_type;


/*
investigation findings:

- total records: 138,436
- populated purchase_order_line_id values: 51,369
- blank purchase_order_line_id values: 87,067
- unmatched populated purchase_order_line_id values: 0

blank purchase_order_line_id values by movement type:
- adjustment: 7,492
- receipt: 0
- sale: 55,441
- transfer: 24,134

all 51,369 populated purchase_order_line_id values
matched existing records in purchase_order_lines.

the blank values were expected because sales, adjustments
and transfers are not directly linked to purchase order lines.

the import wizard stored these blank values as empty strings
instead of sql null values.

this caused the foreign key constraint failure during
the original import.

resolution:
nullif(trim(purchase_order_line_id), '') converts empty
or whitespace-only values into sql null during the transfer.

the same treatment is applied to transfer_id to ensure
that blank transfer identifiers are represented as null.

this resolves the foreign key issue without modifying
the original dataset.
*/


/*
============================================================
21. inventory movements data transfer and verification
============================================================

the following statement transfers the staging records
into the main inventory_movements table.

during the transfer:
- empty purchase_order_line_id values are converted to null.
- empty transfer_id values are converted to null.
- populated purchase_order_line_id values are preserved.

all populated purchase_order_line_id values had already
been validated against purchase_order_lines.
*/

insert into inventory_movements (
    movement_id,
    product_id,
    warehouse_id,
    movement_at,
    movement_type,
    quantity_change,
    purchase_order_line_id,
    transfer_id
)
select
    movement_id,
    product_id,
    warehouse_id,
    movement_at,
    movement_type,
    quantity_change,
    nullif(trim(purchase_order_line_id), ''),
    nullif(trim(transfer_id), '')
from inventory_movements_staging;


/*
the transfer was successful.

the following query checks:
- total imported records
- unique movement identifiers
- null purchase_order_line_id values
- null transfer_id values

the expected total record count is 138,436.

the staging table is retained temporarily until all
database validation checks have been completed.
*/

select
    count(*) as total_records,
    count(distinct movement_id) as unique_movement_ids,
    sum(purchase_order_line_id is null) as null_purchase_order_line_ids,
    sum(transfer_id is null) as null_transfer_ids
from inventory_movements;