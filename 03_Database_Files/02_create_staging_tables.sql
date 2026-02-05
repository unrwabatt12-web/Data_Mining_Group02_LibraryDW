
USE university_library_dw;

-- Drop staging tables if they exist
DROP TABLE IF EXISTS stage_room_booking;
DROP TABLE IF EXISTS stage_digital_usage;
DROP TABLE IF EXISTS stage_book_transactions;

-- =====================================================
-- Staging Table: Book Transactions
-- =====================================================
CREATE TABLE stage_book_transactions (
    TransactionID INT,
    StudentID VARCHAR(20),
    BookISBN VARCHAR(20),
    CheckoutDate DATE,
    ReturnDate DATE,
    Department VARCHAR(50),
    BookCategory VARCHAR(50),
    PRIMARY KEY (TransactionID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =====================================================
-- Staging Table: Digital Usage
-- =====================================================
CREATE TABLE stage_digital_usage (
    UsageID INT AUTO_INCREMENT,
    Date DATE,
    ResourceType VARCHAR(50),
    UserType VARCHAR(50),
    Faculty VARCHAR(50),
    DownloadCount INT,
    Duration_Minutes INT,
    PRIMARY KEY (UsageID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =====================================================
-- Staging Table: Room Bookings
-- =====================================================
CREATE TABLE stage_room_booking (
    BookingID INT,
    RoomNumber VARCHAR(20),
    BookingDate DATE,
    TimeSlot VARCHAR(50),
    StudentID VARCHAR(20),
    DurationHours DECIMAL(4,2),
    Purpose VARCHAR(100),
    PRIMARY KEY (BookingID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- =====================================================
-- Verify Staging Tables Creation
-- =====================================================
SHOW TABLES LIKE 'stage_%';

-- =====================================================
-- Display Table Structures
-- =====================================================
DESCRIBE stage_book_transactions;
DESCRIBE stage_digital_usage;
DESCRIBE stage_room_booking;
