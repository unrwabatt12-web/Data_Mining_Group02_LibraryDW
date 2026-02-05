
-- 03_CREATE_DIMENSION_TABLES.SQL
-- University Library Data Warehouse
-- Dimension Tables (Star Schema)
-- =====================================================

USE university_library_dw;

DROP TABLE IF EXISTS dim_location;
DROP TABLE IF EXISTS dim_resource;
DROP TABLE IF EXISTS dim_student;
DROP TABLE IF EXISTS dim_time;

-- Dimension: Time
-- Supports temporal drill-down hierarchy
-- =====================================================
CREATE TABLE dim_time (
    time_id INT AUTO_INCREMENT PRIMARY KEY,
    full_date DATE NOT NULL UNIQUE,
    day INT NOT NULL,
    month INT NOT NULL,
    quarter INT NOT NULL,
    year INT NOT NULL,
    day_name VARCHAR(10),
    month_name VARCHAR(10),
    is_weekend BOOLEAN,
    INDEX idx_date (full_date),
    INDEX idx_year_quarter (year, quarter),
    INDEX idx_year_month (year, month)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- Dimension: Student
-- Student demographics and department information
-- =====================================================
CREATE TABLE dim_student (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    student_code VARCHAR(20) NOT NULL UNIQUE,
    department VARCHAR(50) NOT NULL,
    enrollment_year INT,
    student_level VARCHAR(20),
    INDEX idx_dept (department),
    INDEX idx_code (student_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- Dimension: Resource
-- Library resources (books, digital materials, rooms)
-- =====================================================
CREATE TABLE dim_resource (
    resource_id INT AUTO_INCREMENT PRIMARY KEY,
    resource_type VARCHAR(50) NOT NULL,
    resource_name VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    isbn VARCHAR(20),
    publisher VARCHAR(100),
    publication_year INT,
    INDEX idx_type (resource_type),
    INDEX idx_category (category),
    INDEX idx_name (resource_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- Dimension: Location
-- Physical library locations and digital platforms
-- =====================================================
CREATE TABLE dim_location (
    location_id INT AUTO_INCREMENT PRIMARY KEY,
    room_number VARCHAR(20),
    platform VARCHAR(50),
    floor_level INT,
    capacity INT,
    location_type VARCHAR(30),
    INDEX idx_room (room_number),
    INDEX idx_platform (platform),
    INDEX idx_type (location_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- Verify Dimension Tables Creation
-- =====================================================
SHOW TABLES LIKE 'dim_%';

-- Display Table Structures
-- =====================================================
DESCRIBE dim_time;
DESCRIBE dim_student;
DESCRIBE dim_resource;
DESCRIBE dim_location;

-- Verify time dimension data
SELECT COUNT(*) AS total_days FROM dim_time;
SELECT * FROM dim_time WHERE year = 2024 AND month = 1 LIMIT 10;
