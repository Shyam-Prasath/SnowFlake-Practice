show databases;
use database snowflake_sample_data;
show schemas;
use schema tpcds_sf100tcl;
show tables;

use warehouse snowflake_learning_wh;
select * from customer;

select * from customer_address;

--- Virtual WAREHOUSE Testing -----

USE SCHEMA snowflake_sample_data.tpcds_sf10tcl;
select store.s_store_id, item.i_item_id, sum(ss_sales_price) ss_sales_price
from store_sales
    ,item
    ,time_dim, store
where ss_sold_time_sk = time_dim.t_time_sk
    and ss_item_sk = item.i_item_sk
    and ss_store_sk = s_store_sk
    and time_dim.t_hour = 8
    and time_dim.t_minute >= 30
    and store.s_store_name = 'ese'
group by store.s_store_id, item.i_item_id;
-- xlarge 1min 11 sec - small 42 sec - Medium  29 sec 
alter warehouse snowflake_learning_wh set warehouse_size = 'Medium';

alter warehouse snowflake_learning_wh suspend;

alter session set USE_CACHED_RESULT = FALSE;

--------------
use role useradmin;

create role data_engingeer;

show roles;

create user de_1
password = 'doe'
default_role = data_engingeer
must_change_password = false;

grant role data_engingeer to user de_1;

grant role data_engingeer to role sysadmin;
-------------
use role sysadmin;

show databases;

create database hxw_project_db;

show databases;

GRANT ALL PRIVILEGES ON DATABASE hxw_project_db TO ROLE data_engingeer;

-----------

use role sysadmin;
 
create warehouse de_warehouse
warehouse_size = 'LARGE'
auto_suspend = 60;
 
show warehouses;
 
grant usage on warehouse de_warehouse to role data_engingeer;

use role sysadmin;
grant create database on account to role data_engingeer;

use role accountadmin;
grant execute task on account to role data_engingeer;