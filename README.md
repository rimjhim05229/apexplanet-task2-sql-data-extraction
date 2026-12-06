[README.md](https://github.com/user-attachments/files/35930471/README.md)
# ApexPlanet Internship – Task 2: SQL for Data Extraction

## Objective
Master SQL queries for data extraction and analysis using the cleaned Sample Superstore dataset from Task 1.

## Project structure
- `data/processed/superstore_cleaned.csv` – copy your cleaned Task 1 CSV here.
- `data/database/superstore.db` – SQLite database created by the setup script.
- `sql/task2_queries.sql` – SQL fundamentals, advanced queries, CTEs, window functions and views.
- `notebooks/task2_python_sql_integration.ipynb` – run SQL queries from Python using SQLAlchemy and pandas.
- `scripts/db_utils.py` – reusable database utility functions.
- `scripts/setup_database.py` – imports the cleaned CSV and creates SQLite tables.
- `reports/` – optional exported query results.

## Setup in VS Code
1. Extract the ZIP.
2. Copy the cleaned CSV created in Task 1 into `data/processed/` and name it exactly `superstore_cleaned.csv`.
3. Open this project folder in VS Code.
4. In the VS Code terminal run:
   ```bash
   python -m pip install -r requirements.txt
   ```
5. Create the SQLite database:
   ```bash
   python scripts/setup_database.py
   ```
6. Open `notebooks/task2_python_sql_integration.ipynb`, select your Python kernel, and choose **Run All**.
7. Open `sql/task2_queries.sql` to review and run the SQL queries in a SQLite extension or DB Browser for SQLite if desired.

## Notes
- This project uses SQLite, so PostgreSQL installation is not required.
- The setup script expects the cleaned CSV from Task 1. It does not download another dataset.
- The notebook checks the database and runs 10 business questions, including top products, monthly sales, customer segments, regional performance and ranking.
