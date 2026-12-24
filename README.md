# E-Commerce Profit Leakage Analysis (INR)

An end-to-end data analytics portfolio project analyzing return rates, reverse logistics costs, and margin leakage for an Indian e-commerce business using **Python**, **MySQL**, and **Power BI**.

![Executive Dashboard Overview](Powerbi/dashboard_overview.png)

## Project Overview
High return rates and Cash on Delivery (COD) rejections silently erode e-commerce profitability. This project uses a custom synthetic dataset (`5,000` orders across 4 product categories) to pinpoint where profit leakage occurs and quantify the impact in **₹ INR**.

## Tech Stack
- **Python:** Synthetic data generation, cleaning, and preparation (`products_clean.csv`, `orders_clean.csv`, `returns_clean.csv`).
- **MySQL:** Relational schema setup and investigative SQL queries (`Sql/profit_leakage_queries.sql`).
- **Power BI Desktop:** Star-schema data modeling, dedicated `_Measures` table with 9 DAX measures, and an executive dashboard (`Powerbi/ecommerce_profit_leakage.pbix`).

## Key Findings
- **Overall Scale & Return Rate:** `5,000` total orders with `548` returns (**`10.96%`** overall return rate).
- **Total Return Leakage:** **`₹11.38 Lakhs`** (`₹1,137,836.70`) lost across refunds and reverse logistics costs.
- **Net Profit:** **`₹29.48 Lakhs`** after accounting for COGS, forward shipping, and total return leakage.
- **COD Risk:** Cash on Delivery (COD) shows a return rate of **`20.02%`**, more than double the rate of prepaid methods (**Debit Card:** `8.44%`, **UPI:** `7.84%`, **Credit Card:** `7.55%`).
- **Category Leakage:** **Fashion** is the highest margin drain (**`₹3.90 Lakhs`**), followed by **Electronics** (`₹3.40 Lakhs`), **Home & Kitchen** (`₹2.90 Lakhs`), and **Beauty** (`₹1.10 Lakhs`).
- **Primary Return Drivers:** Behavioral returns drive the largest share of leakage—led by **Changed Mind** (`₹311,660.45`) and **Refused at Doorstep** (`₹193,436.70`).

## Repository Structure
```text
E-commerce profit leakage analysis/
├── Data/                     # Raw and cleaned CSV datasets
├── Images/                   # Supporting visuals
├── Powerbi/
│   ├── ecommerce_profit_leakage.pbix
│   └── dashboard_overview.png
├── Python/                   # Data generation and cleaning scripts
├── Sql/
│   └── profit_leakage_queries.sql
└── README.md
```

## Core DAX Measures
- `Total Orders = DISTINCTCOUNT(orders_clean[order_id])`
- `Total Returns = DISTINCTCOUNT(returns_clean[return_id])`
- `Return Rate % = DIVIDE([Total Returns], [Total Orders], 0)`
- `Net Sales (INR) = SUM(orders_clean[net_sales_inr])`
- `Total Return Leakage (INR) = SUM(returns_clean[refund_amount_inr]) + SUM(returns_clean[reverse_logistics_cost_inr])`
- `Net Profit (INR) = [Net Sales (INR)] - SUMX(orders_clean, orders_clean[quantity] * RELATED(products_clean[unit_cost_inr])) - SUM(orders_clean[shipping_cost_inr]) - [Total Return Leakage (INR)]`
- `Total Return Leakage (Lakhs) = "₹ " & FORMAT([Total Return Leakage (INR)] / 100000, "0.00") & " L"`
- `Net Profit (Lakhs) = "₹ " & FORMAT([Net Profit (INR)] / 100000, "0.00") & " L"`
- `Return Leakage (L) = DIVIDE([Total Return Leakage (INR)], 100000)`

## Recommendations
1. **Incentivize Prepaid Orders:** Introduce small checkout discounts or cashback for UPI/Card payments and add OTP/IVR confirmation for high-value COD orders to curb doorstep refusals.
2. **Reduce Fashion & Behavioral Returns:** Improve size charts, product imagery, and customer reviews on Fashion listings to lower *Changed Mind* and *Size / Fit Issue* returns.
3. **Audit Reverse Logistics:** Track carrier-wise RTO performance to minimize unnecessary shipping losses.
