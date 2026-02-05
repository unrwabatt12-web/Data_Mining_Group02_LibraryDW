import pandas as pd
from sqlalchemy import create_engine
import mysql.connector
from datetime import datetime

# =========================
# DATABASE CONNECTION
# =========================
DB_NAME = "university_library"

# SQLAlchemy engine for pandas
engine = create_engine(f"mysql+mysqlconnector://root:@localhost:3306/{DB_NAME}")

# mysql.connector for cursor operations
conn = mysql.connector.connect(
    host="localhost",
    user="root",
    password="",
    database=DB_NAME
)
cursor = conn.cursor()

print("Connected to database.")


# =========================
# HELPER FUNCTIONS
# =========================
def normalize_department(value):
    if pd.isna(value):
        return "Unknown"
    v = str(value).strip()
    mapping = {
        "CS": "Computer Science",
        "CompSci": "Computer Science",
        "ComputerScience": "Computer Science",
        "ENG": "Engineering",
        "Engr": "Engineering",
        "Engineering": "Engineering",
        "BUS": "Business",
        "Business": "Business"
    }
    return mapping.get(v, v)


def normalize_room_number(value):
    """
    Standardize room number to format: R101, R102...
    - Removes 'Room', '-', spaces
    - If digits only => add 'R'
    """
    if pd.isna(value):
        return None
    v = str(value).strip()
    v = v.replace("Room", "").replace("-", "").strip()
    v = v.replace(" ", "")
    if v.isdigit():
        v = "R" + v
    return v if v != "" else None


def normalize_resource_type(value):
    if pd.isna(value):
        return "Unknown"
    v = str(value).strip().lower()
    mapping = {
        "e-book": "E-Book",
        "ebook": "E-Book",
        "e book": "E-Book",
        "journal": "Journal",
        "article": "Article"
    }
    return mapping.get(v, v.title())


def safe_to_datetime(series):
    return pd.to_datetime(series, errors="coerce", dayfirst=True)


# =========================
# EXTRACT
# =========================
print("Extracting data...")

books_df = pd.read_sql("SELECT * FROM book_transactions", engine)
digital_df = pd.read_excel("digital_usage.xlsx")
rooms_df = pd.read_csv("room_bookings.csv")

print("Extraction completed.")


# =========================
# TRANSFORM - BOOKS
# =========================
print("Transforming book transactions...")

# Normalize Department
books_df["Department"] = books_df.get("Department", "Unknown").apply(normalize_department)

# Convert dates
books_df["CheckoutDate"] = safe_to_datetime(books_df.get("CheckoutDate"))
books_df["ReturnDate"] = safe_to_datetime(books_df.get("ReturnDate"))

# StudentID cleaning
books_df["StudentID"] = books_df.get("StudentID").fillna("Unknown").astype(str).str.strip()

# Drop duplicates
books_df = books_df.drop_duplicates()

print("Books transformation completed.")


# =========================
# TRANSFORM - DIGITAL
# =========================
print("Transforming digital usage...")

digital_df["Date"] = safe_to_datetime(digital_df.get("Date"))

# Standardize ResourceType
digital_df["ResourceType"] = digital_df.get("ResourceType", "E-Book").apply(normalize_resource_type)

# Standardize Faculty/Department
digital_df["Faculty"] = digital_df.get("Faculty", "Unknown").apply(normalize_department)

# DownloadCount clean
digital_df["DownloadCount"] = pd.to_numeric(
    digital_df.get("DownloadCount", 0).astype(str).str.replace(",", ""),
    errors="coerce"
).fillna(0).astype(int)

# Duration
digital_df["Duration_Minutes"] = pd.to_numeric(
    digital_df.get("Duration_Minutes", 0),
    errors="coerce"
).fillna(0).astype(int)

# Detect StudentID column
student_id_col = None
for c in ["StudentID", "UserID", "User", "student_id"]:
    if c in digital_df.columns:
        student_id_col = c
        break

if student_id_col is None:
    digital_df["StudentID"] = "Unknown"
    student_id_col = "StudentID"

digital_df[student_id_col] = digital_df[student_id_col].fillna("Unknown").astype(str).str.strip()
digital_df = digital_df.drop_duplicates()

print("Digital transformation completed.")


# =========================
# TRANSFORM - ROOMS
# =========================
print("Transforming room bookings...")

