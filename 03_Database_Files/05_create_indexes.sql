
-- 05_CREATE_INDEXES.SQL
-- University Library Data Warehouse
-- Performance Optimization Indexes
-- =====================================================

USE university_library;

-- =====================================================
-- DIMENSION TABLE INDEXES
-- =====================================================

CREATE INDEX idx_time_year_month_day ON dim_time(year, month, day);
CREATE INDEX idx_time_quarter_month ON dim_time(quarter, month);
CREATE INDEX idx_student_dept_year ON dim_student(department, enrollment_year);
CREATE INDEX idx_resource_type_category ON dim_resource(resource_type, category);
CREATE INDEX idx_resource_isbn ON dim_resource(isbn);
CREATE INDEX idx_location_type_floor ON dim_location(location_type, floor_level);

-- FACT TABLE PERFORMANCE INDEXES
-- =====================================================

CREATE INDEX idx_fact_time_student ON fact_library_usage(time_id, student_id);
CREATE INDEX idx_fact_time_resource ON fact_library_usage(time_id, resource_id);
CREATE INDEX idx_fact_student_resource ON fact_library_usage(student_id, resource_id);
CREATE INDEX idx_fact_usage_count ON fact_library_usage(usage_count);
CREATE INDEX idx_fact_duration ON fact_library_usage(duration_minutes);

-- =====================================================
-- STAGING TABLE INDEXES
-- =====================================================

CREATE INDEX idx_stage_book_date ON stage_book_transactions(CheckoutDate);
CREATE INDEX idx_stage_book_student ON stage_book_transactions(StudentID);
CREATE INDEX idx_stage_book_dept ON stage_book_transactions(Department);

CREATE INDEX idx_stage_digital_date ON stage_digital_usage(Date);
CREATE INDEX idx_stage_digital_type ON stage_digital_usage(ResourceType);
CREATE INDEX idx_stage_digital_faculty ON stage_digital_usage(Faculty);

CREATE INDEX idx_stage_room_date ON stage_room_booking(BookingDate);
CREATE INDEX idx_stage_room_number ON stage_room_booking(RoomNumber);
CREATE INDEX idx_stage_room_student ON stage_room_booking(StudentID);

-- =====================================================
-- SUMMARY TABLE INDEXES
-- =====================================================

CREATE INDEX idx_summary_date_dept ON fact_daily_usage_summary(date, department);
CREATE INDEX idx_summary_date_type ON fact_daily_usage_summary(date, resource_type);
CREATE INDEX idx_summary_dept_type ON fact_daily_usage_summary(department, resource_type);

-- =====================================================
-- VERIFY INDEX CREATION
-- =====================================================

SELECT 
    TABLE_NAME,
    INDEX_NAME,
    COLUMN_NAME,
    SEQ_IN_INDEX,
    INDEX_TYPE
FROM INFORMATION_SCHEMA.STATISTICS
WHERE TABLE_SCHEMA = 'university_library'
    AND TABLE_NAME LIKE 'dim_%'
ORDER BY TABLE_NAME, INDEX_NAME, SEQ_IN_INDEX;

-- Show all indexes on fact tables
SELECT 
    TABLE_NAME,
    INDEX_NAME,
    COLUMN_NAME,
    SEQ_IN_INDEX,
    INDEX_TYPE
FROM INFORMATION_SCHEMA.STATISTICS
WHERE TABLE_SCHEMA = 'university_library'
    AND TABLE_NAME LIKE 'fact_%'
ORDER BY TABLE_NAME, INDEX_NAME, SEQ_IN_INDEX;

-- INDEX STATISTICS
-- =====================================================

-- Count indexes per table
SELECT 
    TABLE_NAME,
    COUNT(DISTINCT INDEX_NAME) AS index_count
FROM INFORMATION_SCHEMA.STATISTICS
WHERE TABLE_SCHEMA = 'university_library'
GROUP BY TABLE_NAME
ORDER BY index_count DESC;

-- ANALYZE TABLES FOR QUERY OPTIMIZATION
-- =====================================================

ANALYZE TABLE dim_time;
ANALYZE TABLE dim_student;
ANALYZE TABLE dim_resource;
ANALYZE TABLE dim_location;
ANALYZE TABLE fact_library_usage;
ANALYZE TABLE fact_daily_usage_summary;

-- =====================================================
-- COMPLETION MESSAGE
-- =====================================================
SELECT 'All indexes created and tables analyzed successfully!' AS status;
