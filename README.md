# Supply Chain Performance and Inventory Optimization Analysis

## Project Overview

This project focuses on analyzing supply chain operations, inventory management, and data quality using a supply chain dataset.

The goal is to understand how data analysis can help identify inventory issues, evaluate operational performance, and support better business decisions.

**Project Status:** In Progress

## Objectives

- Audit the dataset to identify missing values, duplicates, inconsistent data types, and unusual values.
- Develop a data dictionary describing the dataset's tables, columns, and business meanings.
- Document data quality issues, their potential impact, and the proposed treatment for each issue.
- Analyze procurement, inventory, supplier, and warehouse performance using SQL.
- Develop interactive Power BI dashboards to communicate findings and recommendations.

## Tools and Technologies

- **Microsoft Excel:** Data auditing, data profiling, and documentation.
- **MySQL:** Database management, data validation, and SQL analysis.
- **Power BI:** Data visualization and dashboard development.
- **GitHub:** Project documentation and version control.

## Planned Deliverables

1. Data audit workbook (`data_audit.xlsx`)
2. Data dictionary (`data_dictionary.xlsx`)
3. Data quality log (`data_quality_log.xlsx`)
4. SQL database setup, validation, and analysis scripts.
5. Reusable SQL views for Power BI.
6. Power BI dashboard and business recommendations.

## Project Workflow

1. Understand the business context and dataset structure.
2. Audit the original data without modifying it.
3. Create the data dictionary and document data quality issues.
4. Prepare and validate the data for analysis.
5. Import the data into MySQL.
6. Perform procurement, inventory, supplier, and warehouse analysis using SQL.
7. Create reusable SQL views for Power BI.
8. Build interactive dashboards and communicate actionable insights.

## Data Quality Approach

The original dataset was preserved during the initial audit. Identified issues were documented before cleaning and transformation decisions were made.

Data preparation and validation were carried out with consideration for the meaning of the data and the business context. Original source files were kept separate from the prepared data.

## Expected Outcome

The project aims to demonstrate practical skills in data auditing, data documentation, data preparation, database management, SQL analysis, business intelligence, and communicating data-driven recommendations.

## Current Progress and Next Steps

The project has progressed through data auditing, documentation, data preparation, MySQL database development, and SQL-based supply chain analysis.

### Completed

**Data Auditing and Documentation**
- Created the GitHub repository and established the project folder structure.
- Completed preliminary audits of all eight source files.
- Examined data structures, record counts, missing values, duplicate identifiers, data types, value ranges, and relationships between tables.
- Validated all 12,067 inventory transfer IDs, confirming that each transfer has two corresponding records with matching products, different warehouses, and a net quantity change of zero.
- Validated the `line_count` values for all 18,000 purchase orders against the actual records in `purchase_order_lines.csv`. All counts matched.
- Identified data-quality issues and fields requiring further clarification, including undocumented currencies and measurement units.
- Created and reviewed the following documentation workbooks:
  - `data_audit.xlsx`
  - `data_dictionary.xlsx`
  - `data_quality_log.xlsx`

**Data Preparation and MySQL**
- Prepared the data for analysis while preserving the original source files.
- Created the MySQL database `supply_chain_analysis`.
- Imported all seven source tables successfully.
- Completed SQL validation checks covering record counts, duplicate identifiers, missing required values, relationships, quantity consistency, inventory movements, and transfer records.

**SQL Analysis**
- Completed procurement analysis, including purchase order trends, order values, and order statuses.
- Completed inventory analysis, including opening balances, inventory movements, estimated closing stock, and reorder-point comparisons.
- Completed supplier performance analysis, including order volumes, quantity fulfilment, outstanding quantities, and supplier reliability.
- Completed warehouse performance analysis, including opening inventory, net movements, and estimated closing inventory.
- Created and tested four reusable SQL views for Power BI:
  - `vw_procurement_overview`
  - `vw_supplier_performance`
  - `vw_inventory_overview`
  - `vw_warehouse_performance`
- Committed the completed SQL scripts to the GitHub repository.

### Current Stage

**Power BI Dashboard Development**

### Next Steps

1. Connect Power BI Desktop to the MySQL database.
2. Import the four SQL views.
3. Develop interactive dashboards covering procurement, supplier performance, inventory, and warehouse performance.
4. Document key findings, business insights, and recommendations.
5. Publish the final project documentation and dashboard screenshots to GitHub.

---

*Note: Original source data and prepared datasets are maintained separately and are not included in the public GitHub repository.*
