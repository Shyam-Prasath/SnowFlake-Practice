use role data_engingeer;
use warehouse de_warehouse;
use database hxw_project_db;
create schema tables_schema;
use schema tables_schema;

create stage my_azure_stage1
url = ' /ext-data-container'
credentials = (azure_sas_token = ' ');
 
list @my_azure_stage1;

----------------------Method 1
CREATE EXTERNAL TABLE ext_lineitems_t
  with location=@my_azure_stage1
  auto_refresh = false
  file_format = (type = csv);
 
select * from ext_lineitems_t limit 10;
 
select
value:c1::INT AS ORDERKEY,
value:c2::INT AS PARTKEY,
value:c3::INT AS SUPPKEY
from ext_lineitems_t limit 10;
 
-------------------Method 2
CREATE or replace EXTERNAL TABLE ext_lineitems_t
(
        ORDERKEY number AS (value:c1::number),
        PARTKEY number AS (value:c2::number),
        SUPPKEY number AS (value:c3::number),
        LINENUMBER number AS (value:c4::number),
        QTY number AS (value:c5::number),
        PRICE number AS (value:c6::number)
)
  with location=@my_azure_stage1
  auto_refresh = false
  file_format = (type = csv);
 

select * from ext_lineitems_t limit 10;
select orderkey, partkey,suppkey from ext_lineitems_t limit 50;

alter external table ext_lineitems_t REFRESH;

create or replace stage my_azure_stage2
url = ' /customer-data'
credentials = (azure_sas_token = ' ');


list @my_azure_stage2;

CREATE or Replace EXTERNAL TABLE ext_lineitems_t1
  with location=@my_azure_stage2
  auto_refresh = false
  file_format = (type = csv skip_header=1);


CREATE OR REPLACE EXTERNAL TABLE ext_lineitems_t2
WITH LOCATION = @my_azure_stage2
AUTO_REFRESH = FALSE
FILE_FORMAT = customer_pipe_format;

CREATE OR REPLACE EXTERNAL TABLE ext_lineitems_t3
(
    CUSTOMER_ID NUMBER AS (VALUE:c1::NUMBER),
    CUSTOMER_NAME VARCHAR AS (VALUE:c2::VARCHAR),
    CUSTOMER_EMAIL VARCHAR AS (VALUE:c3::VARCHAR),
    CUSTOMER_CITY VARCHAR AS (VALUE:c4::VARCHAR),
    CUSTOMER_STATE VARCHAR AS (VALUE:c5::VARCHAR),
    CUSTOMER_DOB DATE AS (VALUE:c6::DATE)
)
WITH LOCATION = @my_azure_stage2
AUTO_REFRESH = FALSE
FILE_FORMAT = customer_pipe_format;

SELECT * FROM ext_lineitems_t1 LIMIT 10;

SELECT * FROM ext_lineitems_t2 LIMIT 10;

SELECT
    CUSTOMER_ID,
    CUSTOMER_NAME,
    CUSTOMER_EMAIL,
    CUSTOMER_CITY,
    CUSTOMER_STATE,
    CUSTOMER_DOB
FROM ext_lineitems_t3
LIMIT 10;

CREATE OR REPLACE TEMPORARY TABLE temp_lineitems AS
SELECT
    CUSTOMER_ID,
    CUSTOMER_NAME,
    CUSTOMER_EMAIL,
    CUSTOMER_CITY,
    CUSTOMER_STATE,
    CUSTOMER_DOB
FROM ext_lineitems_t3
WHERE 1 = 0;

CREATE OR REPLACE TEMPORARY TABLE temp_employee AS
SELECT * FROM myschema.employee;

select * from temp_employee;

create or replace stage my_azure_stage3
url = ' /practice-data'
credentials = (azure_sas_token = ' ');

list @my_azure_stage3;

CREATE OR REPLACE EXTERNAL TABLE banking_data_csv
WITH LOCATION = @my_azure_stage3
AUTO_REFRESH = FALSE
FILE_FORMAT = (
    TYPE = CSV FIELD_DELIMITER = '|'
    SKIP_HEADER = 1
);

CREATE OR REPLACE EXTERNAL TABLE banking_data_json
WITH LOCATION = @my_azure_stage3
AUTO_REFRESH = FALSE
FILE_FORMAT = (
    TYPE = JSON strip_outer_array=TRUE
);

select * from banking_data_json;

select * from 
banking_data_csv;