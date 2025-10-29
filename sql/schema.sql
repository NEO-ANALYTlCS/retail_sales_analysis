-- ============================
-- RETAIL SALES DATABASE SCHEMA
-- ============================

CREATE TABLE IF NOT EXISTS brands (
  brand_id SERIAL PRIMARY KEY,
  brand_name VARCHAR(100) NOT NULL
);


CREATE TABLE IF NOT EXISTS categories (
  category_id SERIAL PRIMARY KEY,
  category_name VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS products (
  product_id SERIAL PRIMARY KEY,
  product_name VARCHAR(255) NOT NULL,
  brand_id INT REFERENCES brands(brand_id),
  category_id INT REFERENCES categories(category_id),
  model_year INT,
  list_price DECIMAL(10,2)
);

CREATE TABLE IF NOT EXISTS customers (
  customer_id SERIAL PRIMARY KEY,
  first_name VARCHAR(100),
  last_name VARCHAR(100),
  phone VARCHAR(20),
  email VARCHAR(255),
  street VARCHAR(255),
  city VARCHAR(100),
  state VARCHAR(100),
  zip_code VARCHAR(20)
);

CREATE TABLE IF NOT EXISTS stores (
  store_id SERIAL PRIMARY KEY,
  store_name VARCHAR(255),
  phone VARCHAR(20),
  email VARCHAR(255),
  street VARCHAR(255),
  city VARCHAR(100),
  state VARCHAR(100),
  zip_code VARCHAR(20)
);

CREATE TABLE IF NOT EXISTS staffs (
  staff_id SERIAL PRIMARY KEY,
  first_name VARCHAR(100),
  last_name VARCHAR(100),
  email VARCHAR(255),
  phone VARCHAR(20),
  active BOOLEAN,
  store_id INT REFERENCES stores(store_id),
  manager_id INT
);

CREATE TABLE IF NOT EXISTS orders (
  order_id SERIAL PRIMARY KEY,
  customer_id INT REFERENCES customers(customer_id),
  order_status VARCHAR(50),
  order_date DATE,
  required_date DATE,
  shipped_date DATE,
  store_id INT REFERENCES stores(store_id),
  staff_id INT REFERENCES staffs(staff_id)
);

CREATE TABLE IF NOT EXISTS order_items (
  order_id INT REFERENCES orders(order_id),
  item_id INT,
  product_id INT REFERENCES products(product_id),
  quantity INT,
  list_price DECIMAL(10,2),
  discount DECIMAL(4,2),
  PRIMARY KEY (order_id, item_id)
);

CREATE TABLE IF NOT EXISTS stocks (
  store_id INT REFERENCES stores(store_id),
  product_id INT REFERENCES products(product_id),
  quantity INT,
  PRIMARY KEY (store_id, product_id)
);
