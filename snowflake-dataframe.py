from snowflake.snowpark import Session
from snowflake.snowpark import Row
from snowflake.snowpark.types import IntegerType, StringType, StructType, StructField

connection_parameters = {
    "account": "",
    "user": "",
    "password": "",
    "role": "",
    "warehouse": "",
    "database": "",
    "schema": "",
}

new_session = Session.builder.configs(connection_parameters).create()
print(new_session)
print("Session created successfully!")
df1 = new_session.create_dataframe([1, 2, 3, 4]).to_df("a")
df2 = new_session.create_dataframe([[1, 2, 3, 4]], schema=["a", "b", "c", "d"])
df2.show()
df1.show()
df3 = new_session.create_dataframe([Row(a=1, b=2, c=3, d=4)])
df3.show()
schema = StructType([StructField("a", IntegerType()), StructField("b", StringType())])
df4 = new_session.create_dataframe([[1, "snow"], [3, "flake"]], schema)
df4.show()
new_session.close()