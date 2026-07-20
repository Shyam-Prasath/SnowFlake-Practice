-- Data sharing setup with managed reader account
-- Co-authored with CoCo
use role accountadmin;

create share my_share;

grant usage on database banking_rt to share my_share;

grant usage on schema banking_rt.curated to share my_share;

grant select on table banking_rt.curated.cc_transactions to share my_share;

grant usage on schema banking_rt.mart to share my_share;

use schema BANKING_RT.MART;

CREATE OR REPLACE secure VIEW VW_RAW_CC_TRANSACTIONS AS
SELECT *
FROM BANKING_RT.RAW.RAW_CC_TRANSACTIONS;

show views;

grant select on view BANKING_RT.MART.VW_RAW_CC_TRANSACTIONS to share my_share;

---we will create a new READER Snowflake Account-------------
---

CREATE MANAGED ACCOUNT deloitte_account
ADMIN_NAME = deloitteadmin, 
ADMIN_PASSWORD = 'Password12345678',
TYPE = READER;

-- Run this to get the account locator for your reader account:
SHOW MANAGED ACCOUNTS;

-- Use the 'locator' value from the result above in place of <account_locator>
ALTER SHARE MY_SHARE
ADD ACCOUNTS = <account_locator>
SHARE_RESTRICTIONS = FALSE;


show accounts;