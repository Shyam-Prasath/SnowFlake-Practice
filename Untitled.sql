use role data_engingeer;
use warehouse de_warehouse;
use database snowflake_sample_data;
use schema tpch_sf1;
show tables;
select * from orders limit 10;

---------
use database hxw_project_db;
create schema myschema;

create table table1 (id numeric, name varchar, salary numeric);

-------------

use role data_engingeer;
use database hxw_project_db;
use schema myschema;

create or replace stage my_azure_stage url = '/datalake' CREDENTIALS =(azure_sas_token='');

list @my_azure_stage;

select $1 from @my_azure_stage limit 10;

create table my_lineitems
like
SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.LINEITEM;
 
select * from my_lineitems;

copy into my_lineitems from @my_azure_stage;

select * from my_lineitems limit 100;

select * from HXW_PROJECT_DB.INFORMATION_SCHEMA.LOAD_HISTORY;

select count(*) from my_lineitems;

desc stage my_azure_stage;

------------

create or replace stage my_azure_stage1 url = '/customer-datalake' CREDENTIALS =(azure_sas_token='');

list @my_azure_stage1;

select $1 from @my_azure_stage1 limit 10;

create table my_customer (
Customer_ID numeric,
Customer_Name varchar,
Customer_Email varchar,
Customer_City varchar,
Customer_State varchar,
Customer_DOB date
);

create file format my_csv_format type=csv field_delimiter = "|" skip_header=1;

copy into my_customer from @my_azure_stage1 file_format=my_csv_format;

select * from my_customer;

--------------------

create table my_customer1( Customer_ID numeric, Customer_Name varchar, Customer_Email varchar);

create or replace file format my_csv_format type = csv field_delimiter = '|' skip_header = 1 ERROR_ON_COLUMN_COUNT_MISMATCH = false;

copy into my_customer1 from @my_azure_stage1 file_format = my_csv_format;

select * from my_customer1;

create table my_customer_subset2 (
C_ID numeric,
C_Name varchar,
C_DOB date
);
 
select * from my_customer_subset2;
 
copy into my_customer_subset2
from (select $1,42,$6 from @my_azure_stage1)
file_format = my_csv_format;

select * from my_customer_subset2;

select * from SHYAM_CUSTOMER;

SHOW TABLES LIKE 'SHYAM_CUSTOMER'
IN SCHEMA HXW_PROJECT_DB.MYSCHEMA;

SELECT *
FROM HXW_PROJECT_DB.MYSCHEMA.SHYAM_CUSTOMER;

--------------------

create stage my_azure_stage2
url = ' /datalake'
credentials = (azure_sas_token = ' ');

create table my_new_lineitems like SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.LINEITEM;

list @HXW_PROJECT_DB.MYSCHEMA.my_azure_stage2;

select count(*) from my_new_lineitems;

select * from my_new_lineitems;

------------------------------data loading with handling bad records---------
create stage my_azure_stage3
url = ' /employee-container'
credentials = (azure_sas_token = ' ');
 
list @my_azure_stage3;
 
create or replace table employee (
         first_name string ,
         last_name string ,
         email string ,
         streetaddress string ,
         city string ,
         start_date date
);

copy into employee
from @my_azure_stage3
validation_mode = 'return_errors';

copy into employee
from @my_azure_stage3
on_error = continue;

select count(*) from employee;

select * from employee;

SELECT * FROM TABLE(VALIDATE(employee, JOB_ID => '01c5907f-0001-d527-0000-000f22fea4fd'));
 
create or replace table rejects
as
SELECT * FROM TABLE(VALIDATE(employee, JOB_ID => '01c5907f-0001-d527-0000-000f22fea4fd'));
 
select * from rejects;

create or replace table emp2(
         first_name string ,
         last_name string ,
         email string ,
         streetaddress string ,
         city string ,
         start_date date
);

copy into emp2 from @my_azure_stage3 on_error='continue';

CREATE OR REPLACE TABLE rejects1 AS
SELECT *
FROM TABLE(
    VALIDATE(emp2, JOB_ID => '_last')
);

select * from rejects1;


---part 2----

----------------------using INFER SCHEMA-

create or replace stage my_azure_stage2
url = ' /customer-data'
credentials = (azure_sas_token = ' ');
list @my_azure_stage2;
 
create file format my_custom_csv_infer
type = csv 
field_delimiter = '|'
parse_header= true;
 
-- Query the INFER_SCHEMA function.
SELECT * FROM TABLE (INFER_SCHEMA
        (
            LOCATION=>'@my_azure_stage2', FILE_FORMAT=>'my_custom_csv_infer'
        )
);

--create table using infer schema output as a template---
CREATE TABLE my_customer_table
  USING TEMPLATE (
    SELECT ARRAY_AGG(OBJECT_CONSTRUCT(*))
      FROM TABLE(
        INFER_SCHEMA(
          LOCATION=>'@my_azure_stage2',
          FILE_FORMAT=>'my_custom_csv_infer'
        )
      )
    )
;
 
copy into my_customer_table
from @my_azure_stage2
FILE_FORMAT=my_custom_csv_infer
MATCH_BY_COLUMN_NAME = case_insensitive;

select * from my_customer_table;

