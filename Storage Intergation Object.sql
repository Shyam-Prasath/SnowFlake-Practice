use role accountadmin;

create storage integration my_azure_snowflake_integration type = external_stage storage_provider=azure enabled=true azure_tenant_id="65087c47-0017-4258-8086-72832006d566"
storage_allowed_locations=('/<container>');

desc integration my_azure_snowflake_integration;