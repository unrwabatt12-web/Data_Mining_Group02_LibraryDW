-- =====================================================
-- BUSINESS_QUERIES.SQL
-- University Library Data Warehouse
-- Comprehensive Analytics & Reporting Queries
-- =====================================================

USE university_library;

-- =====================================================
-- QUERY 1: Monthly Book Checkout Trends
-- Purpose: Analyze book checkout patterns by month
-- Business Value: Identify peak usage periods for staffing
-- =====================================================

SELECT 
    t.year,
    t.month,
    -- t.month_name,
    COUNT(f.fact_id) AS total_checkouts,
    COUNT(DISTINCT f.student_id) AS unique_students,
    AVG(f.duration_minutes) AS avg_checkout_duration_days
FROM fact_library_usage f
JOIN dim_time t ON f.time_id = t.time_id
JOIN dim_resource r ON f.resource_id = r.resource_id
WHERE r.resource_type = 'Book'
GROUP BY t.year, t.month
ORDER BY t.year, t.month;

-- =====================================================
-- QUERY 2: Department-wise Resource Utilization
-- Purpose: Compare usage across academic departments
-- Business Value: Resource allocation and collection development
-- =====================================================

SELECT 
    s.department,
    COUNT(DISTINCT f.student_id) AS active_students,
    SUM(CASE WHEN r.resource_type = 'Book' THEN 1 ELSE 0 END) AS book_checkouts,
    SUM(CASE WHEN r.resource_type = 'Digital' THEN f.usage_count ELSE 0 END) AS digital_downloads,
    SUM(CASE WHEN r.resource_type = 'Room' THEN 1 ELSE 0 END) AS room_bookings,
    SUM(f.duration_minutes) AS total_usage_minutes
FROM fact_library_usage f
JOIN dim_student s ON f.student_id = s.student_id
JOIN dim_resource r ON f.resource_id = r.resource_id
GROUP BY s.department
ORDER BY total_usage_minutes DESC;

-- =====================================================
-- QUERY 3: Top 10 Most Popular Resources
-- Purpose: Identify highest-demand library materials
-- Business Value: Purchase additional copies, prioritize maintenance
-- =====================================================

SELECT 
    r.resource_name,
    r.resource_type,
    r.category,
    COUNT(f.fact_id) AS total_uses,
    COUNT(DISTINCT f.student_id) AS unique_users,
    ROUND(COUNT(f.fact_id) / COUNT(DISTINCT f.student_id), 2) AS avg_uses_per_user
FROM fact_library_usage f
JOIN dim_resource r ON f.resource_id = r.resource_id
GROUP BY r.resource_id, r.resource_name, r.resource_type, r.category
ORDER BY total_uses DESC
LIMIT 10;

-- =====================================================
-- QUERY 4: Quarterly Performance Comparison (OLAP Roll-Up)
-- Purpose: Aggregate usage by quarter for executive reporting
-- Business Value: Strategic planning and trend analysis
-- =====================================================

SELECT 
    t.year,
    t.quarter,
    CONCAT('Q', t.quarter, ' ', t.year) AS quarter_label,
    COUNT(f.fact_id) AS total_transactions,
    COUNT(DISTINCT f.student_id) AS unique_students,
    SUM(f.usage_count) AS total_usage_events,
    ROUND(SUM(f.duration_minutes) / 60, 2) AS total_hours
FROM fact_library_usage f
JOIN dim_time t ON f.time_id = t.time_id
GROUP BY t.year, t.quarter
ORDER BY t.year, t.quarter;

-- =====================================================
-- QUERY 5: Daily Usage Pattern Analysis (OLAP Drill-Down)
-- Purpose: Detailed breakdown of usage by day of week
-- Business Value: Optimize opening hours and staff schedules
-- =====================================================

SELECT 
    t.day,
    COUNT(f.fact_id) AS total_transactions,
    ROUND(AVG(f.usage_count), 2) AS avg_usage_per_transaction,
    COUNT(DISTINCT t.full_date) AS days_analyzed
FROM fact_library_usage f
JOIN dim_time t ON f.time_id = t.time_id
WHERE t.year = 2024 AND t.quarter = 1
GROUP BY t.day, t.full_date
ORDER BY t.full_date;


-- =====================================================
-- QUERY 6: Resource Category Distribution (OLAP Slicing)
-- Purpose: Analyze usage by resource category for specific period
-- Business Value: Collection development and budget allocation
-- =====================================================

SELECT 
    r.category,
    r.resource_type,
    COUNT(f.fact_id) AS usage_count,
    COUNT(DISTINCT f.student_id) AS unique_users,
    ROUND(100.0 * COUNT(f.fact_id) / SUM(COUNT(f.fact_id)) OVER(), 2) AS percentage_of_total
