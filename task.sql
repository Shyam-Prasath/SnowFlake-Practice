use database hxw_project_db;

use warehouse de_warehouse;

create schema tasks_sch;
use schema tasks_sch;
 
CREATE TABLE EMPLOYEES(EMPLOYEE_NAME VARCHAR DEFAULT 'Instructor',
                       LOAD_DATE_TIME timestamp);
 
                       
CREATE OR REPLACE TASK EMPLOYEES_TASK
  WAREHOUSE = DE_WAREHOUSE
  SCHEDULE = '1 MINUTE'
AS
INSERT INTO EMPLOYEES(LOAD_DATE_TIME) VALUES(CURRENT_TIMESTAMP);
 
select * from EMPLOYEES;
 
show tasks;
 
alter task EMPLOYEES_TASK resume;
 
select *
  from table(information_schema.task_history())
  order by scheduled_time;

select * from EMPLOYEES;

alter task EMPLOYEES_TASK resume;

alter task EMPLOYEES_TASK suspend;

-----------------task tree----
CREATE or replace TABLE EMPLOYEES(EMPLOYEE_NAME VARCHAR DEFAULT 'Instructor',LOAD_DATE_TIME timestamp);
 
                       
CREATE OR REPLACE TASK EMPLOYEES_TASK
  WAREHOUSE = DE_WAREHOUSE
  SCHEDULE = '1 MINUTE'
AS
INSERT INTO EMPLOYEES(LOAD_DATE_TIME) VALUES(CURRENT_TIMESTAMP);
 
--child
CREATE TABLE EMPLOYEES_COPY(EMPLOYEE_NAME VARCHAR,
                       LOAD_TIME timestamp);
 
CREATE OR REPLACE TASK EMPLOYEES_CHILD_TASK
  WAREHOUSE = DE_WAREHOUSE
  AFTER EMPLOYEES_TASK
AS
INSERT INTO EMPLOYEES_COPY(EMPLOYEE_NAME, LOAD_TIME) SELECT * FROM EMPLOYEES;
 
alter task EMPLOYEES_CHILD_TASK resume;
alter task EMPLOYEES_TASK resume;

--------------------------SCHEDULE BATCH DATA LOADING using TASK with CRON Scheduling-------
select current_timestamp();
ALTER SESSION SET TIMEZONE = 'UTC';

create table my_lineitems_task_table
like SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.LINEITEM;
 
select * from my_lineitems_task_table;

create task data_load_task
WAREHOUSE = DE_WAREHOUSE
SCHEDULE = 'USING CRON 20 10 * * * UTC'
as
copy into my_lineitems_task_table
from @HXW_PROJECT_DB.MYSCHEMA.MY_AZURE_STAGE;


alter task data_load_task resume;

alter task EMPLOYEES_CHILD_TASK suspend;
alter task EMPLOYEES_TASK suspend;

alter task data_load_task suspend;