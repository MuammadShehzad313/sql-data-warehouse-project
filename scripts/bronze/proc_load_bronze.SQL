/*
==============================================================================================
Stored Procedure: Load Bronze Layer (Source -> Bronze)
==============================================================================================

Script Purpose: 
	This stored procedure load data into the 'bronze' schema from external CSV files.
	It performs the following actions:
	- Truncating the bronze table before loading data.
	- Uses r=the 'BULK INSERT' command to load the data from CSV files to bronze layer.

Parameter: None

Usage example: EXEC bronze.load_sp_bronze

*/

CREATE OR ALTER PROCEDURE bronze.load_sp_bronze AS 

BEGIN
	DECLARE @v_start_time DATETIME, @v_end_time DATETIME, @v_batch_start_time DATETIME, @v_batch_end_time DATETIME
	BEGIN TRY
		SET @v_batch_start_time = GETDATE();
		PRINT '===============================================================================';
		PRINT 'Loading Bronze Layer';
		PRINT '===============================================================================';

		PRINT '-------------------------------------------------------------------------------';
		PRINT 'Loading CRM Tables';
		PRINT '-------------------------------------------------------------------------------';
	
		SET @v_start_time = GETDATE();	
		PRINT '>> Truncating Table: bronze.crm_cust_info'
		TRUNCATE TABLE bronze.crm_cust_info;

		PRINT '>> Inserting Data into: bronze.crm_cust_info'
		BULK INSERT bronze.crm_cust_info
		FROM 'C:\sql-data-warehouse-project\datasets\source_crm\cust_info.csv'
		WITH (
			   FIRSTROW = 2            --Specfying to SQL to start from 2nd row 
			  ,FIELDTERMINATOR = ','   --The delimeter on which we need to seperate columns
			  ,TABLOCK				   --Locks the table at time of Bulk insert
			 );		
		SET @v_end_time = GETDATE();
		PRINT '>> Load Durration: ' + CAST(DATEDIFF(SECOND, @v_start_time, @v_end_time) AS VARCHAR) + ' seconds';
		PRINT '>> --------------- ';


		SET @v_start_time = GETDATE();
		PRINT '>> Truncating Table: bronze.crm_prd_info'
		TRUNCATE TABLE bronze.crm_prd_info;

		PRINT '>> Inserting Data into: bronze.crm_prd_info'
		BULK INSERT bronze.crm_prd_info
		FROM 'C:\sql-data-warehouse-project\datasets\source_crm\prd_info.csv'
		WITH (
			   FIRSTROW = 2            --Specfying to SQL to start from 2nd row 
			  ,FIELDTERMINATOR = ','   --The delimeter on which we need to seperate columns
			  ,TABLOCK				   --Locks the table at time of Bulk insert
			 );
		SET @v_end_time = GETDATE();
		PRINT '>> Load Durration: ' + CAST(DATEDIFF(SECOND, @v_start_time, @v_end_time) AS VARCHAR) + ' seconds';
		PRINT '>> --------------- ';
	
		SET @v_start_time = GETDATE();
		PRINT '>> Truncating Table: bronze.crm_sales_details'
		TRUNCATE TABLE bronze.crm_sales_details;
	
		PRINT '>> Inserting Data into: bronze.crm_sales_details'
		BULK INSERT bronze.crm_sales_details
		FROM 'C:\sql-data-warehouse-project\datasets\source_crm\sales_details.csv'
		WITH (
			   FIRSTROW = 2            --Specfying to SQL to start from 2nd row 
			  ,FIELDTERMINATOR = ','   --The delimeter on which we need to seperate columns
			  ,TABLOCK				   --Locks the table at time of Bulk insert
			 );	 
		SET @v_end_time = GETDATE();
		PRINT '>> Load Durration: ' + CAST(DATEDIFF(SECOND, @v_start_time, @v_end_time) AS VARCHAR) + ' seconds';
		PRINT '>> --------------- ';

		PRINT '-------------------------------------------------------------------------------';
		PRINT 'Loading CRM Tables';
		PRINT '-------------------------------------------------------------------------------';
	
	    SET @v_start_time = GETDATE();
		PRINT '>> Truncating Table: bronze.erp_CUST_AZ12'
		TRUNCATE TABLE bronze.erp_CUST_AZ12;

		PRINT '>> Inserting Data into: bronze.erp_CUST_AZ12'
		BULK INSERT bronze.erp_CUST_AZ12
		FROM 'C:\sql-data-warehouse-project\datasets\source_erp\CUST_AZ12.csv'
		WITH (
			   FIRSTROW = 2            --Specfying to SQL to start from 2nd row 
			  ,FIELDTERMINATOR = ','   --The delimeter on which we need to seperate columns
			  ,TABLOCK				   --Locks the table at time of Bulk insert
			 );
		SET @v_end_time = GETDATE();
		PRINT '>> Load Durration: ' + CAST(DATEDIFF(SECOND, @v_start_time, @v_end_time) AS VARCHAR) + ' seconds';
		PRINT '>> --------------- ';
		
		SET @v_start_time = GETDATE();
		PRINT '>> Truncating Table: bronze.erp_LOC_A101'
		TRUNCATE TABLE bronze.erp_LOC_A101;

		PRINT '>> Inserting Data into: bronze.erp_LOC_A101'
		BULK INSERT bronze.erp_LOC_A101
		FROM 'C:\sql-data-warehouse-project\datasets\source_erp\LOC_A101.csv'
		WITH (
			   FIRSTROW = 2            --Specfying to SQL to start from 2nd row 
			  ,FIELDTERMINATOR = ','   --The delimeter on which we need to seperate columns
			  ,TABLOCK				   --Locks the table at time of Bulk insert
			 );
		SET @v_end_time = GETDATE();
		PRINT '>> Load Durration: ' + CAST(DATEDIFF(SECOND, @v_start_time, @v_end_time) AS VARCHAR) + ' seconds';
		PRINT '>> --------------- ';


		SET @v_start_time = GETDATE();
		PRINT '>> Truncating Table: bronze.erp_PX_CAT_G1V2'
		TRUNCATE TABLE bronze.erp_PX_CAT_G1V2;

		PRINT '>> Inserting Data into: bronze.erp_PX_CAT_G1V2'
		BULK INSERT bronze.erp_PX_CAT_G1V2
		FROM 'C:\sql-data-warehouse-project\datasets\source_erp\PX_CAT_G1V2.csv'
		WITH (
			   FIRSTROW = 2            --Specfying to SQL to start from 2nd row 
			  ,FIELDTERMINATOR = ','   --The delimeter on which we need to seperate columns
			  ,TABLOCK				   --Locks the table at time of Bulk insert
			 );
		SET @v_end_time = GETDATE();
		PRINT '>> Load Durration: ' + CAST(DATEDIFF(SECOND, @v_start_time, @v_end_time) AS VARCHAR) + ' seconds';
		PRINT '>> --------------- ';
		
		SET @v_batch_end_time = GETDATE()
		PRINT '========================================'
		PRINT 'Loading Bronze Layer is Completed';
		PRINT '		>> Total Load Durration: ' + CAST(DATEDIFF(SECOND, @v_batch_start_time, @v_batch_end_time) AS VARCHAR) + ' seconds';
		PRINT '========================================'
		
	END TRY
	BEGIN CATCH
	PRINT '=================================================================================';
	PRINT 'ERROR OCCURRED DURING LOADING BRONZE LAYER';
	PRINT 'Error Message' + ERROR_MESSAGE ();
	PRINT 'Error Number' + CAST(ERROR_NUMBER () AS VARCHAR);
	PRINT 'Error Severity' + CAST(ERROR_SEVERITY() AS VARCHAR); --11–16 indicates user-correctable errors like syntax, missing tables, or conversion failures, while 17+ indicates hardware or resource issues
	PRINT 'Error State' + CAST(ERROR_STATE() AS VARCHAR);
	PRINT 'Error Line:' + CAST(ERROR_LINE() AS NVARCHAR);
	PRINT 'Error Procedure' + ERROR_PROCEDURE();
	PRINT '=================================================================================';
	END CATCH
END
