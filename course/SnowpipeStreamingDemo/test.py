import snowflake.connector

conn = snowflake.connector.connect(
    account="TKKGANM-LA17672",
    user="ADMIN",
    private_key_file="rsa_key_new.p8",
    role="ACCOUNTADMIN"
)

cur = conn.cursor()
cur.execute("SELECT CURRENT_USER(), CURRENT_ACCOUNT(), CURRENT_ROLE()")
print(cur.fetchone())

cur.close()
conn.close()

print("Connection Successful!")