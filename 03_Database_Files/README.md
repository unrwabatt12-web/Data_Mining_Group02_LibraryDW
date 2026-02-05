# Database Setup Instructions

## University Library Data Warehouse - Database Files

### Prerequisites
- MySQL Server 8.0+
- MySQL Workbench (recommended) or command-line client
- Minimum 500MB free disk space
- Python 3.12+ (for ETL scripts)
- Required Python packages: pandas, sqlalchemy, mysql-connector-python, openpyxl

### File Execution Order

Execute the SQL scripts in the following sequence:

1. **01_create_database.sql**
   - Creates the `university_library` database
   - Sets up initial schema structure
   - Configures database parameters

2. **02_create_staging_tables.sql**
   - Creates staging tables for ETL process
   - Sets up temporary data landing zones
   - Prepares for data transformation

3. **03_create_dimension_tables.sql**
   - Creates all dimension tables (dim_time, dim_student, dim_resource, dim_location)
   - Populates dim_time with 2024 calendar dates
   - Sets up dimensional hierarchy

4. **04_create_fact_tables.sql**
   - Creates central fact table (fact_library_usage)
   - Creates aggregate summary table
   - Establishes foreign key relationships

5. **05_create_indexes.sql**
   - Creates performance optimization indexes
   - Adds composite indexes for common queries
   - Analyzes tables for query planner

6. **sample_data.sql**
   - Loads sample book transaction data
   - Provides initial test dataset

### Step-by-Step Installation

#### Method 1: MySQL Workbench

1. Open MySQL Workbench
2. Connect to your MySQL server
3. File → Open SQL Script
4. Execute scripts in order (01 through 05)
5. Verify execution with: `SHOW TABLES;`

#### Method 2: Command Line

```bash
# Navigate to database files directory
cd 03_Database_Files

# Execute scripts in order
mysql -u root -p < 01_create_database.sql
mysql -u root -p university_library < 02_create_staging_tables.sql
mysql -u root -p university_library < 03_create_dimension_tables.sql
mysql -u root -p university_library < 04_create_fact_tables.sql
mysql -u root -p university_library < 05_create_indexes.sql
mysql -u root -p university_library < sample_data.sql
```

### Verification Queries

After installation, verify the setup:

```sql
-- Check database exists
SHOW DATABASES LIKE 'university_library';

-- Verify all tables created
USE university_library;
SHOW TABLES;

-- Count records in dimension tables
SELECT 'dim_time' AS table_name, COUNT(*) AS records FROM dim_time
UNION ALL
SELECT 'dim_student', COUNT(*) FROM dim_student
UNION ALL
SELECT 'dim_resource', COUNT(*) FROM dim_resource
UNION ALL
SELECT 'dim_location', COUNT(*) FROM dim_location
UNION ALL
SELECT 'fact_library_usage', COUNT(*) FROM fact_library_usage;

-- Verify foreign key constraints
SELECT 
    TABLE_NAME,
    CONSTRAINT_NAME,
    REFERENCED_TABLE_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'university_library'
    AND REFERENCED_TABLE_NAME IS NOT NULL;
```

### Database Schema Overview

**Dimension Tables:**
- `dim_time` - Temporal hierarchy (366 days for 2024)
- `dim_student` - Student demographics and departments
- `dim_resource` - Library resources (books, digital, rooms)
- `dim_location` - Physical and digital locations

**Fact Tables:**
- `fact_library_usage` - Central fact table with all usage metrics
- `monthly_usage_summary` - Pre-aggregated monthly summaries

**Staging Tables:**
- `stage_book_transactions` - Book checkout data staging
- `stage_digital_usage` - Digital resource usage staging
- `stage_room_booking` - Room reservation staging

### Troubleshooting

**Error: Access denied for user**
- Check MySQL credentials
- Ensure user has CREATE DATABASE privilege
- Run: `GRANT ALL PRIVILEGES ON university_library.* TO 'your_user'@'localhost';`

**Error: Table already exists**
- Scripts include DROP TABLE IF EXISTS
- Manually drop database: `DROP DATABASE IF EXISTS university_library;`
- Re-run scripts

**Error: Foreign key constraint fails**
- Ensure dimension tables are created before fact tables
- Execute scripts in correct order
- Check for orphaned records in staging tables

**Performance Issues**
- Ensure indexes are created (05_create_indexes.sql)
- Run ANALYZE TABLE on all tables
- Check MySQL configuration for adequate memory

### Next Steps

After database setup:
1. Navigate to `04_ETL_Files` directory
2. Configure database connection in `etl_script.py`
3. Run ETL pipeline: `python etl_script.py`
4. Verify data load with analytics queries in `05_Analytics_Package`

### Support

For issues or questions:
- Check MySQL error log: `/var/log/mysql/error.log`
- Verify MySQL service status: `systemctl status mysql`
- Review execution output for specific error messages

### Database Configuration

Recommended MySQL settings for optimal performance:

```ini
[mysqld]
innodb_buffer_pool_size = 256M
max_connections = 150
query_cache_size = 64M
tmp_table_size = 64M
max_heap_table_size = 64M
```

Add to `/etc/mysql/my.cnf` and restart MySQL.
