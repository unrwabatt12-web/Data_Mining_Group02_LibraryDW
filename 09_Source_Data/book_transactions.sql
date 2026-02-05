-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Feb 04, 2026 at 08:22 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `university_library`
--

-- --------------------------------------------------------

--
-- Table structure for table `book_transactions`
--

CREATE TABLE `book_transactions` (
  `TransactionID` int(11) NOT NULL,
  `StudentID` varchar(20) NOT NULL,
  `BookISBN` varchar(20) NOT NULL,
  `CheckoutDate` date NOT NULL,
  `ReturnDate` date DEFAULT NULL,
  `Department` varchar(50) DEFAULT NULL,
  `BookCategory` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `book_transactions`
--

INSERT INTO `book_transactions` (`TransactionID`, `StudentID`, `BookISBN`, `CheckoutDate`, `ReturnDate`, `Department`, `BookCategory`) VALUES
(1001, 'STU-2024-001', '978-0134685991', '2024-01-05', '2024-01-20', 'CS', 'Textbook'),
(1002, 'STU-2024-002', '978-0262033848', '2024-01-08', '2024-01-25', 'Computer Science', 'Reference'),
(1003, 'STU-2024-003', '978-1491957660', '2024-10-01', NULL, 'CompSci', 'Fiction'),
(1004, 'STU-2024-004', '978-0131103627', '2024-01-12', '2024-02-01', 'ENG', 'Textbook'),
(1005, 'STU-2024-005', '978-0201616224', '2024-01-15', '2024-02-02', 'Engineering', 'Reference'),
(1006, 'STU-2024-006', '978-0596007126', '2024-01-18', NULL, 'Engr', 'Fiction'),
(1007, 'STU-2024-007', '978-0132350884', '2024-01-20', '2024-02-05', 'CS', 'Textbook'),
(1008, 'STU-2024-008', '978-0134494166', '2024-01-22', '2024-02-10', 'Computer Science', 'Reference'),
(1009, 'STU-2024-009', '978-0321356680', '2024-01-25', NULL, 'CompSci', 'Fiction'),
(1010, 'STU-2024-010', '978-0135974445', '2024-01-27', '2024-02-15', 'ENG', 'Textbook'),
(1011, 'STU-2024-011', '978-0134685991', '2024-02-01', '2024-02-18', 'Engineering', 'Textbook'),
(1012, 'STU-2024-012', '978-0262033848', '2024-02-03', NULL, 'Engr', 'Reference'),
(1013, 'STU-2024-013', '978-1491957660', '2024-02-05', '2024-02-25', 'CS', 'Fiction'),
(1014, 'STU-2024-014', '978-0131103627', '2024-02-05', '2024-02-22', 'CompSci', 'Textbook'),
(1015, 'STU-2024-015', '978-0201616224', '2024-02-08', NULL, 'Computer Science', 'Reference'),
(1016, 'STU-2024-016', '978-0596007126', '2024-02-10', '2024-03-01', 'ENG', 'Fiction'),
(1017, 'STU-2024-017', '978-0132350884', '2024-02-12', NULL, 'Engineering', 'Textbook'),
(1018, 'STU-2024-018', '978-0134494166', '2024-02-15', '2024-03-05', 'Engr', 'Reference'),
(1019, 'STU-2024-019', '978-0321356680', '2024-02-18', NULL, 'CS', 'Fiction'),
(1020, 'STU-2024-020', '978-0135974445', '2024-02-20', '2024-03-10', 'CompSci', 'Textbook');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `book_transactions`
--
ALTER TABLE `book_transactions`
  ADD PRIMARY KEY (`TransactionID`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
