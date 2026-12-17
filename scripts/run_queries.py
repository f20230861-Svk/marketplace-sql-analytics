"""Run every query in sql/ against olist.db and save each result to results/<name>.csv."""
import sqlite3, pathlib
import pandas as pd

con = sqlite3.connect("olist.db")
con.executescript(pathlib.Path("sql/00_views.sql").read_text())
out = pathlib.Path("results"); out.mkdir(exist_ok=True)
for f in sorted(pathlib.Path("sql").glob("0[1-9]_*.sql")):
    df = pd.read_sql_query(f.read_text(), con)
    df.to_csv(out / f"{f.stem}.csv", index=False)
    print(f"\n== {f.stem} ({len(df)} rows)\n{df.head(12).to_string(index=False)}")
