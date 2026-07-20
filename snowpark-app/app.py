import snowflake
from snowflake.snowpark import Session
from snowflake.snowpark.functions import col,avg,row_number
from snowflake.snowpark.functions import year, current_date
def initiateSession(): 
    connection_parameters = {
            "account": "",
            "user": "",
            "password": "",
            "role": "",
            "warehouse": "",
            "database": "",
            "schema":""
    }
    session = Session.builder.configs(connection_parameters).create()
    return session
session = initiateSession()

df = session.table("NY_PARKING_TABLE")
df.show(10)
df.select("SUMMONS_NUMBER",
            "PLATE_ID",
            "ISSUE_DATE",
            "VEHICLE_MAKE").show()

##Calculate Vehicle Age

df.select("VEHICLE_YEAR",(year(current_date())-df["VEHICLE_YEAR"]).alias("VEHICLE_YEAR")).show()


##find TOYOTA vehicles registered outside NY

df1 = session.table("PARKING_DB.STAGING_SCH.PARKING_NEW")
df1.filter(
    (df1["VEHICLE_MAKE"]=="TOYOT")&
    (df1["REGISTRATION_STATE"]!="NY")
).show()

##No of violations by vehicle make
df.group_by("VEHICLE_MAKE") \
.count()\
.sort("COUNT", ascending=False).show()

df.group_by("VEHICLE_BODY_TYPE") \
.count() \
.sort("COUNT", ascending=False).show()

#oldest vehicle
from snowflake.snowpark.functions import min, max
df.select(
    min("VEHICLE_YEAR")
).show()
 
#Top 10 violation streets
df.group_by("STREET_NAME").count().sort("COUNT",ascending=False).limit(10).show()