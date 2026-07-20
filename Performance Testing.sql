use role accountadmin;

create warehouse testing_wh
warehouse_size = 'X-SMALL'
auto_suspend = 60;

use warehouse testing_wh;
alter warehouse testing_wh suspend;
alter session set USE_CACHED_RESULT = FALSE;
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

--X-SMALL - 
--SMALL   -
--MEDIUM  -

drop 