FROM fact_library_usage f
JOIN dim_resource r ON f.resource_id = r.resource_id
JOIN dim_time t ON f.time_id = t.time_id
WHERE t.year = 2024 AND t.quarter = 1  -- Slicing by Q1 2024
GROUP BY r.category, r.resource_type
ORDER BY usage_count DESC;

-- =====================================================
-- QUERY 7: Student Engagement Analysis (OLAP Dicing)
-- Purpose: Multi-dimensional analysis - CS students, textbooks, Q1
-- Business Value: Targeted support and resource provisioning
-- =====================================================

SELECT 
    s.department,
    r.category,
    COUNT(f.fact_id) AS checkout_count,
    COUNT(DISTINCT f.student_id) AS student_count,
    ROUND(AVG(f.duration_minutes), 2) AS avg_duration_minutes
FROM fact_library_usage f
JOIN dim_student s ON f.student_id = s.student_id
JOIN dim_resource r ON f.resource_id = r.resource_id
JOIN dim_time t ON f.time_id = t.time_id
WHERE s.department = 'Computer Science'  -- Dimension 1
    AND r.category = 'Textbook'           -- Dimension 2
    AND t.quarter = 1                     -- Dimension 3
GROUP BY s.department, r.category, t.month
ORDER BY t.month;

-- =====================================================
-- QUERY 8: Late Return Analysis
-- Purpose: Identify overdue patterns and problem areas
-- Business Value: Improve return policies and student accountability
-- =====================================================

SELECT 
    s.department,
    COUNT(f.fact_id) AS total_checkouts,
    SUM(f.usage_count) AS total_usage_count,
    ROUND(AVG(f.duration_minutes), 2) AS avg_checkout_duration_minutes
FROM fact_library_usage f
JOIN dim_student s ON f.student_id = s.student_id
GROUP BY s.department
ORDER BY total_checkouts DESC;


-- =====================================================
-- QUERY 9: Room Utilization Report
-- Purpose: Analyze study room booking patterns
-- Business Value: Space planning and resource optimization
-- =====================================================

SELECT 
    l.room_number,
    COUNT(f.fact_id) AS total_bookings,
    SUM(f.duration_minutes) / 60 AS total_hours_booked,
    ROUND(AVG(f.duration_minutes) / 60, 2) AS avg_booking_hours,
    COUNT(DISTINCT f.student_id) AS unique_users
FROM fact_library_usage f
JOIN dim_location l ON f.location_id = l.location_id
WHERE l.platform = 'Study Room'
GROUP BY l.room_number
ORDER BY total_bookings DESC;


-- =====================================================
-- QUERY 10: Year-over-Year Growth Analysis
-- Purpose: Compare current year performance to historical data
-- Business Value: Track library usage trends and growth
-- =====================================================

SELECT 
    t.year,
    t.month,
    COUNT(f.fact_id) AS monthly_transactions,
    LAG(COUNT(f.fact_id), 12) OVER (ORDER BY t.year, t.month) AS same_month_last_year,
    ROUND(
        100.0 * (COUNT(f.fact_id) - LAG(COUNT(f.fact_id), 12) OVER (ORDER BY t.year, t.month)) 
        / NULLIF(LAG(COUNT(f.fact_id), 12) OVER (ORDER BY t.year, t.month), 0),
        2
    ) AS yoy_growth_percentage
FROM fact_library_usage f
JOIN dim_time t ON f.time_id = t.time_id
GROUP BY t.year, t.month
ORDER BY t.year, t.month;

-- =====================================================
-- QUERY 11: Digital vs Physical Resource Comparison
-- Purpose: Compare usage patterns between digital and physical resources
-- Business Value: Digital transformation strategy and budget allocation
-- =====================================================

SELECT 
    CASE 
        WHEN r.resource_type IN ('Book') THEN 'Physical'
        WHEN r.resource_type IN ('Digital', 'E-Book') THEN 'Digital'
        ELSE 'Other'
    END AS format_type,
    COUNT(f.fact_id) AS total_uses,
    COUNT(DISTINCT f.student_id) AS unique_users,
    SUM(f.usage_count) AS total_usage_events,
    ROUND(AVG(f.duration_minutes), 2) AS avg_duration_minutes
FROM fact_library_usage f
JOIN dim_resource r ON f.resource_id = r.resource_id
GROUP BY format_type
ORDER BY total_uses DESC;

-- =====================================================
-- QUERY 12: Peak Usage Hours Analysis
-- Purpose: Identify busiest times for library services
-- Business Value: Staff scheduling and resource availability
-- =====================================================

