/*
===============================================================================
DDL Script: Create Gold Views
===============================================================================
Script Purpose:
    This script creates views for the Gold layer in the data warehouse. 
    The Gold layer represents the final dimension and fact tables (Star Schema)

    Each view performs transformations and combines data from the Silver layer 
    to produce a clean, enriched, and business-ready dataset.

Usage:
    - These views can be queried directly for analytics and reporting.
===============================================================================
*/

USE DataWarehouse;

--=========================================================================================================
						--Building Customers Dimension Table
--=========================================================================================================

IF OBJECT_ID ('gold.dim_customers', 'V') IS NOT NULL
	DROP VIEW gold.dim_customers;

GO

CREATE VIEW gold.dim_customers AS 

SELECT
	 ROW_NUMBER() OVER (ORDER BY ci.cst_id) AS customer_key --Assigning Surrigate Key via WF. Another way to create is DDL statement - 'customer_key INT IDENTITY (1,1)'
	,ci.cst_id AS customer_id
	,ci.cst_key AS customer_number
	,ci.cst_firstname AS first_name
	,ci.cst_lastname AS last_name
	,cl.cntry AS country
	,ci.cst_marital_status AS marital_status
	,CASE 
		WHEN ci.cst_gndr != 'n/a' THEN ci.cst_gndr     --CRM (ci) is Master Source for Customer Data
		ELSE COALESCE(cz.gen, 'n/a')
	 END AS gender
	,cz.bdate AS birth_date
	,ci.cst_create_date AS create_date
	--,ROW_NUMBER() OVER (PARTITION BY ci.cst_id ORDER BY ci.cst_id) AS rn --Checking Duplicate Rows in Data
FROM silver.crm_cust_info ci
LEFT OUTER JOIN silver.erp_CUST_AZ12 cz
	ON ci.cst_key = cz.cid
LEFT OUTER JOIN silver.erp_LOC_A101 cl 
	ON ci.cst_key = cl.cid
;

GO

--=========================================================================================================
						--Building Products Dimension Table
--=========================================================================================================
IF OBJECT_ID('gold.dim_products', 'V') IS NOT NULL
	DROP VIEW gold.dim_products;	

GO

CREATE VIEW gold.dim_products AS 
SELECT 
	 ROW_NUMBER() OVER (ORDER BY pn.prd_key) AS product_key  --Assigning Surrigate Key via WF. Another way to create is DDL statement - 'customer_key INT IDENTITY (1,1)'
	,pn.prd_id AS product_id
	,pn.prd_key AS product_number
	,pn.prd_nm AS product_name
	,pn.cat_id AS category_id
	,pc.cat  AS category
	,pc.subcat AS sub_category
	,pc.maintenance AS maintenance
	,pn.prd_cost AS product_cost
	,pn.prd_line AS product_line
	,pn.prd_start_dt AS product_start_date
	--,pn.prd_end_dt
	--,ROW_NUMBER() OVER (PARTITION BY pn.prd_key ORDER BY pn.prd_end_dt ASC) AS rn   --Checking Duplicate Rows in Data
FROM silver.crm_prd_info pn 
LEFT OUTER JOIN silver.erp_PX_CAT_G1V2 pc 
	ON pn.cat_id = pc.id
WHERE pn.prd_end_dt IS NULL --Filter out all Historical Data. If there is End Date that means Product is Active
;

GO

--=========================================================================================================
						--Building Sales Deatils Fact Table
--=========================================================================================================
--Use the Dimension Surrogate Keys instead of ID's to easily connect Fact Table with Dimension Tables.

IF OBJECT_ID('gold.fact_sales', 'V') IS NOT NULL
	DROP VIEW gold.fact_sales;
GO

CREATE  VIEW gold.fact_sales AS 
SELECT 
	 sd.sls_ord_num AS order_number
	,pr.product_id    --Surrogate Key we created for gold.dim_products
	,cu.customer_key  --Surrogate Key we created for gold.dim_customers
	--,sd.sls_prd_key
	--,pr.product_name
	--,sd.sls_cust_id
	,sd.sls_order_dt AS order_date
	,sd.sls_ship_dt AS shipping_date
	,sd.sls_due_dt AS due_date
	,sd.sls_sales AS sales
	,sd.sls_quantity AS quantity
	,sd.sls_price AS price
	--,ROW_NUMBER() OVER (PARTITION BY sd.sls_ord_num ORDER BY sd.sls_order_dt) AS rn
FROM silver.crm_sales_details sd
LEFT OUTER JOIN gold.dim_products pr
	ON sd.sls_prd_key = pr.product_number --Alias product_number given to sls_prd_key in gold.dim_products
LEFT OUTER JOIN gold.dim_customers cu 
ON sd.sls_cust_id = cu.customer_id  --Alias customer_id given to cst_id in gold.dim_product 
;

GO
