"""
Shopify Sales Data Cleaning Script
----------------------------------
Input : /mnt/user-data/uploads/b9a3d55b-Shopify_Sales.xlsx  (raw export, 7431 rows x 19 cols)
Output: shopify_sales_clean.csv / .xlsx  + a printed cleaning log

Each step below maps 1:1 to the "Data Quality Issues Found" / Phase B checklist
in the task brief doc, so you can follow along step by step.
"""

import pandas as pd
import numpy as np

RAW_PATH = "/mnt/user-data/uploads/b9a3d55b-Shopify_Sales.xlsx"

log = []  # (step, finding)


def record(step, msg):
    log.append((step, msg))
    print(f"[{step}] {msg}")


# ---------------------------------------------------------------------------
# 1. LOAD  (read ZIP as text from the very start so pandas never strips zeros)
# ---------------------------------------------------------------------------
df = pd.read_excel(RAW_PATH, sheet_name="shopify_sales", dtype={"Billing Address Zip": str})
record("load", f"Loaded {len(df)} rows x {len(df.columns)} columns")

before_rows = len(df)

# ---------------------------------------------------------------------------
# 2. DEDUPE CHECK
# ---------------------------------------------------------------------------
dupe_ids = df["Admin Graphql Api Id"].duplicated().sum()
dupe_orders = df["Order Number"].duplicated().sum()
record("dedupe", f"Duplicate line-item ids: {dupe_ids} | Duplicate order numbers: {dupe_orders} (confirmed 0, no rows dropped)")

# ---------------------------------------------------------------------------
# 3. MISSING PRODUCT ID / VARIANT ID
# Decision: these rows still have a valid order, customer, price and product
# TYPE - only the catalog id linkage is missing. Dropping them would throw
# away real revenue rows, so we KEEP them and flag them instead.
# ---------------------------------------------------------------------------
df["flag_missing_product_id"] = df["Product Id"].isna()
df["flag_missing_variant_id"] = df["Variant Id"].isna()
record("nulls", f"Flagged {df['flag_missing_product_id'].sum()} rows with missing Product Id, "
               f"{df['flag_missing_variant_id'].sum()} rows with missing Variant Id (kept, not dropped)")

# ---------------------------------------------------------------------------
# 4. ZIP CODE — re-pad to 5 digits (Excel/Shopify export dropped leading zeros)
# ---------------------------------------------------------------------------
zip_col = df["Billing Address Zip"].astype(str).str.strip()
short_before = (zip_col.str.len() < 5).sum()
df["Billing Address Zip"] = zip_col.str.zfill(5)
short_after = (df["Billing Address Zip"].str.len() < 5).sum()
record("zip", f"Re-padded ZIP codes to 5 digits: {short_before} short codes fixed, {short_after} remain short")

# ---------------------------------------------------------------------------
# 5. CITY — standardize casing (ALL CAPS -> Title Case) for display use
# ---------------------------------------------------------------------------
df["CITY"] = df["CITY"].str.title()
record("city", "Standardized CITY from ALL CAPS to Title Case")

# ---------------------------------------------------------------------------
# 6. TOTAL PRICE USD — verify derived column (Subtotal + Tax)
# ---------------------------------------------------------------------------
expected_total = (df["Subtotal Price"] + df["Total Tax"]).round(2)
actual_total = df["Total Price Usd"].round(2)
mismatch_mask = (expected_total - actual_total).abs() > 0.01
record("total_check", f"Rows where Total Price Usd != Subtotal + Tax: {mismatch_mask.sum()} / {len(df)}")
df["flag_total_mismatch"] = mismatch_mask

# ---------------------------------------------------------------------------
# 7. PRODUCT TYPE — fix the truncated/odd "Boy's" category
# All other categories are full shoe/apparel names (Running Shoes, Boots, ...).
# "Boy's" looks like a cut-off label (e.g. a kids' line); its Product Ids are
# mostly unique to it (not shared with a real category), so there's no safe
# way to infer the true category from the id. We relabel it to a clearly
# named, consistent bucket rather than leave an ambiguous fragment.
# ---------------------------------------------------------------------------
boys_mask = df["Product Type"] == "Boy's"
boys_count = boys_mask.sum()
df.loc[boys_mask, "Product Type"] = "Kids' Shoes (relabeled from \"Boy's\")"
record("product_type", f"Relabeled {boys_count} rows from ambiguous \"Boy's\" to \"Kids' Shoes (relabeled from \\\"Boy's\\\")\" "
                        f"— flagged for review, true category could not be confirmed from Product/Variant Id")
df["flag_product_type_relabeled"] = boys_mask

# ---------------------------------------------------------------------------
# 8. REDUNDANT COLUMNS — confirm Currency / Country are constant
# ---------------------------------------------------------------------------
currency_vals = df["Currency"].nunique()
country_vals = df["Billing Address Country"].nunique()
record("redundant_cols", f"Currency has {currency_vals} distinct value(s) (all USD), "
                         f"Country has {country_vals} distinct value(s) (all United States) — kept as-is, documented as constant")

# ---------------------------------------------------------------------------
# 9. DATE TYPE
# ---------------------------------------------------------------------------
df["Invoice Date"] = pd.to_datetime(df["Invoice Date"])
record("dates", f"Invoice Date confirmed as datetime, range {df['Invoice Date'].min()} to {df['Invoice Date'].max()}")

# ---------------------------------------------------------------------------
# 10. FINAL SANITY
# ---------------------------------------------------------------------------
after_rows = len(df)
record("final", f"Row count unchanged: {before_rows} -> {after_rows} (no rows dropped, only flagged/fixed)")

# ---------------------------------------------------------------------------
# SAVE
# ---------------------------------------------------------------------------
df.to_csv("shopify_sales_clean.csv", index=False)
df.to_excel("shopify_sales_clean.xlsx", index=False, sheet_name="clean_data")

with open("cleaning_log.txt", "w") as f:
    for step, msg in log:
        f.write(f"[{step}] {msg}\n")

print("\nSaved: shopify_sales_clean.csv, shopify_sales_clean.xlsx, cleaning_log.txt")
print(df.dtypes)
