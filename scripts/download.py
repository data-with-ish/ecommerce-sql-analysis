"""Download the Olist sample data (not stored in this repo)."""
from pathlib import Path
from urllib.request import urlretrieve

BASE = "https://raw.githubusercontent.com/olist/work-at-olist-data/master/datasets/"
FILES = [
    "olist_customers_dataset.csv", "olist_orders_dataset.csv", "olist_order_items_dataset.csv",
    "olist_order_reviews_dataset.csv", "olist_products_dataset.csv", "olist_sellers_dataset.csv",
    "product_category_name_translation.csv",
]
DATA = Path(__file__).resolve().parents[1] / "data"

if __name__ == "__main__":
    DATA.mkdir(exist_ok=True)
    for name in FILES:
        if not (DATA / name).exists():
            print("downloading", name)
            urlretrieve(BASE + name, DATA / name)
