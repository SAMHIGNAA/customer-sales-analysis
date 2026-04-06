# Customer Sales Analysis — SQL + Python

A business analytics project analysing **955 customer orders** across 200 customers, 15 products, and 4 regions to identify revenue trends, top-performing segments, and at-risk customers.

---

## Business Problem
RetailMart wants to understand:
- Which product categories and regions drive the most revenue?
- Which customer segments are most valuable?
- Which customers are at risk of churning (inactive 90+ days)?
- How does monthly revenue trend across 2024?

---

## Project Structure

```
customer-sales-sql/
├── data/
│   ├── customers.csv       # 200 customers with segment, region, city
│   ├── products.csv        # 15 products across 5 categories
│   └── orders.csv          # 955 orders with status and amount
├── output/
│   └── sales_insights.png  # Visual chart of key insights
├── setup.sql               # Creates tables and loads data
├── analysis.sql            # 12 business queries
├── visualize.py            # Python chart generator
└── README.md
```

---

## SQL Queries Included

| # | Query | Concept Used |
|---|-------|-------------|
| 1 | Total revenue + revenue per customer | Aggregation |
| 2 | Revenue by category + % contribution | GROUP BY + Subquery |
| 3 | Revenue by region + avg order value | JOIN + GROUP BY |
| 4 | Avg basket size by customer segment | JOIN + AVG |
| 5 | Top 10 highest value customers | JOIN + ORDER BY |
| 6 | Customers above average spend | HAVING + Subquery |
| 7 | Monthly revenue trend | Date functions |
| 8 | Best performing month | GROUP BY + LIMIT |
| 9 | Region vs overall average benchmark | CASE + Subquery |
| 10 | Return rate by category | Conditional aggregation |
| 11 | 90-day churn detection | DATEDIFF + HAVING |
| 12 | Category revenue rank | RANK() Window function |

---

## Key Findings

- **Electronics** is the top revenue category — contributes **56.8%** of total revenue
- **North region** leads in sales with highest average order value
- **Regular segment** accounts for 50.1% of revenue share
- **14 customers** identified as at-risk (inactive 90+ days)
- **May 2024** was the best performing month

---

## Visual Output

![Sales Insights](output/sales_insights.png)

---

## How to Run

### SQL (MySQL Workbench)
```sql
-- Step 1: Run setup.sql to create database and tables
-- Step 2: Update file paths in setup.sql to match your system
-- Step 3: Run analysis.sql to execute all queries
```

### Python Chart
```bash
pip install pandas matplotlib
python visualize.py
```

---

## Tools Used

| Tool | Purpose |
|------|---------|
| MySQL | Database creation and querying |
| Python | Data generation and visualisation |
| Pandas | Data processing |
| Matplotlib | Chart generation |

---

## Author
T V L N Samhigna — M.Sc Business Analytics
