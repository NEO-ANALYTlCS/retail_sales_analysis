import psycopg2
from config import DB_CONFIG  


def run_sql_script(script_path):
    conn = psycopg2.connect(**DB_CONFIG)
    cur = conn.cursor()
    with open(script_path, 'r') as file:
        sql_script = file.read()
    cur.execute(sql_script)
    conn.commit()
    cur.close()
    conn.close()
    print("Schema created successfully!")

if __name__ == "__main__":
    run_sql_script("../sql/schema.sql")
