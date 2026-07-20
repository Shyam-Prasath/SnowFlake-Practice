"""
Banking demo using Snowflake Streaming Ingest SDK (High Performance).
"""

from datetime import datetime
import uuid
import os
import random
import time

os.environ["SS_LOG_LEVEL"] = "warn"

from snowflake.ingest.streaming import StreamingIngestClient

MAX_ROWS = 100
DATABASE = "BANKING_RT"
SCHEMA = "RAW"
TABLE = "RAW_CC_TRANSACTIONS"
PIPE = f"{TABLE}-STREAMING"

MERCHANTS = ["Amazon","Flipkart","Reliance Digital","DMart","BigBasket"]
CITIES = ["Hyderabad","Mumbai","Bengaluru","Delhi"]
CHANNELS = ["POS","ATM","ONLINE"]
START_TRANSACTION_ID = 200

def main():
    print("Starting Snowpipe Streaming Banking Demo...")

    with StreamingIngestClient(
        client_name=f"BANKING_CLIENT_{uuid.uuid4()}",
        db_name=DATABASE,
        schema_name=SCHEMA,
        pipe_name=PIPE,
        profile_json="profile.json"
    ) as client:

        print("Streaming client created successfully.")

        with client.open_channel(f"BANKING_CHANNEL_{uuid.uuid4()}")[0] as channel:

            print(f"Channel opened: {channel.channel_name}")

            for i in range(1, MAX_ROWS + 1):

                row = {
                    "TRANSACTION_ID": START_TRANSACTION_ID + i,
                    "CARD_NUMBER": f"411111111111{random.randint(1000,9999)}",
                    "CUSTOMER_ID": random.randint(1001,1100),
                    "MERCHANT_ID": random.randint(501,520),
                    "MERCHANT_NAME": random.choice(MERCHANTS),
                    "TERMINAL_ID": f"POS{random.randint(1,50):03}",
                    "CHANNEL": random.choice(CHANNELS),
                    "TRANSACTION_AMOUNT": round(random.uniform(100,5000),2),
                    "CURRENCY": "INR",
                    "CITY": random.choice(CITIES),
                    "COUNTRY": "India",
                    "TRANSACTION_TS": datetime.now(),
                    "STATUS": random.choice(["APPROVED","DECLINED"])
                }

                channel.append_row(row, str(i))

                if i % 10 == 0:
                    print(f"Ingested {i} rows...")

                time.sleep(1)

            print("Waiting for commit...")

            def all_rows_committed(token):
                return token is not None and int(token) >= MAX_ROWS

            channel.wait_for_commit(all_rows_committed, timeout_seconds=120)

            status = channel.get_channel_status()

            print("Streaming completed successfully.")
            print(f"Committed Offset : {status.latest_committed_offset_token}")
            print(f"Rows Inserted    : {status.rows_inserted_count}")
            print(f"Rows Errored     : {status.rows_error_count}")

            if status.rows_error_count > 0:
                print(f"Last Error       : {status.last_error_message}")

if __name__ == "__main__":
    main()
