import psycopg2
import pandas as pd
import numpy as np
from config import DB_CONFIG
from db_connect import connect_to_db

# List all CSV files and their corresponding table names

tables_and_files = {
    "brands": "../data/processed/brands_cleaned.csv",
    "categories": "../data/processed/categories_cleaned.csv",
    "products": "../data/processed/products_cleaned.csv",
    "stores": "../data/processed/stores_cleaned.csv",
    "staffs": "../data/processed/staffs_cleaned.csv",
    "customers": "../data/processed/customers_cleaned.csv",
    "orders": "../data/processed/orders_cleaned.csv",
    "order_items": "../data/processed/order_items_cleaned.csv",
    "stocks": "../data/processed/stocks_cleaned.csv"
}


# def load_csv_to_postgres(csv_file, table_name, conn):
#     df = pd.read_csv(csv_file)
#     print(f"Loading {csv_file} ({len(df)} records)...")

#     # Create a cursor
#     cursor = conn.cursor()

#     # Prepare data for insertion
#     columns = list(df.columns)
#     values = [tuple(x) for x in df.to_numpy()]

#     # Build the INSERT query dynamically
#     insert_query = f"INSERT INTO {table_name} ({', '.join(columns)}) VALUES %s"

#     # Use psycopg2’s execute_values for fast bulk insert
#     from psycopg2.extras import execute_values
#     execute_values(cursor, insert_query, values)

#     conn.commit()
#     cursor.close()
#     print(f"Loaded {len(df)} rows into {table_name} successfully!")
def load_csv_to_postgres(csv_file, table_name, conn):
    df = pd.read_csv(csv_file)
    print(f"Loading {csv_file} ({len(df)} records)...")

    # Replace NaN with None (Postgres NULL)
    df = df.replace({np.nan: None})

    # Convert NumPy datatypes to native Python types
    df = df.astype(object)
    
    # Fix boolean conversion for specific table
    if table_name == "staffs" and "active" in df.columns:
        df["active"] = df["active"].astype(bool)

    # Create a cursor
    cursor = conn.cursor()

    # Prepare data for insertion
    columns = list(df.columns)
    values = [tuple(x) for x in df.to_numpy()]

    # Build the INSERT query dynamically
    insert_query = f"INSERT INTO {table_name} ({', '.join(columns)}) VALUES %s ON CONFLICT DO NOTHING"

    from psycopg2.extras import execute_values
    execute_values(cursor, insert_query, values)

    conn.commit()
    cursor.close()
    print(f"Loaded {len(df)} rows into {table_name} successfully!")


def main():
    try:
        conn = connect_to_db()

        for table, file,  in tables_and_files.items():
            load_csv_to_postgres(file, table, conn)

        conn.close()
        print("All CSV files loaded successfully!")

    except Exception as e:
        print("Error:", e)

if __name__ == "__main__":
    main()
