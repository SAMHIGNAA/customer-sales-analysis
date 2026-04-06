"""
Customer Sales Analysis — Visual Insights
==========================================
Reads CSV data and generates a clean 4-panel chart
showing key business insights from the SQL analysis.
Author : T V L N Samhigna
"""

import pandas as pd
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import os

os.makedirs("output", exist_ok=True)

# ── Load data ─────────────────────────────────────────────────────────────
customers = pd.read_csv("data/customers.csv")
products  = pd.read_csv("data/products.csv")
orders    = pd.read_csv("data/orders.csv", parse_dates=["order_date"])

# Keep only completed orders
completed = orders[orders["status"] == "Completed"]

# Merge for analysis
merged = completed.merge(customers, on="customer_id") \
                  .merge(products,  on="product_id")

print(f"Total records analysed : {len(merged):,}")
print(f"Total revenue          : ₹{merged['amount'].sum():,.0f}")

# ── 1. Revenue by Category ────────────────────────────────────────────────
cat_rev = merged.groupby("category")["amount"].sum().sort_values(ascending=True)

# ── 2. Revenue by Region ──────────────────────────────────────────────────
reg_rev = merged.groupby("region")["amount"].sum().sort_values(ascending=False)

# ── 3. Monthly Revenue Trend ──────────────────────────────────────────────
merged["month"] = merged["order_date"].dt.to_period("M")
monthly = merged.groupby("month")["amount"].sum()
monthly.index = monthly.index.astype(str)

# ── 4. Revenue by Customer Segment ───────────────────────────────────────
seg_rev = merged.groupby("segment")["amount"].sum().sort_values(ascending=False)

# ── Plot ──────────────────────────────────────────────────────────────────
fig, axes = plt.subplots(2, 2, figsize=(16, 11))
fig.suptitle(
    "RetailMart Customer Sales Analysis\n"
    f"Total Revenue: ₹{merged['amount'].sum()/100000:.1f}L  |  "
    f"Orders: {len(merged):,}  |  Customers: {merged['customer_id'].nunique()}",
    fontsize=13, fontweight="bold", y=1.01
)

colors_bar  = ["#3498db","#2ecc71","#e67e22","#9b59b6","#1abc9c"]
colors_line = "#2E75B6"

# Panel 1 — Revenue by Category
axes[0][0].barh(cat_rev.index, cat_rev.values,
                color=["#e74c3c" if v == cat_rev.max()
                       else "#3498db" for v in cat_rev.values])
axes[0][0].set_title("Revenue by Product Category", fontweight="bold")
axes[0][0].set_xlabel("Revenue (₹)")
for i, v in enumerate(cat_rev.values):
    axes[0][0].text(v + 5000, i, f"₹{v/1000:.0f}K",
                    va="center", fontsize=9)

# Panel 2 — Revenue by Region
bars = axes[0][1].bar(reg_rev.index, reg_rev.values,
                      color=colors_bar[:len(reg_rev)])
axes[0][1].set_title("Revenue by Region", fontweight="bold")
axes[0][1].set_ylabel("Revenue (₹)")
for bar, v in zip(bars, reg_rev.values):
    axes[0][1].text(bar.get_x() + bar.get_width()/2,
                    v + 5000, f"₹{v/1000:.0f}K",
                    ha="center", fontsize=9)

# Panel 3 — Monthly Trend
axes[1][0].plot(range(len(monthly)), monthly.values,
                color=colors_line, linewidth=2.5,
                marker="o", markersize=6)
axes[1][0].fill_between(range(len(monthly)), monthly.values,
                         alpha=0.15, color=colors_line)
axes[1][0].set_title("Monthly Revenue Trend (2024)",
                      fontweight="bold")
axes[1][0].set_ylabel("Revenue (₹)")
axes[1][0].set_xticks(range(len(monthly)))
axes[1][0].set_xticklabels(
    [m[5:] for m in monthly.index], rotation=45, fontsize=9)

# Panel 4 — Revenue by Segment
wedge_colors = ["#2ecc71","#3498db","#e74c3c"]
axes[1][1].pie(
    seg_rev.values,
    labels=seg_rev.index,
    autopct="%1.1f%%",
    colors=wedge_colors[:len(seg_rev)],
    startangle=90,
    textprops={"fontsize": 11}
)
axes[1][1].set_title("Revenue by Customer Segment",
                      fontweight="bold")

plt.tight_layout()
plt.savefig("output/sales_insights.png", dpi=150,
            bbox_inches="tight")
print("Chart saved → output/sales_insights.png")

# ── Key Insights Summary ──────────────────────────────────────────────────
print("\n" + "="*50)
print("  KEY BUSINESS INSIGHTS")
print("="*50)
print(f"  Top Category    : {cat_rev.idxmax()} "
      f"(₹{cat_rev.max()/1000:.0f}K)")
print(f"  Top Region      : {reg_rev.idxmax()} "
      f"(₹{reg_rev.max()/1000:.0f}K)")
print(f"  Best Month      : {monthly.idxmax()}")
print(f"  Top Segment     : {seg_rev.idxmax()} "
      f"({seg_rev.max()/seg_rev.sum()*100:.1f}% revenue share)")

# Avg basket size per segment
basket = merged.groupby("segment")["amount"].mean()
print(f"\n  Avg Basket Size:")
for seg, val in basket.items():
    print(f"    {seg:<10}: ₹{val:,.0f}")

print("="*50)
print("Done!")
