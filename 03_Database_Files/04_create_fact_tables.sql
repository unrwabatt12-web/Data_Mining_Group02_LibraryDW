
-- 04_CREATE_FACT_TABLES.SQL
-- University Library Data Warehouse
-- Fact Tables (Star Schema Center)
-- =====================================================

USE university_library;

-- Drop fact table if exists
DROP TABLE IF EXISTS fact_library_usage;

-- Fact Table: Library Usage
-- Central fact table containing all usage metrics
-- =====================================================
CREATE TABLE fact_library_usage (
    fact_id INT AUTO_INCREMENT PRIMARY KEY,
    time_id INT NOT NULL,
    student_id INT NOT NULL,
    resource_id INT NOT NULL,
    location_id INT NOT NULL,
    usage_count INT DEFAULT 1,
    duration_minutes INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Foreign Key Constraints
    CONSTRAINT fk_time FOREIGN KEY (time_id) 
        REFERENCES dim_time(time_id) 
        ON DELETE RESTRICT ON UPDATE CASCADE,
    
    CONSTRAINT fk_student FOREIGN KEY (student_id) 
        REFERENCES dim_student(student_id) 
        ON DELETE RESTRICT ON UPDATE CASCADE,
    
    CONSTRAINT fk_resource FOREIGN KEY (resource_id) 
        REFERENCES dim_resource(resource_id) 
        ON DELETE RESTRICT ON UPDATE CASCADE,
    
    CONSTRAINT fk_location FOREIGN KEY (location_id) 
        REFERENCES dim_location(location_id) 
        ON DELETE RESTRICT ON UPDATE CASCADE,
    
    -- Indexes for query optimization
    INDEX idx_time (time_id),
    INDEX idx_student (student_id),
    INDEX idx_resource (resource_id),
    INDEX idx_location (location_id),
    INDEX idx_checkout_date (checkout_date),
    INDEX idx_composite (time_id, student_id, resource_id)
    
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- Aggregate Fact Table: Daily Usage Summary
-- Pre-aggregated metrics for faster reporting
-- =====================================================
CREATE TABLE fact_daily_usage_summary (
    summary_id INT AUTO_INCREMENT PRIMARY KEY,
    date DATE NOT NULL,
    department VARCHAR(50),
    resource_type VARCHAR(50),
    total_checkouts INT DEFAULT 0,
    total_downloads INT DEFAULT 0,
    total_room_bookings INT DEFAULT 0,
    total_duration_minutes INT DEFAULT 0,
    unique_students INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE KEY unique_daily_summary (date, department, resource_type),
    INDEX idx_date (date),
    INDEX idx_dept (department),
    INDEX idx_type (resource_type)
    
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Verify Fact Tables Creation
-- =====================================================
SHOW TABLES LIKE 'fact_%';


-- Display Table Structures
-- =====================================================
DESCRIBE fact_library_usage;
DESCRIBE fact_daily_usage_summary;


-- Check Foreign Key Constraints
-- =====================================================
SELECT 
    CONSTRAINT_NAME,
    TABLE_NAME,
    COLUMN_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'university_library'
    AND TABLE_NAME = 'fact_library_usage'
    AND REFERENCED_TABLE_NAME IS NOT NULL;

-- Verify Referential Integrity
-- =====================================================

SELECT 'Checking for orphaned fact records...' AS status;

SELECT COUNT(*) AS orphaned_time_records
FROM fact_library_usage f
LEFT JOIN dim_time t ON f.time_id = t.time_id
WHERE t.time_id IS NULL;

SELECT COUNT(*) AS orphaned_student_records
FROM fact_library_usage f
LEFT JOIN dim_student s ON f.student_id = s.student_id
WHERE s.student_id IS NULL;

SELECT COUNT(*) AS orphaned_resource_records
FROM fact_library_usage f
LEFT JOIN dim_resource r ON f.resource_id = r.resource_id
WHERE r.resource_id IS NULL;

SELECT COUNT(*) AS orphaned_location_records
FROM fact_library_usage f
LEFT JOIN dim_location l ON f.location_id = l.location_id
WHERE l.location_id IS NULL;