SELECT 
    t.day,
    CASE 
        WHEN HOUR(t.full_date) BETWEEN 6 AND 11 THEN 'Morning (6AM-12PM)'
        WHEN HOUR(t.full_date) BETWEEN 12 AND 17 THEN 'Afternoon (12PM-6PM)'
        WHEN HOUR(t.full_date) BETWEEN 18 AND 23 THEN 'Evening (6PM-12AM)'
        ELSE 'Night (12AM-6AM)'
    END AS time_period,
    COUNT(f.fact_id) AS transaction_count,
    COUNT(DISTINCT f.student_id) AS unique_students
FROM fact_library_usage f
JOIN dim_time t ON f.time_id = t.time_id
GROUP BY t.day, time_period, DAYOFWEEK(t.full_date)
ORDER BY DAYOFWEEK(t.full_date), 
         FIELD(time_period, 'Morning (6AM-12PM)', 'Afternoon (12PM-6PM)', 'Evening (6PM-12AM)', 'Night (12AM-6AM)');


-- =====================================================
-- QUERY 13: Student Activity Segmentation
-- Purpose: Categorize students by engagement level
-- Business Value: Targeted outreach and student support programs
-- =====================================================

SELECT 
    engagement_level,
    COUNT(*) AS student_count,
    ROUND(AVG(total_checkouts), 2) AS avg_checkouts,
    ROUND(AVG(total_hours), 2) AS avg_hours
FROM (
    SELECT 
        s.student_id,
        s.student_code,
        s.department,
        COUNT(f.fact_id) AS total_checkouts,
        SUM(f.duration_minutes) / 60 AS total_hours,
        CASE 
            WHEN COUNT(f.fact_id) >= 10 THEN 'High Engagement'
            WHEN COUNT(f.fact_id) >= 5 THEN 'Medium Engagement'
            WHEN COUNT(f.fact_id) >= 1 THEN 'Low Engagement'
            ELSE 'No Engagement'
        END AS engagement_level
    FROM dim_student s
    LEFT JOIN fact_library_usage f ON s.student_id = f.student_id
    GROUP BY s.student_id, s.student_code, s.department
) student_engagement
GROUP BY engagement_level
ORDER BY FIELD(engagement_level, 'High Engagement', 'Medium Engagement', 'Low Engagement', 'No Engagement');

-- =====================================================
-- QUERY 14: Resource Availability Analysis
-- Purpose: Identify frequently unavailable resources
-- Business Value: Determine which resources need additional copies
-- =====================================================

SELECT 
    r.resource_name,
    r.category,
    COUNT(f.fact_id) AS total_checkouts,
    ROUND(AVG(f.duration_minutes), 2) AS avg_checkout_minutes,
    CASE 
        WHEN COUNT(f.fact_id) > 15 THEN 'High Demand - Need More Copies'
        WHEN COUNT(f.fact_id) > 8 THEN 'Medium Demand'
        ELSE 'Low Demand'
    END AS demand_level
FROM fact_library_usage f
JOIN dim_resource r ON f.resource_id = r.resource_id
WHERE r.resource_type = 'Book'
GROUP BY r.resource_id, r.resource_name, r.category
HAVING total_checkouts > 5
ORDER BY total_checkouts DESC;

-- =====================================================
-- QUERY 15: Comprehensive Executive Dashboard Summary
-- Purpose: High-level KPIs for executive reporting
-- Business Value: Single-view performance monitoring
-- =====================================================

SELECT *
FROM (
    SELECT 
        'Total Transactions' AS metric,
        COUNT(*) AS value,
        NULL AS department,
        NULL AS period
    FROM fact_library_usage

    UNION ALL

    SELECT 
        'Unique Active Students',
        COUNT(DISTINCT student_id),
        NULL,
        NULL
    FROM fact_library_usage

    UNION ALL

    SELECT 
        'Total Usage Hours',
        ROUND(SUM(duration_minutes) / 60, 0),
        NULL,
        NULL
    FROM fact_library_usage

    UNION ALL

    SELECT 
        'Average Transaction Duration (min)',
        ROUND(AVG(duration_minutes), 2),
        NULL,
        NULL
    FROM fact_library_usage

    UNION ALL

    SELECT 
        'Top Department by Usage',
        COUNT(*) AS value,
        s.department,
        NULL
    FROM fact_library_usage f
    JOIN dim_student s ON f.student_id = s.student_id
    GROUP BY s.department
    ORDER BY value DESC
    LIMIT 1
) AS metrics_summary;

-- =====================================================
-- END OF BUSINESS QUERIES
-- =====================================================
