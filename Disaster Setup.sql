use role orgadmin;
show accounts;

SELECT SYSTEM$GLOBAL_ACCOUNT_SET_PARAMETER(
    '',
    'ENABLE_ACCOUNT_DATABASE_REPLICATION',
    'true'
);

SELECT SYSTEM$GLOBAL_ACCOUNT_SET_PARAMETER(
    '',
    'ENABLE_ACCOUNT_DATABASE_REPLICATION',
    'true'
);

USE ROLE ACCOUNTADMIN;

CREATE FAILOVER GROUP dr_failover_group
    OBJECT_TYPES =
        DATABASES,
        ROLES,
        USERS,
        WAREHOUSES,
        INTEGRATIONS,
        NETWORK POLICIES,
        RESOURCE MONITORS
    ALLOWED_INTEGRATION_TYPES =
        STORAGE INTEGRATIONS,
        NOTIFICATION INTEGRATIONS,
        API INTEGRATIONS,
        SECURITY INTEGRATIONS
    ALLOWED_DATABASES = AIRBNB, PARKING_DB, PROJECT_DB
    ALLOWED_ACCOUNTS = ;

USE ROLE ACCOUNTADMIN;

CREATE FAILOVER GROUP dr_failover_group
AS REPLICA OF .dr_failover_group;

ALTER FAILOVER GROUP dr_failover_group REFRESH;

create user usadmin
password = 'Password12345678'
default_role = accountadmin
must_change_password = false;

grant role accountadmin to user usadmin;