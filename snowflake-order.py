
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
print(session)

df_orders = session.table("SNOWFLAKE_SAMPLE_DATA.TPCH_SF10.ORDERS")
df_orders.show(5)
df_orders.groupBy("O_ORDERSTATUS").avg("O_TOTALPRICE").show()

df_orders_table=df_orders.groupBy("O_ORDERSTATUS").avg("O_TOTALPRICE")
df_orders_table.write.mode("overwrite").save_as_table("orders_saved_table", table_type="transient")