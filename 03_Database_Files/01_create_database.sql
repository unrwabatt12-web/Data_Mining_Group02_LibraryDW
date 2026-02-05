
DROP DATABASE IF EXISTS university_library;

-- Create database
CREATE DATABASE university_library
CHARACTER SET utf8mb4
COLLATE utf8mb4_general_ci;

--  Use the database
USE university_library;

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
-- Triggers `fact_library_usage`
--
DELIMITER $$
CREATE TRIGGER `validate_usage` BEFORE INSERT ON `fact_library_usage` FOR EACH ROW BEGIN
    IF NEW.usage_count < 0 OR NEW.duration_minutes < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid usage_count or duration_minutes';
    END IF;
END
$$
DELIMITER ;

--
-- Table structure for table `monthly_usage_summary`
--

CREATE TABLE `monthly_usage_summary` (
  `year` int(11) DEFAULT NULL,
  `month` int(11) DEFAULT NULL,
  `total_usage` decimal(32,0) DEFAULT NULL,
  `total_duration` decimal(32,0) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;


--
-- Stand-in structure for view `vw_library_usage_details`
-- (See below for the actual view)
--
CREATE TABLE `vw_library_usage_details` (
`year` int(11)
,`month` int(11)
,`department` varchar(50)
,`resource_type` varchar(30)
,`platform` varchar(50)
,`usage_total` decimal(32,0)
,`avg_duration` decimal(14,4)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `vw_masked_students`
-- (See below for the actual view)
--
CREATE TABLE `vw_masked_students` (
`student_id` int(11)
,`masked_student_code` varchar(12)
,`department` varchar(50)
);

-- --------------------------------------------------------

--
-- Structure for view `vw_library_usage_details`
--
DROP TABLE IF EXISTS `vw_library_usage_details`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vw_library_usage_details`  AS SELECT `t`.`year` AS `year`, `t`.`month` AS `month`, `s`.`department` AS `department`, `r`.`resource_type` AS `resource_type`, `l`.`platform` AS `platform`, sum(`f`.`usage_count`) AS `usage_total`, avg(`f`.`duration_minutes`) AS `avg_duration` FROM ((((`fact_library_usage` `f` join `dim_time` `t` on(`f`.`time_id` = `t`.`time_id`)) join `dim_student` `s` on(`f`.`student_id` = `s`.`student_id`)) join `dim_resource` `r` on(`f`.`resource_id` = `r`.`resource_id`)) join `dim_location` `l` on(`f`.`location_id` = `l`.`location_id`)) GROUP BY `t`.`year`, `t`.`month`, `s`.`department`, `r`.`resource_type`, `l`.`platform` ;

-- --------------------------------------------------------

--
-- Structure for view `vw_masked_students`
--
DROP TABLE IF EXISTS `vw_masked_students`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `vw_masked_students`  AS SELECT `dim_student`.`student_id` AS `student_id`, concat('STU-****-',right(`dim_student`.`student_code`,3)) AS `masked_student_code`, `dim_student`.`department` AS `department` FROM `dim_student` ;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `book_transactions`
--
ALTER TABLE `book_transactions`
  ADD PRIMARY KEY (`TransactionID`);

--
-- Indexes for table `dim_location`
--
ALTER TABLE `dim_location`
  ADD PRIMARY KEY (`location_id`);

--
-- Indexes for table `dim_resource`
--
ALTER TABLE `dim_resource`
  ADD PRIMARY KEY (`resource_id`);

--
-- Indexes for table `dim_student`
--
ALTER TABLE `dim_student`
  ADD PRIMARY KEY (`student_id`),
  ADD KEY `idx_department` (`department`);

--
-- Indexes for table `dim_time`
--
ALTER TABLE `dim_time`
  ADD PRIMARY KEY (`time_id`);

--
-- Indexes for table `fact_library_usage`
--
ALTER TABLE `fact_library_usage`
  ADD PRIMARY KEY (`fact_id`),
  ADD KEY `time_id` (`time_id`),
  ADD KEY `student_id` (`student_id`),
  ADD KEY `resource_id` (`resource_id`),
  ADD KEY `location_id` (`location_id`),
  ADD KEY `idx_fact_time` (`time_id`),
  ADD KEY `idx_fact_student` (`student_id`),
  ADD KEY `idx_fact_resource` (`resource_id`),
  ADD KEY `idx_fact_location` (`location_id`),
  ADD KEY `idx_time` (`time_id`),
  ADD KEY `idx_student` (`student_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `dim_location`
--
ALTER TABLE `dim_location`
  MODIFY `location_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT for table `dim_resource`
--
ALTER TABLE `dim_resource`
  MODIFY `resource_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=32;

--
-- AUTO_INCREMENT for table `dim_student`
--
ALTER TABLE `dim_student`
  MODIFY `student_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=32;

--
-- AUTO_INCREMENT for table `dim_time`
--
ALTER TABLE `dim_time`
  MODIFY `time_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=32;

--
-- AUTO_INCREMENT for table `fact_library_usage`
--
ALTER TABLE `fact_library_usage`
  MODIFY `fact_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=256;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `fact_library_usage`
--
ALTER TABLE `fact_library_usage`
  ADD CONSTRAINT `fact_library_usage_ibfk_1` FOREIGN KEY (`time_id`) REFERENCES `dim_time` (`time_id`),
  ADD CONSTRAINT `fact_library_usage_ibfk_2` FOREIGN KEY (`student_id`) REFERENCES `dim_student` (`student_id`),
  ADD CONSTRAINT `fact_library_usage_ibfk_3` FOREIGN KEY (`resource_id`) REFERENCES `dim_resource` (`resource_id`),
  ADD CONSTRAINT `fact_library_usage_ibfk_4` FOREIGN KEY (`location_id`) REFERENCES `dim_location` (`location_id`),
  ADD CONSTRAINT `fk_location` FOREIGN KEY (`location_id`) REFERENCES `dim_location` (`location_id`),
  ADD CONSTRAINT `fk_resource` FOREIGN KEY (`resource_id`) REFERENCES `dim_resource` (`resource_id`),
  ADD CONSTRAINT `fk_student` FOREIGN KEY (`student_id`) REFERENCES `dim_student` (`student_id`),
  ADD CONSTRAINT `fk_time` FOREIGN KEY (`time_id`) REFERENCES `dim_time` (`time_id`);
COMMIT;

