import pandas as pd
import numpy as np
import os

# ---------- CONFIG ----------
input_dir = "../data/raw"   # Folder where all CSVs are located
output_dir = "../data/processed"
os.makedirs(output_dir, exist_ok=True)

# ---------- FILES ----------
files = {
    "brands": "brands.csv",
    "categories": "categories.csv",
    "customers": "customers.csv",
    "order_items": "order_items.csv",
    "orders": "orders.csv",
    "products": "products.csv",
    "staffs": "staffs.csv",
    "stocks": "stocks.csv",
    "stores": "stores.csv"
}

# ---------- HELPER FUNCTIONS ----------
def clean_columns(df):
    df.columns = (
        df.columns.str.strip()
        .str.lower()
        .str.replace(" ", "_")
        .str.replace("-", "_")
    )
    return df

def basic_clean(df):
    df = df.drop_duplicates()
    df = df.replace(["N/A", "na", "NaN", "", "NULL", "None"], np.nan)
    return df

def clean_numeric(df, cols):
    for col in cols:
        if col in df.columns:
            df[col] = pd.to_numeric(df[col], errors="coerce")
    return df

def clean_dates(df, cols):
    for col in cols:
        if col in df.columns:
            df[col] = pd.to_datetime(df[col], errors="coerce")
    return df

def save_df(df, name):
    df.to_csv(f"{output_dir}/{name}_cleaned.csv", index=False)

# ---------- LOAD & CLEAN DATA ----------
cleaned = {}

# Brands
df = pd.read_csv(os.path.join(input_dir, files["brands"]))
df = clean_columns(df)
df = basic_clean(df)
cleaned["brands"] = df
save_df(df, "brands")

# Categories
df = pd.read_csv(os.path.join(input_dir, files["categories"]))
df = clean_columns(df)
df = basic_clean(df)
cleaned["categories"] = df
save_df(df, "categories")

# Customers
df = pd.read_csv(os.path.join(input_dir, files["customers"]))
df = clean_columns(df)
df = basic_clean(df)
df = clean_dates(df, ["created_at", "updated_at"])
cleaned["customers"] = df
save_df(df, "customers")

# Order Items
df = pd.read_csv(os.path.join(input_dir, files["order_items"]))
df = clean_columns(df)
df = basic_clean(df)
df = clean_numeric(df, ["order_id", "item_id", "product_id", "quantity", "list_price", "discount"])
cleaned["order_items"] = df
save_df(df, "order_items")

# Orders
df = pd.read_csv(os.path.join(input_dir, files["orders"]))
df = clean_columns(df)
df = basic_clean(df)
df = clean_dates(df, ["order_date", "required_date", "shipped_date"])
df = clean_numeric(df, ["order_id", "customer_id", "store_id", "staff_id"])
cleaned["orders"] = df
save_df(df, "orders")

# Products
df = pd.read_csv(os.path.join(input_dir, files["products"]))
df = clean_columns(df)
df = basic_clean(df)
df = clean_numeric(df, ["product_id", "brand_id", "category_id", "model_year", "list_price"])
cleaned["products"] = df
save_df(df, "products")

# Staffs
df = pd.read_csv(os.path.join(input_dir, files["staffs"]))
df = clean_columns(df)
df = basic_clean(df)
df = clean_dates(df, ["hire_date"])
cleaned["staffs"] = df
save_df(df, "staffs")

# Stocks
df = pd.read_csv(os.path.join(input_dir, files["stocks"]))
df = clean_columns(df)
df = basic_clean(df)
df = clean_numeric(df, ["store_id", "product_id", "quantity"])
cleaned["stocks"] = df
save_df(df, "stocks")

# Stores
df = pd.read_csv(os.path.join(input_dir, files["stores"]))
df = clean_columns(df)
df = basic_clean(df)
cleaned["stores"] = df
save_df(df, "stores")

# ---------- RELATIONAL VALIDATION ----------
print("\n🔍 Validating foreign key relationships...")

missing_fk = {}

# Check foreign key integrity
if "products" in cleaned and "brands" in cleaned:
    missing_fk["products_brand"] = cleaned["products"][~cleaned["products"]["brand_id"]
        .isin(cleaned["brands"]["brand_id"])]

if "products" in cleaned and "categories" in cleaned:
    missing_fk["products_category"] = cleaned["products"][~cleaned["products"]["category_id"]
        .isin(cleaned["categories"]["category_id"])]

if "orders" in cleaned and "customers" in cleaned:
    missing_fk["orders_customer"] = cleaned["orders"][~cleaned["orders"]["customer_id"]
        .isin(cleaned["customers"]["customer_id"])]

if "orders" in cleaned and "stores" in cleaned:
    missing_fk["orders_store"] = cleaned["orders"][~cleaned["orders"]["store_id"]
        .isin(cleaned["stores"]["store_id"])]

if "orders" in cleaned and "staffs" in cleaned:
    missing_fk["orders_staff"] = cleaned["orders"][~cleaned["orders"]["staff_id"]
        .isin(cleaned["staffs"]["staff_id"])]

if "order_items" in cleaned and "orders" in cleaned:
    missing_fk["order_items_order"] = cleaned["order_items"][~cleaned["order_items"]["order_id"]
        .isin(cleaned["orders"]["order_id"])]

if "order_items" in cleaned and "products" in cleaned:
    missing_fk["order_items_product"] = cleaned["order_items"][~cleaned["order_items"]["product_id"]
        .isin(cleaned["products"]["product_id"])]

# Save invalid relationships
for k, v in missing_fk.items():
    if not v.empty:
        v.to_csv(f"{output_dir}/invalid_{k}.csv", index=False)
        print(f"⚠️  Invalid foreign key entries found in {k}, saved to invalid_{k}.csv")

print("\n✅ Data cleaning completed successfully!")
print(f"Cleaned CSVs are saved in: {output_dir}/")
