use database hxw_project_db;

create schema clones_sch;
use schema clones_sch;
 
create table emp_clone
clone
HXW_PROJECT_DB.MYSCHEMA.EMPLOYEE;

use warehouse de_warehouse;
 
select * from emp_clone;
 
update emp_clone
set city = 'Delhi'
where city = 'Prague';
 
 
alter table 
HXW_PROJECT_DB.CLONES_SCH.EMP_CLONE
SWAP WITH
HXW_PROJECT_DB.MYSCHEMA.EMPLOYEE;
 
select * from HXW_PROJECT_DB.MYSCHEMA.EMPLOYEE;

create database cloned_hxw_db clone hxw_project_db;