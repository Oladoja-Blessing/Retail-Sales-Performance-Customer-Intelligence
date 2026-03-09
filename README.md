# Retail Sales Performance & Customer Intelligence

A SQL-based portfolio project analyzing retail sales data to uncover insights about **sales performance, customer behavior, regional trends, product performance, and shipping patterns**.

The project demonstrates a typical **data analyst workflow** including database setup, data cleaning, and business analysis using SQL.

---

## Project Goals

- Build a structured retail sales database
- Clean and prepare the dataset for analysis
- Perform SQL-based business analysis
- Generate insights on sales, customers, regions, products, and shipping

---

## Tech Stack

- **Python** – used to download the dataset from Kaggle  
- **SQL** – data preparation and analysis  
- **Database** – SQLite / PostgreSQL / MySQL compatible  

---

## Dataset

Retail / Superstore sales dataset from Kaggle containing information such as:

- Order Date and Ship Date
- Product Category and Sub-Category
- Sales, Quantity, and Profit
- Customer Segment
- City, State, and Region
- Shipping Mode

---

## Repository Structure

```
Retail-Sales-Performance-Customer-Intelligence
│
├── data/
│   └── download_data.py
│
├── sql/
│   ├── 01_create_table.sql
│   ├── 02_date_variables.sql
│   ├── 03_cleaning.sql
│   ├── 04_sales_analysis.sql
│   ├── 05_customer_analysis.sql
│   ├── 06_regional_analysis.sql
│   ├── 07_product_analysis.sql
│   └── 08_shipping_analysis.sql
│
└── README.md
```

---

## Analysis Workflow

**1. Database Setup**

`01_create_table.sql`  
Creates the main table structure for storing the retail dataset.

**2. Feature Engineering**

`02_date_variables.sql`  
Creates useful date-based variables for time analysis.

**3. Data Cleaning**

`03_cleaning.sql`  
Handles missing values and prepares the dataset for analysis.

**4. Business Analysis**

- `04_sales_analysis.sql` → overall sales and profit performance  
- `05_customer_analysis.sql` → customer segment insights  
- `06_regional_analysis.sql` → regional sales performance  
- `07_product_analysis.sql` → product and category performance  
- `08_shipping_analysis.sql` → shipping patterns and delivery insights  

---

## Author

**Oladoja Blessing**  
GitHub: https://github.com/Oladoja-Blessing

---

⭐ If you found this project helpful, feel free to star the repository.
