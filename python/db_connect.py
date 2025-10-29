import psycopg2
from psycopg2 import sql
from config import DB_CONFIG


def connect_to_db():
    try:
        connection = psycopg2.connect(**DB_CONFIG)
        print("PostgreSQL Database connection successful!")
        return connection
    except Exception as e:
        print("Error connecting to PostgreSQL:", e)
        return None

# Test the connection
if __name__ == "__main__":
    conn = connect_to_db()
    if conn:
        conn.close()
