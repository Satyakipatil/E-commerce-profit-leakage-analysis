import pandas as pd
import os

# Make sure cleaned folder exists
os.makedirs("../data/cleaned", exist_ok=True)

# 1. LOAD RAW DATA
products = pd.read_csv("../data/raw/products.csv")
orders = pd.read_csv("../data/raw/orders.csv")
returns = pd.read_csv("../data/raw/returns.csv")

print("--- BEFORE CLEANING ---")
print(f"Orders rows: {len(orders)} | Duplicates: {orders.duplicated().sum()}")
print(f"Returns missing reasons: {returns['return_reason'].isna().sum()}")
print(f"Messy city values found: {sorted(orders['city'].unique())}\n")

# 2. CLEAN ORDERS TABLE
# Remove exact duplicate rows
orders = orders.drop_duplicates()

# Standardize city names (strip spaces, fix casing, unify spelling)
orders["city"] = orders["city"].str.strip().str.title()
city_fixes = {
    "Bangalore": "Bengaluru",
    "New Delhi": "Delhi"
}
orders["city"] = orders["city"].replace(city_fixes)

# Ensure order_date is a proper date format (YYYY-MM-DD)
orders["order_date"] = pd.to_datetime(orders["order_date"]).dt.strftime("%Y-%m-%d")

# 3. CLEAN RETURNS TABLE
# Fill missing return reasons with 'Not Specified'
returns["return_reason"] = returns["return_reason"].fillna("Not Specified")

# Ensure return_date is a proper date format
returns["return_date"] = pd.to_datetime(returns["return_date"]).dt.strftime("%Y-%m-%d")

# 4. SAVE CLEANED CSVs
products.to_csv("../data/cleaned/products_clean.csv", index=False)
orders.to_csv("../data/cleaned/orders_clean.csv", index=False)
returns.to_csv("../data/cleaned/returns_clean.csv", index=False)

print("--- AFTER CLEANING ---")
print(f"Orders rows: {len(orders)} | Duplicates: {orders.duplicated().sum()}")
print(f"Returns missing reasons: {returns['return_reason'].isna().sum()}")
print(f"Clean city values: {sorted(orders['city'].unique())}")
print("\nDone! Saved cleaned CSVs to Data/Cleaned/.")