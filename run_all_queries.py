import mysql.connector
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

cursor = conn.cursor()
print("Connected to database.\n")


# =========================
# HELPER FUNCTION
# =========================
def run_select(query, title):
    print(f"\n--- {title} ---")
    cursor.execute(query)
    rows = cursor.fetchall()
    columns = [desc[0] for desc in cursor.description]

    if rows:
        print(tabulate(rows, headers=columns, tablefmt="grid"))
    else:
        print("No data found.")


# =========================
# STAGING TABLES
# =========================
run_select(
    """
    SELECT StudentID, Department, CheckoutDate, ReturnDate
    FROM stage_book_transactions
    LIMIT 5
    """,
    "Stage Book Transactions"
)

run_select(
    """
    SELECT StudentID, ResourceType, DownloadCount, Duration_Minutes
    FROM stage_digital_usage
    LIMIT 5
    """,
    "Stage Digital Usage"
)

run_select(
    """
    SELECT StudentID, RoomNumber, TimeSlot, DurationHours
    FROM stage_room_booking
    LIMIT 5
    """,
    "Stage Room Bookings"
)


# =========================
# DIMENSION TABLES
# =========================
run_select(
    "SELECT * FROM dim_student LIMIT 5",
    "Dimension: Student"
)

run_select(
    "SELECT * FROM dim_time LIMIT 5",
    "Dimension: Time"
)

run_select(
    "SELECT * FROM dim_resource LIMIT 5",
    "Dimension: Resource"
)

run_select(
    "SELECT * FROM dim_location LIMIT 5",
    "Dimension: Location"
)


# =========================
# FACT TABLE
# =========================
run_select(
    "SELECT * FROM fact_library_usage LIMIT 5",
    "Fact: Library Usage"
)


# =========================
# SUMMARY TABLE
# =========================
run_select(
    "SELECT * FROM monthly_usage_summary",
    "Monthly Usage Summary"
)


# =========================
# CLOSE CONNECTION
# =========================
cursor.close()
conn.close()

print("\nDatabase connection closed.")
