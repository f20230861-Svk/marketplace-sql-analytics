# Marketplace analytics in SQL: 100k e-commerce orders (Olist)

SQL analysis of a real marketplace: **99,092 orders, 95,774 customers, ~3,000 sellers, BRL 13.4M GMV** (Jan 2017 – Aug 2018).
The data is Olist's public dataset, which Olist itself uses as its take-home case study for data and business analysts
([olist/work-at-olist-data](https://github.com/olist/work-at-olist-data), MIT licence). Olist is a Brazilian marketplace aggregator, so amounts are in Brazilian reais (BRL).

The questions are the ones a BizOps, Founder's Office or business-analyst team at any marketplace (Flipkart, Meesho, Myntra, a quick-commerce app) asks every week:
**Are we growing? Where do we lose customers? Which sellers and regions matter? What does the delivery promise cost us?**

**Live dashboard:** https://f20230861-svk.github.io/marketplace-sql-analytics/ (built from the query results in `results/`)

**Tools:** SQLite (CTEs, joins, window functions: `LAG`, `NTILE`, `RANK`, running `SUM() OVER`), Python (pandas) to run the queries, matplotlib for charts.

## Headline numbers

| Orders | Customers | GMV | Avg order value | Cancelled | Delivered late | Avg delivery time | Avg review | Freight as % of GMV |
|---|---|---|---|---|---|---|---|---|
| 99,092 | 95,774 | BRL 13.45M | BRL 137 | 1.2% | 6.8% | 12.5 days | 4.09 / 5 | 16.6% |

## Five findings

**1. Late delivery is the biggest driver of bad reviews.** Orders that arrived early average **4.3 stars**; orders 8+ days late average **1.7**, and 79% of them got 1–2 stars. Being even 1–3 days late cuts the average to 3.3. ([04_delivery_vs_reviews.sql](sql/04_delivery_vs_reviews.sql))

```mermaid
xychart-beta
    title "Average review score by delivery timing"
    x-axis ["10+ days early", "1-9 days early", "On the day", "1-3 days late", "4-7 days late", "8+ days late"]
    y-axis "Average review (1-5)" 0 --> 5
    bar [4.32, 4.23, 4.04, 3.29, 2.11, 1.70]
```

**2. Growth is strong, but volume spikes break the delivery promise.** GMV for Jan–Aug 2018 was **2.4x** the same months of 2017. Black Friday (Nov 2017) lifted GMV **52% month-on-month**, and the late-delivery rate jumped from 4% to 12%; it peaked at **19% in March 2018**, when the average review fell to 3.76. ([02_monthly_trend.sql](sql/02_monthly_trend.sql))

```mermaid
xychart-beta
    title "Share of orders delivered late, by month (%)"
    x-axis ["17/01","17/02","17/03","17/04","17/05","17/06","17/07","17/08","17/09","17/10","17/11","17/12","18/01","18/02","18/03","18/04","18/05","18/06","18/07","18/08"]
    y-axis "Late deliveries (%)" 0 --> 20
    line [2.9, 3.0, 4.6, 6.6, 3.0, 3.0, 2.8, 2.9, 4.4, 4.2, 12.4, 7.5, 5.7, 14.1, 19.0, 4.5, 6.6, 1.2, 3.4, 6.2]
```

**3. Almost nobody comes back.** Only about **2% of new customers order again within 6 months**, and about 1.3% within 90 days. The business runs almost entirely on new-customer acquisition. ([06_repeat_and_cohorts.sql](sql/06_repeat_and_cohorts.sql))

**4. The marketplace is concentrated.** The top 10% of sellers (~300) generate **67% of GMV**, and the top 30% generate 90%. Seven categories (health & beauty, watches & gifts, bed & bath, sports, computer accessories, furniture, housewares) make up half of GMV. ([07_seller_concentration.sql](sql/07_seller_concentration.sql), [03_category_mix.sql](sql/03_category_mix.sql))

```mermaid
xychart-beta
    title "Share of GMV by seller decile (%)"
    x-axis "Seller decile (1 = top 10%)" ["1","2","3","4","5","6","7","8","9","10"]
    y-axis "Share of GMV (%)" 0 --> 70
    bar [67.4, 15.1, 7.7, 4.1, 2.4, 1.5, 0.9, 0.5, 0.3, 0.1]
```

**5. Distance costs money and ratings.** São Paulo (42% of orders) gets deliveries in 8.7 days with 4.5% late. Rio de Janeiro waits 15.3 days with 12% late, and northern and north-eastern states wait 18–25 days, where freight reaches 20–26% of the item value. Bigger baskets are also paid in more card instalments: orders split into 7+ instalments average BRL 335, against BRL 101 for cards paid in full. ([05_state_logistics.sql](sql/05_state_logistics.sql), [08_payments.sql](sql/08_payments.sql))

## What I would recommend to the business

1. **Protect the delivery promise before peaks.** Add carrier capacity or widen the promised date ahead of Black Friday and Feb–March, and treat "% delivered late" as a weekly operating metric next to GMV.
2. **Build a second-order programme.** With about 97% of customers buying only once, a post-delivery voucher or reminder that lifts the 90-day repeat rate from 1.3% to even 3% would be worth more than most acquisition campaigns.
3. **Run key-account management for the top ~300 sellers,** who carry two-thirds of GMV, and track their late rate and ratings separately.
4. **Set freight subsidies and delivery estimates by region** instead of one national rule, starting with Rio de Janeiro and the north-east.
5. **Keep interest-free instalments on high-ticket categories,** the same lever as "no-cost EMI" in India. A/B test it before claiming it causes bigger baskets: this data only shows they go together.

## Repository layout

```
sql/        00_views.sql (one row per order) and eight analysis queries, each answering one business question
scripts/    load_data.py (CSV -> SQLite), run_queries.py (runs every query -> results/), make_charts.py
index.html  the dashboard (no libraries); it reads results/*.csv, so it updates when the queries are re-run
results/    output of every query as CSV
```

## How to run it

```bash
git clone https://github.com/olist/work-at-olist-data
pip install -r requirements.txt
python scripts/load_data.py work-at-olist-data/datasets   # builds olist.db (~1 minute)
python scripts/run_queries.py                             # writes results/*.csv
python -m http.server 8000                                # then open localhost:8000 to see the dashboard
python scripts/make_charts.py                             # optional: PNG charts in charts/
```

## Definitions

- **GMV** = sum of item prices (excluding freight) on orders that were not cancelled or unavailable.
- **Late** = delivered to the customer after the estimated delivery date shown at purchase.
- **Customer** = `customer_unique_id` (Olist issues a new `customer_id` for every order).
- Analysis window: Jan 2017 – Aug 2018, the complete months in the data.

*Souvik Mondal · B.E. Civil Engineering + Minor in Finance, BITS Pilani (2027)*
