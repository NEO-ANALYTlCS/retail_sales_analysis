# Retail Sales & Inventory Intelligence System

## Project Summary

The **Retail Sales & Inventory Intelligence System** is a complete data analytics project designed to analyze and optimize the operations of a retail company selling **mobile phones and laptops**. The project integrates **Excel, SQL, Python, and Power BI** to build an end-to-end analytical pipeline covering data cleaning, database design, data loading, business intelligence, and dashboard visualization.

---

## Project Objectives

* Analyze sales performance by store, staff, product, and region.
* Identify top-selling products, profitable categories, and customer preferences.
* Optimize inventory management and identify slow-moving items.
* Measure staff productivity and sales contribution.
* Understand customer purchase patterns and retention behavior.
* Build interactive dashboards for real-time decision-making.

---

## Project Workflow

### **Phase 1 — Excel (Data Preprocessing)**

* Imported 9 raw CSV datasets (Orders, Order Items, Customers, Stores, Staffs, Stocks, Products, Brands, Categories).
* Cleaned data for missing values, duplicates, and inconsistent formats.
* Standardized column names and verified key relationships.
* Exported clean datasets ready for database loading.

### **Phase 2 — SQL (Database Management)**

* Created a normalized **PostgreSQL** database schema using `schema.sql`.
* Established relationships between sales and production tables.
* Imported cleaned data into SQL via Python scripts.
* Verified referential integrity and data accuracy.

### **Phase 3 — Python (ETL Automation)**

* Used `pandas`, `numpy`, and `psycopg2` for automation.
* Cleaned, transformed, and loaded data into PostgreSQL.
* Validated relationships programmatically.
* Created scripts for reusable ETL workflows.

### **Phase 4 — SQL Analytics**

* Generated analytical queries for business insights:

  * Sales revenue, order count, and average order value.
  * Product, brand, and category performance.
  * Store and staff productivity analysis.
  * Inventory turnover and stock efficiency.
  * Customer segmentation (RFM Analysis) and CLV insights.

### **Phase 5 — Power BI (Visualization)**

* Connected Power BI directly to PostgreSQL.
* Built DAX measures for KPIs such as:

  * Total Sales, Total Orders, Average Order Value, Total Customers.
* Designed interactive dashboards with:

  * Sales by Store, Category, Staff, and Region.
  * Time-series revenue trends and customer retention.
  * Inventory distribution and stock efficiency.
* Applied slicers and filters for dynamic exploration.

### **Phase 6 — Documentation & Reporting**

* Generated a comprehensive markdown insights report.
* Combined all scripts and files into a single `project_combined.txt` for easy review.
* Designed and exported the final Power BI dashboard as `retail_sales.pdf`.

---

## Tools & Technologies Used

* **Excel** – Data Cleaning & Exploration
* **Python** – ETL (Extract, Transform, Load) Automation
* **PostgreSQL + pgAdmin** – Relational Database
* **SQL** – Data Querying & Analysis
* **Power BI** – Dashboard Visualization & Insights
* **dotenv, psycopg2** – Secure Connection & Data Transfer

---

## Deliverables

| Deliverable            | Description                                             |
| ---------------------- | ------------------------------------------------------- |
| `data_clean.py`        | Python script for cleaning and validating all datasets. |
| `schema.sql`           | PostgreSQL schema creation file.                        |
| `load_data.py`         | Script to load processed data into PostgreSQL.          |
| `analysis.sql`         | Collection of analytical queries for insights.          |
| `project_combined.txt` | Combined full project codebase for submission.          |
| `retail_sales.pdf`     | Final Power BI Dashboard.                               |
| `insights_report.md`   | Final business insights report.                         |

---

## Key Insights

* **Laptops** contributed ~60% of total revenue.
* **Top 15% of customers** generated over half of total sales.
* **Downtown & Central stores** led in performance metrics.
* **Inventory turnover** averaged **2.3×**, but accessories lagged behind.
* **Staff productivity** was uneven, suggesting opportunities for training.
* **Customer retention** was strong at 3 months but declined after 6 months.

---

## Outcome

This project delivers a **complete data analytics workflow**, transforming raw retail data into actionable intelligence. The system enables:

* Data-driven decision-making.
* Improved sales forecasting.
* Optimized inventory management.
* Enhanced customer retention strategies.
* Real-time visualization of business KPIs.

---

## Author

**Nirmaldas Patel**
Retail Analytics | SQL | Python | Power BI | Data Engineering
