# University Library Data Warehouse
## Group 02 - Project Submission

### Project Overview
This data warehouse solution integrates library transaction data from multiple sources into a unified analytical platform. The system implements star schema architecture, automated ETL pipelines, and comprehensive OLAP capabilities for multidimensional analysis.

### Directory Structure
```
Group02_LibraryDW/
│
├── 01_Design_Document.pdf
│   └── 15-page comprehensive design including architecture, ERD, ETL flowcharts
│
├── 02_Final_Presentation.pptx
│   └── 13-slide presentation covering problem, solution, demo, and results
│
├── 03_Database_Files/
│   ├── 01_create_database.sql - Database and schema creation
│   ├── 02_create_staging_tables.sql - ETL staging tables
│   ├── 03_create_dimension_tables.sql - Star schema dimensions
│   ├── 04_create_fact_tables.sql - Central fact table
│   ├── 05_create_indexes.sql - Performance optimization
│   ├── sample_data.sql - Test dataset
│   └── README.md - Detailed setup instructions
│
├── 04_ETL_Files/
│   ├── etl_pipeline.py - Complete ETL pipeline
│   ├── data_quality_report.pdf - Validation results
│   ├── transformation_rules.pdf - Data cleansing rules
│   └── error_log_sample.txt - Sample execution log
│
├── 05_Analytics_Package/
│   ├── business_queries.sql - 15+ analytical queries
│   ├── query_results.pdf - Sample query outputs
│   └── olap_operations_demo.pdf - OLAP demonstrations
│
├── 06_Dashboards/
│   ├── executive_dashboard.txt - KPI overview
│   ├── department_dashboard.txt - Department metrics
│   ├── operational_dashboard.txt - Real-time status
│   └── dashboard_guide.pdf - User documentation
│
├── 07_Security_Documentation/
│   ├── RBAC_policy.pdf - Role definitions
│   ├── security_implementation.pdf - Security measures
│   └── backup_recovery_plan.pdf - Disaster recovery
│
├── 08_User_Guide.pdf
│   └── 10-page non-technical end-user documentation
│
├── 09_Source_Data/
│   ├── book_transactions.sql - Original book data
│   ├── digital_usage.xlsx - Digital resource data
│   └── room_bookings.csv - Room reservation data
│
├── 10_Team_Contribution_Report.pdf
│   └── Individual contributions and lessons learned
│
└── README.md (this file)
```

### Quick Start Guide

#### Prerequisites
- MySQL Server 8.0+ or MariaDB 10.4+
- Python 3.8+ with packages: pandas, sqlalchemy, mysql-connector-python, openpyxl
- Minimum 500MB free disk space

#### Installation Steps

1. **Setup Database**
   ```bash
   cd 03_Database_Files
   mysql -u root -p < 01_create_database.sql
   mysql -u root -p university_library < 02_create_staging_tables.sql
   mysql -u root -p university_library < 03_create_dimension_tables.sql
   mysql -u root -p university_library < 04_create_fact_tables.sql
   mysql -u root -p university_library < 05_create_indexes.sql
   ```

2. **Configure ETL**
   ```bash
   cd ../04_ETL_Files
   # Edit database credentials in etl_script.py
   vim etl_pipeline.py  # Update host, user, password
   ```

3. **Run ETL Pipeline**
   ```bash
   python etl_pipeline.py
   ```

4. **Execute Analytics**
   ```bash
   cd ../05_Analytics_Package
   mysql -u root -p university_library < business_queries.sql
   ```

### System Architecture

**Data Sources:**
- Book transactions (SQL database)
- Digital resource usage (Excel)
- Room bookings (CSV)

**ETL Pipeline:**
1. Extract from heterogeneous sources
2. Transform with data cleansing and standardization
3. Load to staging → dimensions → fact tables

**Star Schema:**
- Dimension Tables: dim_time, dim_student, dim_resource, dim_location
- Fact Table: fact_library_usage
- Aggregate Table: fact_daily_usage_summary

**OLAP Operations:**
- Drill-Down: Year → Quarter → Month → Day
- Roll-Up: Day → Month → Quarter → Year
- Slicing: Single dimension filtering
- Dicing: Multi-dimensional analysis

### Key Features

✓ Automated ETL with data quality validation
✓ Star schema optimized for analytical queries
✓ Comprehensive OLAP capabilities
✓ Role-based access control (ADMIN, ANALYST, DATA_ENGINEER)
✓ 15+ pre-built business intelligence queries
✓ Executive dashboards for KPI monitoring
✓ Complete audit trail and error logging

### Security Implementation

**Authentication:**
- MySQL native authentication
- Strong password requirements

**Authorization:**
- Three-tier RBAC
- Least privilege access model
- Regular access reviews

**Data Protection:**
- SSL/TLS encryption in transit
- Audit logging for all operations
- Daily automated backups

### Performance Optimization

- Composite indexes on frequently queried columns
- Pre-aggregated summary tables
- Query execution plan optimization
- Partitioning strategy for large fact tables

### Analytics Capabilities

The system supports:
- Trend analysis (monthly, quarterly, annual)
- Department comparisons
- Resource utilization tracking
- Student engagement metrics
- Late return monitoring
- Peak usage identification
- Capacity planning

### Troubleshooting

**Database Connection Issues:**
- Verify MySQL service: `systemctl status mysql`
- Check credentials in etl_script.py
- Ensure user has proper privileges

**ETL Errors:**
- Review error_log_sample.txt for patterns
- Verify source data files exist in 09_Source_Data
- Check foreign key constraints

**Query Performance:**
- Ensure indexes created (05_create_indexes.sql)
- Run ANALYZE TABLE on all tables
- Review slow query log

### Documentation

Comprehensive documentation available in:
- 01_Design_Document.pdf - Technical architecture
- 02_Final_Presentation.pptx - Project overview
- 08_User_Guide.pdf - End-user instructions
- Individual folder README files

### Team Information

**Group 02**
- Team Member 1: Database Design & SQL Development
- Team Member 2: ETL Pipeline & Python Development
- Team Member 3: Analytics & Business Intelligence
- Team Member 4: Security & Documentation

### Support

For questions or issues:
1. Review relevant documentation in project folders
2. Check error logs for specific error messages
3. Consult database/ETL README files
4. Contact team members for clarification

### Project Statistics

- Total SQL Scripts: 6
- Lines of Python Code: 200+
- Analytical Queries: 15+
- Dimension Tables: 4
- Fact Tables: 2
- Documentation Pages: 40+

### Future Enhancements

Recommended improvements:
- Real-time streaming ETL
- Machine learning predictive models
- Interactive Power BI dashboards
- Data lake integration
- Mobile app development

---

**Project Completion Date:** January 2026
**Submitted By:** Group 02
**Course:** Data Warehousing & Business Intelligence
