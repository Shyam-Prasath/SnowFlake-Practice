from snowflake.snowpark.types import StructField, StructType, IntegerType, StringType, VariantType,DateType
from snowflake.snowpark import Session

connection_parameters = {
    "account": "",
    "user": "",
    "password": "",
    "role": "",
    "warehouse": "",
    "database": "",
    "schema": "",
}

session = Session.builder.configs(connection_parameters).create()

myschema = StructType(
    [StructField("CUSTOMER_ID", IntegerType()),
    StructField("CUSTOMER_NAME", StringType()),
    StructField("CUSTOMER_EMAIL", StringType()),
    StructField("CUSTOMER_CITY", StringType()),
    StructField("CUSTOMER_STATE", StringType()),
    StructField("CUSTOMER_DOB", DateType())
])

session.sql("create or replace stage new_snowpark_stage").collect()
_ = session.file.put(r"D:\hxwlocaldata\customer\*.*", "@new_snowpark_stage")
session.sql("list @new_snowpark_stage").collect()
df_employee = session.read.schema(myschema).options({"field_delimiter": "|", "skip_header": 1}).csv('@new_snowpark_stage')
df_employee.show()

session.sql(
    "list @hxw_project_db.myschema.my_int_stage"
).collect()

df_customer = (
    session.read
    .schema(myschema)
    .options({
        "field_delimiter": "|",
        "skip_header": 1
    })
    .csv("@hxw_project_db.myschema.my_int_stage")
)

df_customer.copy_into_table("customer_snowpark_table_cloud")