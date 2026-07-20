
#Banking Operations Dashboard using Streamlit in Snowflake
import streamlit as st
from snowflake.snowpark.context import get_active_session
session = get_active_session()

st.set_page_config(page_title="Banking Dashboard", layout="wide")

st.title("🏦 Banking Operations Dashboard")

st.markdown("Search and investigate credit card transactions.")

st.sidebar.header("Search Filters")

customer_id = st.sidebar.number_input(
    "Customer ID",
    min_value=0,
    value=0,
    step=1
)

city = st.sidebar.selectbox(
    "City",
    [
        "All",
        "Hyderabad",
        "Mumbai",
        "Delhi",
        "Chennai",
        "Bangalore"
    ]
)

status = st.sidebar.selectbox(
    "Transaction Status",
    [
        "All",
        "SUCCESS",
        "FAILED",
        "PENDING"
    ]
)

min_amount = st.sidebar.number_input(
    "Minimum Transaction Amount",
    min_value=0,
    value=0
)

if st.sidebar.button("Search Transactions"):

    query = """
    SELECT
        TRANSACTION_ID,
        CUSTOMER_ID,
        MERCHANT_NAME,
        TRANSACTION_AMOUNT,
        CITY,
        STATUS,
        TRANSACTION_TS
    FROM BANKING_RT.CURATED.CC_TRANSACTIONS
    WHERE 1=1
    """

    if customer_id > 0:
        query += f" AND CUSTOMER_ID = {customer_id}"

    if city != "All":
        query += f" AND CITY = '{city}'"

    if status != "All":
        query += f" AND STATUS = '{status}'"

    query += f" AND TRANSACTION_AMOUNT >= {min_amount}"

    query += " ORDER BY TRANSACTION_AMOUNT DESC"

    df = session.sql(query).to_pandas()

    st.subheader("📊 Dashboard Summary")

    col1, col2, col3 = st.columns(3)

    col1.metric(
        "Transactions",
        len(df)
    )

    if len(df) > 0:

        col2.metric(
            "Total Amount",
            f"₹ {df['TRANSACTION_AMOUNT'].sum():,.2f}"
        )

        col3.metric(
            "Highest Transaction",
            f"₹ {df['TRANSACTION_AMOUNT'].max():,.2f}"
        )

    else:

        col2.metric("Total Amount", "₹ 0")

        col3.metric("Highest Transaction", "₹ 0")

    st.subheader("Transaction Details")

    st.dataframe(
        df,
        use_container_width=True
    )

    csv = df.to_csv(index=False)

    st.download_button(
        label="📥 Download Report",
        data=csv,
        file_name="bank_transactions.csv",
        mime="text/csv"
    )