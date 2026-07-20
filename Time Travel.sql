use database HXW_PROJECT_DB;
create schema time_sch;
use schema time_sch;
 
list @HXW_PROJECT_DB.MYSCHEMA.MY_AZURE_STAGE2;
 
create table customer_t like HXW_PROJECT_DB.MYSCHEMA.MY_CUSTOMER;
alter table customer_t set data_retention_time_in_days = 10;
show tables;
 
show parameters like '%TIMEZONE%';
select current_timestamp();
ALTER SESSION SET TIMEZONE = 'UTC';  

use warehouse de_warehouse;
copy into customer_t
from @HXW_PROJECT_DB.MYSCHEMA.MY_AZURE_STAGE2/generated_customer_data.csv
file_format = HXW_PROJECT_DB.MYSCHEMA.MY_CSV_FORMAT;  --100 rows
 
 
copy into customer_t
from @HXW_PROJECT_DB.MYSCHEMA.MY_AZURE_STAGE2/generated_customer_data2.csv
file_format = HXW_PROJECT_DB.MYSCHEMA.MY_CSV_FORMAT; --112 rows total -212
 
 
copy into customer_t
from @HXW_PROJECT_DB.MYSCHEMA.MY_AZURE_STAGE2/generated_customer_data3.csv
file_format = HXW_PROJECT_DB.MYSCHEMA.MY_CSV_FORMAT;  --103 rows total -315
 
select * from customer_t;
 
delete from customer_t where CUSTOMER_STATE = 'New South Wales';  --54 deleted

select * from customer_t;
 
select * from customer_t at(timestamp => '2026-07-10 05:27:11.599 +0000'::timestamp);
 
--option
select * from customer_t before(statement => '01c59bc7-0001-d527-000f-22fe0001d5ea'); --before the query executed

select * from customer_t at(statement => '01c59bc7-0001-d527-000f-22fe0001d5ea'); --at the moment query executed

-------------Data recovery ---???-------------cloning--
 
 
create TEMPORARY table recovered_tmp
clone
customer_t before(statement => '01c59bc7-0001-d527-000f-22fe0001d5ea'); --moment
 
select * from recovered_tmp;
 
insert into customer_t
select * from recovered_tmp where CUSTOMER_STATE = 'New South Wales';
 
select * from customer_t;

delete from customer_t where CUSTOMER_STATE = 'Queensland'; 

create table recovered_t
as
select * from customer_t before(statement => '01c59be0-0001-d66d-000f-22fe000204a2');
 
select * from recovered_t;

insert into customer_t
select * from recovered_t where CUSTOMER_STATE = 'Queensland';
 
drop table customer_t;

undrop table customer_t;

select * from customer_t;
truncate table customer_t;  

create or replace table customer_t
as
select * from customer_t before(statement => '01c59be9-0001-d527-000f-22fe0001d696');
 
select * from customer_t;