--------------------------schema evolution testing-------
create or replace file format my_custom_csv_infer
type = csv 
field_delimiter = '|'
parse_header= true
error_on_column_count_mismatch=false;
 
ALTER TABLE my_customer_table 
SET ENABLE_SCHEMA_EVOLUTION = TRUE;
 
copy into my_customer_table
from @my_azure_stage2
FILE_FORMAT=my_custom_csv_infer
MATCH_BY_COLUMN_NAME = case_insensitive;
 
select * from my_customer_table;



CREATE OR REPLACE FILE FORMAT json_format_ndjson
  TYPE = 'JSON'
  COMPRESSION = 'AUTO'
  STRIP_OUTER_ARRAY = FALSE;

create or replace stage my_azure_json_stage4
url = ' /json-container'
credentials = (azure_sas_token = ' ')
file_format = json_format_ndjson;
 
desc stage my_azure_json_stage4;
 
select $1 from @my_azure_json_stage4;
 
CREATE OR REPLACE TABLE customers_raw (
  column1 VARIANT
);
 
copy into customers_raw
from @my_azure_json_stage4;
 
select * from customers_raw;
 
----------how to query json based table which has data stored in its original form i.e. columnar form only -----------

SELECT 
  column1:customer_id::INT AS c_id,
  column1:first_name::STRING AS first_name,
  column1:last_name::STRING AS last_name,
  column1:email::STRING AS email,
  column1:city::STRING AS city,
  column1:state::STRING AS state,
  column1:is_active::BOOLEAN AS is_active
FROM customers_raw;
 
create or replace view my_json_view
as
SELECT 
  column1:customer_id::INT AS c_id,
  column1:first_name::STRING AS first_name,
  column1:last_name::STRING AS last_name,
  column1:email::STRING AS email,
  column1:city::STRING AS city,
  column1:state::STRING AS state,
  column1:is_active::BOOLEAN AS is_active
FROM customers_raw;
 
select * from my_json_view;
 
----------method 2

CREATE OR REPLACE TABLE customers_structured (
  customer_id INT,
  first_name VARCHAR(100),
  last_name VARCHAR(100),
  email VARCHAR(200),
  phone VARCHAR(20),
  city VARCHAR(100),
  state VARCHAR(50),
  country VARCHAR(50),
  signup_date DATE,
  is_active BOOLEAN
);
 
select * from customers_structured;
 
COPY INTO customers_structured
FROM (
  SELECT 
    $1:customer_id::INT,
    $1:first_name::STRING,
    $1:last_name::STRING,
    $1:email::STRING,
    $1:phone::STRING,
    $1:city::STRING,
    $1:state::STRING,
    $1:country::STRING,
    $1:signup_date::DATE,
    $1:is_active::BOOLEAN
  FROM @my_azure_json_stage4/customers_simple.json
);
 
select * from customers_structured;


 ----------------handling nested json with nested objects and nested array
CREATE OR REPLACE TABLE orders_raw (
  json_data VARIANT
);
 
COPY INTO orders_raw
FROM @my_azure_json_stage4/orders_nested.json;
 
-- View raw nested data
SELECT * FROM orders_raw;
 
---accessing objects and nested object only
-- Extract nested customer (object only) information
SELECT 
  json_data:order_id::INT AS order_id,
  json_data:order_date::DATE AS order_date,
  json_data:customer.customer_id::INT AS customer_id,
  json_data:customer.name::STRING AS customer_name,
  json_data:customer.email::STRING AS customer_email,
  json_data:payment.method::STRING AS payment_method,
  json_data:payment.amount::DECIMAL(10,2) AS payment_amount,
  json_data:payment.status::STRING AS payment_status
FROM orders_raw;
 
---access nested array inside this table-----
SELECT 
  o.json_data:order_id::INT AS order_id,
  o.json_data:order_date::DATE AS order_date,
  myitems.value:product_id::INT AS product_id,
  myitems.value:product_name::STRING AS product_name,
  myitems.value:quantity::INT AS quantity,
  myitems.value:price::DECIMAL(10,2) AS price,
  (myitems.value:quantity::INT * myitems.value:price::DECIMAL(10,2)) AS line_total
FROM orders_raw o,
  LATERAL FLATTEN(input => o.json_data:items) myitems;


CREATE OR REPLACE FILE FORMAT json_format_schema
  TYPE = 'JSON'
  COMPRESSION = 'AUTO'
  STRIP_OUTER_ARRAY = FALSE;

  select * from table(INFER_SCHEMA (
location=>'@my_azure_json_stage4',file_format=> 'json_format_schema'
  ));

CREATE OR REPLACE TABLE my_schema_customer_json
USING TEMPLATE (
    SELECT ARRAY_AGG(OBJECT_CONSTRUCT(*))
    FROM TABLE(
        INFER_SCHEMA(
            LOCATION => '@my_azure_json_stage4',
            FILE_FORMAT => 'json_format_schema'
        )
    )
);

select * from my_schema_customer_json;

copy into my_schema_customer_json from @my_azure_json_stage4/customers_simple.json match_by_column_name= case_sensitive;

select * from my_schema_customer_json;

select * from lineitems_int_t;

PUT file://D:/hxwlocaldata/* @my_int_stage1;

copy into lineitems_int_t from @my_int_stage1;