rooms_df["BookingDate"] = safe_to_datetime(rooms_df.get("BookingDate"))

# RoomNumber standardization
rooms_df["RoomNumber"] = rooms_df.get("RoomNumber").apply(normalize_room_number)

# =========================
# STANDARDIZE TimeSlot
# =========================
if "TimeSlot" in rooms_df.columns:
    rooms_df["TimeSlot"] = rooms_df["TimeSlot"].astype(str).str.strip().str.upper()

    timeslot_map = {
        "AM": "Morning",
        "MORNING": "Morning",
        "8AM-10AM": "Morning",
        "8AM-12PM": "Morning",
        "08:00-10:00": "Morning",
        "08:00-12:00": "Morning",

        "PM": "Afternoon",
        "AFTERNOON": "Afternoon",
        "1PM-3PM": "Afternoon",
        "1PM-4PM": "Afternoon",
        "13:00-15:00": "Afternoon",
        "13:00-16:00": "Afternoon",

        "EVENING": "Evening",
        "5PM-7PM": "Evening",
        "17:00-19:00": "Evening",
    }

    rooms_df["TimeSlot"] = rooms_df["TimeSlot"].replace(timeslot_map)
    rooms_df.loc[rooms_df["TimeSlot"].isin(["NAN", "NONE", "NULL", ""]), "TimeSlot"] = "Unknown"
    rooms_df["TimeSlot"] = rooms_df["TimeSlot"].fillna("Unknown")
else:
    rooms_df["TimeSlot"] = "Unknown"

# StudentID
rooms_df["StudentID"] = rooms_df.get("StudentID", "Unknown").fillna("Unknown").astype(str).str.strip()

# DurationHours -> numeric
rooms_df["DurationHours"] = pd.to_numeric(rooms_df.get("DurationHours", 0), errors="coerce").fillna(0)
rooms_df = rooms_df.drop_duplicates()

print("Rooms transformation completed.")


# =========================
# LOAD TO STAGING TABLES
# =========================
print("Loading staging tables...")

books_df.to_sql("stage_book_transactions", engine, if_exists="replace", index=False)
digital_df.to_sql("stage_digital_usage", engine, if_exists="replace", index=False)
rooms_df.to_sql("stage_room_booking", engine, if_exists="replace", index=False)

print("Staging load completed.")


# =========================
# LOAD DIMENSIONS
# =========================
print("Loading dimensions...")

# -------------------------
# dim_time
# -------------------------
cursor.execute("""
INSERT INTO dim_time (full_date, day, month, quarter, year)
SELECT DISTINCT d, DAY(d), MONTH(d), QUARTER(d), YEAR(d)
FROM (
    SELECT CheckoutDate AS d FROM stage_book_transactions
    UNION
    SELECT Date FROM stage_digital_usage
    UNION
    SELECT BookingDate FROM stage_room_booking
) t
WHERE d IS NOT NULL
AND d NOT IN (SELECT full_date FROM dim_time);
""")

# -------------------------
# dim_student
# -------------------------
cursor.execute(f"""
INSERT INTO dim_student (student_code, department)
SELECT DISTINCT StudentID, Department
FROM stage_book_transactions
WHERE StudentID IS NOT NULL
AND StudentID NOT IN (SELECT student_code FROM dim_student);
""")

cursor.execute(f"""
INSERT INTO dim_student (student_code, department)
SELECT DISTINCT `{student_id_col}`, Faculty
FROM stage_digital_usage
WHERE `{student_id_col}` IS NOT NULL
AND `{student_id_col}` NOT IN (SELECT student_code FROM dim_student);
""")

cursor.execute("""
INSERT INTO dim_student (student_code, department)
SELECT DISTINCT StudentID, 'Unknown'
FROM stage_room_booking
WHERE StudentID IS NOT NULL
AND StudentID NOT IN (SELECT student_code FROM dim_student);
""")

# -------------------------
# dim_resource
# -------------------------
cursor.execute("""
INSERT INTO dim_resource (resource_type, resource_name, category)
SELECT DISTINCT 'Book', BookISBN, BookCategory
FROM stage_book_transactions
WHERE BookISBN IS NOT NULL
AND BookISBN NOT IN (SELECT resource_name FROM dim_resource)

UNION

SELECT DISTINCT 'Digital', ResourceType, ResourceType
FROM stage_digital_usage
WHERE ResourceType IS NOT NULL
AND ResourceType NOT IN (SELECT resource_name FROM dim_resource)

UNION

SELECT DISTINCT 'Room', RoomNumber, 'Study Room'
FROM stage_room_booking
WHERE RoomNumber IS NOT NULL
AND RoomNumber NOT IN (SELECT resource_name FROM dim_resource);
""")

