"""Run every query in sql/, save the results and draw the charts."""
from pathlib import Path

import duckdb
import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parent
TABLES = {
    "customers": "olist_customers_dataset.csv",
    "orders": "olist_orders_dataset.csv",
    "order_items": "olist_order_items_dataset.csv",
    "order_reviews": "olist_order_reviews_dataset.csv",
    "products": "olist_products_dataset.csv",
    "sellers": "olist_sellers_dataset.csv",
    "category_translation": "product_category_name_translation.csv",
}


def connect():
    con = duckdb.connect()
    for table, file in TABLES.items():
        con.read_csv(str(ROOT / "data" / file), header=True).create(table)
    con.execute((ROOT / "sql" / "00_views.sql").read_text())
    return con


def run_queries(con):
    queries = sorted((ROOT / "sql").glob("0[1-9]_*.sql"))
    return {q.stem: con.execute(q.read_text()).df() for q in queries}


def save(name):
    plt.tight_layout()
    plt.savefig(ROOT / "results" / name, dpi=140)
    plt.close()


def charts(r):
    m = r["01_monthly_growth"]
    fig, ax = plt.subplots(figsize=(9, 4))
    labels = m["month"].dt.strftime("%b %y")
    ax.bar(labels, m["revenue"] / 1000, color="#3b6ea8", label="Monthly")
    ax.plot(labels, m["avg_3m"] / 1000, color="#c0604d", marker="o", label="3-month average")
    ax.set(title="Revenue by month", ylabel="R$ thousands")
    ax.tick_params(axis="x", rotation=60)
    ax.legend()
    save("monthly_revenue.png")

    d = r["06_delivery_vs_reviews"]
    ax = d.plot.bar(x="delivery", y="bad_review_pct", figsize=(7, 4), rot=0, legend=False, color="#c0604d")
    ax.set(title="Late delivery and bad reviews", xlabel="", ylabel="% of reviews with 1-2 stars")
    save("delivery_reviews.png")

    c = r["04_category_pareto"].head(10)[::-1]
    ax = c.plot.barh(x="category", y="revenue", figsize=(8, 5), legend=False, color="#3b6ea8")
    ax.set(title="Top 10 categories by revenue", xlabel="R$", ylabel="")
    save("top_categories.png")


def main():
    (ROOT / "results").mkdir(exist_ok=True)
    results = run_queries(connect())
    for name, frame in results.items():
        frame.to_csv(ROOT / "results" / f"{name}.csv", index=False, date_format="%Y-%m-%d")
        print(f"\n== {name} ({len(frame)} rows)\n{frame.head(25).to_string(index=False)}")
    charts(results)


if __name__ == "__main__":
    main()
