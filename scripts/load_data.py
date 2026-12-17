"""Load the Olist CSVs into a local SQLite database (olist.db).
Usage: python scripts/load_data.py <folder-with-olist-csvs>
Data: https://github.com/olist/work-at-olist-data (MIT licence)."""
import sqlite3, sys, pathlib
import pandas as pd

src = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else "data")
tables = {
    "orders": "olist_orders_dataset.csv",
    "order_items": "olist_order_items_dataset.csv",
    "payments": "olist_order_payments_dataset.csv",
    "reviews": "olist_order_reviews_dataset.csv",
    "customers": "olist_customers_dataset.csv",
    "products": "olist_products_dataset.csv",
    "sellers": "olist_sellers_dataset.csv",
    "category_translation": "product_category_name_translation.csv",
}
con = sqlite3.connect("olist.db")
for name, file in tables.items():
    df = pd.read_csv(src / file, encoding="utf-8-sig")
    df.to_sql(name, con, if_exists="replace", index=False)
    print(f"{name:22s} {len(df):>8,} rows")
for sql in [
    "CREATE INDEX IF NOT EXISTS ix_orders_id ON orders(order_id)",
    "CREATE INDEX IF NOT EXISTS ix_orders_cust ON orders(customer_id)",
    "CREATE INDEX IF NOT EXISTS ix_items_order ON order_items(order_id)",
    "CREATE INDEX IF NOT EXISTS ix_items_seller ON order_items(seller_id)",
    "CREATE INDEX IF NOT EXISTS ix_items_product ON order_items(product_id)",
    "CREATE INDEX IF NOT EXISTS ix_pay_order ON payments(order_id)",
    "CREATE INDEX IF NOT EXISTS ix_rev_order ON reviews(order_id)",
    "CREATE INDEX IF NOT EXISTS ix_cust_id ON customers(customer_id)",
]:
    con.execute(sql)
con.commit(); con.close()
print("Saved olist.db")