# -------------------------
# dim_location
# -------------------------
cursor.execute("""
INSERT INTO dim_location (room_number, platform)
SELECT DISTINCT RoomNumber, 'Physical Library'
FROM stage_room_booking
WHERE RoomNumber IS NOT NULL
AND RoomNumber NOT IN (SELECT room_number FROM dim_location);
""")

cursor.execute("""
INSERT INTO dim_location (room_number, platform)
SELECT NULL, 'Digital Platform'
WHERE NOT EXISTS (
    SELECT 1 FROM dim_location WHERE platform = 'Digital Platform'
);
""")

conn.commit()
print("Dimensions loaded successfully.")


# =========================
# LOAD FACT TABLE
# =========================
print("Loading fact table...")

cursor.execute(f"""
INSERT INTO fact_library_usage
(time_id, student_id, resource_id, location_id, usage_count, duration_minutes)

-- BOOK TRANSACTIONS
SELECT
    t.time_id,
    s.student_id,
    r.resource_id,
    l.location_id,
    1 AS usage_count,
    DATEDIFF(IFNULL(bt.ReturnDate, CURDATE()), bt.CheckoutDate) AS duration_minutes
FROM stage_book_transactions bt
JOIN dim_time t ON bt.CheckoutDate = t.full_date
JOIN dim_student s ON bt.StudentID = s.student_code
JOIN dim_resource r ON bt.BookISBN = r.resource_name
JOIN dim_location l ON l.platform = 'Physical Library'

UNION ALL

-- DIGITAL USAGE
SELECT
    t.time_id,
    s.student_id,
    r.resource_id,
    l.location_id,
    du.DownloadCount AS usage_count,
    du.Duration_Minutes AS duration_minutes
FROM stage_digital_usage du
JOIN dim_time t ON du.Date = t.full_date
JOIN dim_student s ON du.`{student_id_col}` = s.student_code
JOIN dim_resource r ON du.ResourceType = r.resource_name
JOIN dim_location l ON l.platform = 'Digital Platform'

UNION ALL

-- ROOM BOOKINGS
SELECT
    t.time_id,
    s.student_id,
    r.resource_id,
    l.location_id,
    1 AS usage_count,
    rb.DurationHours * 60 AS duration_minutes
FROM stage_room_booking rb
JOIN dim_time t ON rb.BookingDate = t.full_date
JOIN dim_student s ON rb.StudentID = s.student_code
JOIN dim_resource r ON rb.RoomNumber = r.resource_name
JOIN dim_location l ON rb.RoomNumber = l.room_number;
""")

conn.commit()
print("Fact table loaded successfully.")


# =========================
# BUILD / REFRESH MONTHLY SUMMARY
# =========================
print("Refreshing monthly_usage_summary...")

cursor.execute("TRUNCATE TABLE monthly_usage_summary;")

cursor.execute("""
INSERT INTO monthly_usage_summary (year, month, total_usage)
SELECT
    t.year,
    t.month,
    SUM(f.usage_count) AS total_usage
FROM fact_library_usage f
JOIN dim_time t ON f.time_id = t.time_id
GROUP BY t.year, t.month
ORDER BY t.year, t.month;
""")

conn.commit()
print("monthly_usage_summary refreshed.")


# =========================
# ETL CONTROL
# =========================
print("Updating etl_control...")

cursor.execute("""
CREATE TABLE IF NOT EXISTS etl_control (
    process_name VARCHAR(50) PRIMARY KEY,
    last_load_date DATE
);
""")

cursor.execute("""
INSERT INTO etl_control (process_name, last_load_date)
VALUES ('library_etl', '2024-01-01')
ON DUPLICATE KEY UPDATE last_load_date = last_load_date;
""")

cursor.execute("""
UPDATE etl_control
SET last_load_date = CURDATE()
WHERE process_name = 'library_etl';
""")

conn.commit()
print("etl_control updated.")


# =========================
# FINISH
# =========================
cursor.close()
conn.close()

print("ETL Pipeline completed successfully.")
