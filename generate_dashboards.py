import os
import pandas as pd
import mysql.connector

# =========================
# CONFIG (EDIT THIS)
# =========================
DB_CONFIG = {
    "host": "localhost",
    "user": "root",
    "password": "",
    "database": "university_library"
}

OUTPUT_FOLDER = "06_Dashboards"


# =========================
# DATABASE HELPERS
# =========================
def get_connection():
    return mysql.connector.connect(**DB_CONFIG)


def get_table_columns(table_name: str):
    """Return list of column names in a table."""
    conn = get_connection()
    cur = conn.cursor()
    cur.execute(f"DESCRIBE {table_name};")
    cols = [row[0] for row in cur.fetchall()]
    cur.close()
    conn.close()
    return cols


def pick_first_existing_column(columns, candidates):
    """Pick the first column name that exists from candidates list."""
    for c in candidates:
        if c in columns:
            return c
    return None


def run_query(query: str):
    conn = get_connection()
    df = pd.read_sql(query, conn)
    conn.close()
    return df


def export_to_excel(df, filepath, sheet_name="Dashboard"):
    with pd.ExcelWriter(filepath, engine="openpyxl") as writer:
        df.to_excel(writer, index=False, sheet_name=sheet_name)


# =========================
# MAIN DASHBOARD GENERATOR
# =========================
if __name__ == "__main__":
    os.makedirs(OUTPUT_FOLDER, exist_ok=True)

    # -----------------------------------------
    # 1) EXECUTIVE DASHBOARD (monthly_usage_summary)
    # -----------------------------------------
    print(" Building Executive Dashboard query...")

    monthly_cols = get_table_columns("monthly_usage_summary")

    year_col = pick_first_existing_column(monthly_cols, ["year", "usage_year"])
    month_col = pick_first_existing_column(monthly_cols, ["month", "usage_month"])
    total_usage_col = pick_first_existing_column(
        monthly_cols,
        ["total_usage", "usage_count", "monthly_usage"]
    )

    if year_col is None or month_col is None or total_usage_col is None:
        raise Exception(
            " Could not detect required columns in monthly_usage_summary.\n"
            f"Available columns: {monthly_cols}"
        )

    EXECUTIVE_SQL = f"""
    SELECT
        {year_col} AS year,
        {month_col} AS month,
        SUM({total_usage_col}) AS total_usage
    FROM monthly_usage_summary
    GROUP BY {year_col}, {month_col}
    ORDER BY {year_col}, {month_col};
    """

    print(" Exporting Executive Dashboard...")
    executive_df = run_query(EXECUTIVE_SQL)
    export_to_excel(executive_df, os.path.join(OUTPUT_FOLDER, "executive_dashboard.xlsx"))
    print(" Created: 06_Dashboards/executive_dashboard.xlsx")

    # -----------------------------------------
    # 2) DEPARTMENT DASHBOARD (fact_library_usage + dims)
    # -----------------------------------------
    print("\n Building Department Dashboard query...")

    fact_cols = get_table_columns("fact_library_usage")
    resource_cols = get_table_columns("dim_resource")
    location_cols = get_table_columns("dim_location")

    usage_fact_col = pick_first_existing_column(
        fact_cols,
        ["usage_count", "total_usage", "count", "usage", "qty"]
    )

    resource_type_col = pick_first_existing_column(
        resource_cols,
        ["resource_type", "type", "resource_category", "category_name", "resource_name"]
    )

    #  FIXED: your dim_location uses platform / room_number
    location_name_col = pick_first_existing_column(
        location_cols,
        ["platform", "room_number", "location_name", "name", "library_name", "room_name", "location"]
    )

    if usage_fact_col is None:
        raise Exception(
            " Could not find usage column in fact_library_usage.\n"
            f"Available columns: {fact_cols}"
        )

    if resource_type_col is None:
        raise Exception(
            " Could not find resource type/name column in dim_resource.\n"
            f"Available columns: {resource_cols}"
        )

    if location_name_col is None:
        raise Exception(
            " Could not find a location column in dim_location.\n"
            f"Available columns: {location_cols}\n"
            "Expected one of: platform, room_number"
        )

    DEPARTMENT_SQL = f"""
    SELECT
        t.year,
        t.month,
        r.{resource_type_col} AS resource_type,
        l.{location_name_col} AS location_name,
        SUM(f.{usage_fact_col}) AS total_usage
    FROM fact_library_usage f
    JOIN dim_time t ON f.time_id = t.time_id
    JOIN dim_resource r ON f.resource_id = r.resource_id
    JOIN dim_location l ON f.location_id = l.location_id
    GROUP BY t.year, t.month, r.{resource_type_col}, l.{location_name_col}
    ORDER BY t.year, t.month, total_usage DESC;
    """

    print(" Exporting Department Dashboard...")
    department_df = run_query(DEPARTMENT_SQL)
    export_to_excel(department_df, os.path.join(OUTPUT_FOLDER, "department_dashboard.xlsx"))
    print(" Created: 06_Dashboards/department_dashboard.xlsx")

    # -----------------------------------------
    # 3) OPERATIONAL DASHBOARD (staging counts + etl_control if exists)
    # -----------------------------------------
    print("\n Building Operational Dashboard query...")

    OPERATIONAL_SQL = """
    SELECT 'stage_book_transactions' AS table_name, COUNT(*) AS record_count
    FROM stage_book_transactions
    UNION ALL
    SELECT 'stage_digital_usage' AS table_name, COUNT(*) AS record_count
    FROM stage_digital_usage
    UNION ALL
    SELECT 'stage_room_booking' AS table_name, COUNT(*) AS record_count
    FROM stage_room_booking;
    """

    operational_df = run_query(OPERATIONAL_SQL)

    etl_df = None
    try:
        _ = get_table_columns("etl_control")
        etl_df = run_query("SELECT * FROM etl_control ORDER BY 1 DESC;")
    except:
        etl_df = None

    operational_path = os.path.join(OUTPUT_FOLDER, "operational_dashboard.xlsx")

    print(" Exporting Operational Dashboard...")
    with pd.ExcelWriter(operational_path, engine="openpyxl") as writer:
        operational_df.to_excel(writer, index=False, sheet_name="Staging_Counts")
        if etl_df is not None and len(etl_df) > 0:
            etl_df.to_excel(writer, index=False, sheet_name="ETL_Control")

    print(" Created: 06_Dashboards/operational_dashboard.xlsx")

    print("\n DONE! All dashboards generated successfully inside 06_Dashboards/")
