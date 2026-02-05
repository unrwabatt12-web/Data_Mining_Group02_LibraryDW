import mysql.connector
import pandas as pd
from tabulate import tabulate

# =========================
# DATABASE CONNECTION
# =========================
conn = mysql.connector.connect(
    host="localhost",
    user="root",
    password="",
    database="university_library"
)

print("Connected to database.\n")

# =========================
# LOAD DATA
# =========================
query = """
SELECT
    f.usage_count,
    t.full_date,
    t.day,
    t.month,
    t.quarter,
    t.year,
    s.department,
    r.resource_type,
    l.platform
FROM fact_library_usage f
JOIN dim_time t ON f.time_id = t.time_id
JOIN dim_student s ON f.student_id = s.student_id
JOIN dim_resource r ON f.resource_id = r.resource_id
JOIN dim_location l ON f.location_id = l.location_id
"""

df = pd.read_sql(query, conn)
df["full_date"] = pd.to_datetime(df["full_date"])
df["week"] = df["full_date"].dt.isocalendar().week

print("Data loaded.\n")

# =========================
# DRILL-DOWN TABLE
# Year → Quarter → Month → Day
# =========================
drill_down = (
    df.groupby(["year", "quarter", "month", "day"])
      .agg(total_usage=("usage_count", "sum"))
      .reset_index()
)

print("=== DRILL-DOWN (Year → Quarter → Month → Day) ===")
print(tabulate(drill_down.head(10), headers="keys", tablefmt="grid"))


# =========================
#  ROLL-UP TABLE
# Day → Week → Month → Year
# =========================
roll_up = (
    df.groupby(["day", "week", "month", "year" ])
      .agg(total_usage=("usage_count", "sum"))
      .reset_index()
)

print("\n=== ROLL-UP (Day → Week → Month → Year) ===")
print(tabulate(roll_up.head(10), headers="keys", tablefmt="grid"))


# =========================
#  SLICING TABLE
# Filter ONE dimension (Year = 2024)
# =========================
slice_table = (
    df[df["year"] == 2024]
    .groupby(["month"])
    .agg(total_usage=("usage_count", "sum"))
    .reset_index()
)

print("\n== SLICING (Year = 2024) ==")
print(tabulate(slice_table, headers="keys", tablefmt="grid"))


# =========================
#  DICING TABLE
# Filter MULTIPLE dimensions
# (Year=2024, Department=Computer Science, Resource=Digital)
# =========================
dice_table = (
    df[
        (df["year"] == 2024) &
        (df["department"] == "Computer Science") &
        (df["resource_type"] == "Digital")
    ]
    .groupby(["month"])
    .agg(total_usage=("usage_count", "sum"))
    .reset_index()
)

print("\n=== DICING (2024 + Computer Science + Digital) ===")
print(tabulate(dice_table, headers="keys", tablefmt="grid"))


# =========================
#  PIVOT VIEW TABLE
# Cross-Dimensional Analysis
# Department vs Resource Type
# =========================
pivot_table = pd.pivot_table(
    df,
    values="usage_count",
    index="department",
    columns="resource_type",
    aggfunc="sum",
    fill_value=0
)

print("\n=== PIVOT VIEW (Department vs Resource Type) ===")
print(tabulate(pivot_table, headers="keys", tablefmt="grid"))


# =========================
# CLOSE CONNECTION
# =========================
conn.close()
print("\nDatabase connection closed.")
