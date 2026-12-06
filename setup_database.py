from pathlib import Path
import pandas as pd
from sqlalchemy import create_engine

ROOT = Path(__file__).resolve().parents[1]
CSV_PATH = ROOT / "data" / "processed" / "superstore_cleaned.csv"
DB_PATH = ROOT / "data" / "database" / "superstore.db"

def main():
    if not CSV_PATH.exists():
        raise FileNotFoundError(
            f"Cleaned CSV not found: {CSV_PATH}\n"
            "Copy data/processed/superstore_cleaned.csv from your Task 1 project "
            "into this Task 2 project's data/processed folder."
        )

    df = pd.read_csv(CSV_PATH)
    df.columns = df.columns.str.strip().str.lower()

    required = {"order_id", "customer_id", "product_id", "sales", "profit"}
    missing = required - set(df.columns)
    if missing:
        raise ValueError(f"CSV is missing required columns: {sorted(missing)}")

    for col in ["order_date", "ship_date"]:
        if col in df.columns:
            df[col] = pd.to_datetime(df[col], errors="coerce", dayfirst=True).dt.strftime("%Y-%m-%d")

    DB_PATH.parent.mkdir(parents=True, exist_ok=True)
    engine = create_engine(f"sqlite:///{DB_PATH.as_posix()}")

    # Main fact table
    df.to_sql("sales", engine, if_exists="replace", index=False)

    # Dimension tables used for JOIN practice
    customer_cols = [c for c in ["customer_id", "customer_name", "segment", "country", "city", "state", "region"] if c in df.columns]
    product_cols = [c for c in ["product_id", "product_name", "category", "sub_category"] if c in df.columns]

    df[customer_cols].drop_duplicates(subset=["customer_id"]).to_sql(
        "customers", engine, if_exists="replace", index=False
    )
    df[product_cols].drop_duplicates(subset=["product_id"]).to_sql(
        "products", engine, if_exists="replace", index=False
    )

    print("Database created successfully!")
    print("CSV shape:", df.shape)
    print("Sales rows:", len(df))
    print("Unique customers:", df["customer_id"].nunique())
    print("Unique products:", df["product_id"].nunique())
    print("Database location:", DB_PATH)

if __name__ == "__main__":
    main()
