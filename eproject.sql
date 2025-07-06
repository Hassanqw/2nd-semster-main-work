-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Jul 05, 2025 at 09:34 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.0.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `eproject`
--

-- --------------------------------------------------------

--
-- Table structure for table `admin`
--

CREATE TABLE `admin` (
  `id` int(11) NOT NULL,
  `name` varchar(200) NOT NULL,
  `email` varchar(200) NOT NULL,
  `password` varchar(200) NOT NULL,
  `role_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `admin`
--

INSERT INTO `admin` (`id`, `name`, `email`, `password`, `role_id`) VALUES
(8, 'admin', 'admin@gmail.com', '123', 1);

-- --------------------------------------------------------

--
-- Table structure for table `cpri_tests`
--

CREATE TABLE `cpri_tests` (
  `cpri_test_id` int(11) NOT NULL,
  `product_id` varchar(20) NOT NULL,
  `related_test_id` varchar(50) NOT NULL,
  `submission_date` date NOT NULL,
  `received_by` varchar(100) DEFAULT NULL,
  `test_date` date DEFAULT NULL,
  `test_report_no` varchar(50) DEFAULT NULL,
  `parameters_tested` text DEFAULT NULL,
  `observed_output` text DEFAULT NULL,
  `result` enum('Pass','Fail','Conditional Pass') NOT NULL,
  `certification_status` enum('Certified','Rejected','Pending') NOT NULL,
  `remarks` text DEFAULT NULL,
  `uploaded_report_path` varchar(255) DEFAULT NULL,
  `tested_by_cpri` varchar(100) DEFAULT NULL,
  `decision_date` date DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Triggers `cpri_tests`
--
DELIMITER $$
CREATE TRIGGER `before_insert_related_test_id` BEFORE INSERT ON `cpri_tests` FOR EACH ROW BEGIN
    DECLARE today_count INT DEFAULT 0;

    -- Count today's entries
    SELECT COUNT(*) + 1 INTO today_count
    FROM cpri_tests
    WHERE DATE(created_at) = CURDATE();

    -- Generate related_test_id like RT-20250701-001
    SET NEW.related_test_id = CONCAT(
        'RT-',
        DATE_FORMAT(CURDATE(), '%Y%m%d'),
        '-',
        LPAD(today_count, 3, '0')
    );
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_auto_test_report_no` BEFORE INSERT ON `cpri_tests` FOR EACH ROW BEGIN
  DECLARE yearCount INT;
  SELECT COUNT(*) + 1 INTO yearCount FROM cpri_tests WHERE YEAR(created_at) = YEAR(NOW());
  SET NEW.test_report_no = CONCAT('TRN-', YEAR(NOW()), '-', LPAD(yearCount, 4, '0'));
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `departments`
--

CREATE TABLE `departments` (
  `department_id` int(11) NOT NULL,
  `dept_name` varchar(100) NOT NULL,
  `location` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `departments`
--

INSERT INTO `departments` (`department_id`, `dept_name`, `location`) VALUES
(1, 'Power Testing Department', 'Building C-2'),
(2, 'Load Testing', 'Building C-2'),
(3, 'Electrical Testing', 'Building A-3'),
(4, 'Quality Assurance (QA) Department', 'Building B-3'),
(5, 'Connectors & Terminals Testing Lab', 'Building A-2');

-- --------------------------------------------------------

--
-- Table structure for table `lab_test`
--

CREATE TABLE `lab_test` (
  `test_id` varchar(50) NOT NULL,
  `product_id` varchar(20) NOT NULL,
  `testing_type_id` int(11) NOT NULL,
  `department_id` int(11) DEFAULT NULL,
  `tester_id` int(11) DEFAULT NULL,
  `test_date` date NOT NULL,
  `test_start_time` time DEFAULT NULL,
  `test_end_time` time DEFAULT NULL,
  `criteria_tested` text DEFAULT NULL,
  `observed_output` text DEFAULT NULL,
  `expected_output` text DEFAULT NULL,
  `result` enum('Pass','Fail','Pending') NOT NULL,
  `remarks` text DEFAULT NULL,
  `test_roll_number` varchar(50) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Triggers `lab_test`
--
DELIMITER $$
CREATE TRIGGER `trg_generate_test_id` BEFORE INSERT ON `lab_test` FOR EACH ROW BEGIN
    DECLARE v_product_code VARCHAR(3);
    DECLARE v_revise_code VARCHAR(2);
    DECLARE v_test_code VARCHAR(3);
    DECLARE v_roll INT;

    -- Step 1: Get Product Code & Revise Code from products
    SELECT 
        SUBSTRING(product_name, 1, 3),
        revise_code
    INTO 
        v_product_code,
        v_revise_code
    FROM products
    WHERE product_id = NEW.product_id;

    -- Step 2: Get Test Code from testing_types
    SELECT 
        LPAD(testing_type_id, 3, '0')
    INTO 
        v_test_code
    FROM testing_types
    WHERE testing_type_id = NEW.testing_type_id;

    -- Step 3: Generate Roll Number
    SELECT COUNT(*) + 1 INTO v_roll
    FROM lab_test
    WHERE product_id = NEW.product_id
      AND testing_type_id = NEW.testing_type_id;

    -- Step 4: Generate Final ID
    SET NEW.test_id = CONCAT(v_product_code, v_revise_code, v_test_code, LPAD(v_roll, 4, '0'));
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_generate_test_roll_number` BEFORE INSERT ON `lab_test` FOR EACH ROW BEGIN
  IF NEW.test_roll_number IS NULL OR NEW.test_roll_number = '' THEN
    SET NEW.test_roll_number = CONCAT(
      'ROLL_', 
      DATE_FORMAT(NOW(), '%Y%m%d_%H%i%S'), 
      '_', 
      LPAD(FLOOR(RAND()*1000), 3, '0')
    );
  END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `products`
--

CREATE TABLE `products` (
  `product_id` varchar(20) NOT NULL,
  `product_name` varchar(100) NOT NULL,
  `product_type_id` int(11) NOT NULL,
  `revise_code` varchar(10) DEFAULT NULL,
  `manufacture_no` varchar(20) DEFAULT NULL,
  `manufacture_date` date DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Triggers `products`
--
DELIMITER $$
CREATE TRIGGER `before_insert_products` BEFORE INSERT ON `products` FOR EACH ROW BEGIN
    DECLARE max_id VARCHAR(20);
    DECLARE serial INT DEFAULT 1;
    DECLARE today_prefix VARCHAR(10);

    -- 1. Prefix banaye with current date
    SET today_prefix = CONCAT('P', DATE_FORMAT(CURDATE(), '%Y%m%d'));

    -- 2. Check karein max existing ID from today
    SELECT MAX(product_id)
    INTO max_id
    FROM products
    WHERE product_id LIKE CONCAT(today_prefix, '%');

    -- 3. Agar mila, to uska serial nikaalein aur +1 karein
    IF max_id IS NOT NULL THEN
        SET serial = CAST(SUBSTRING(max_id, -3) AS UNSIGNED) + 1;
    END IF;

    -- 4. Final ID banaye with 3 digit padded serial
    SET NEW.product_id = CONCAT(today_prefix, LPAD(serial, 3, '0'));
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_generate_product_id` BEFORE INSERT ON `products` FOR EACH ROW BEGIN
    DECLARE padded_type VARCHAR(3);
    DECLARE padded_revise VARCHAR(2);
    DECLARE padded_manu VARCHAR(5);

    SET padded_type = LPAD(NEW.product_type_id, 3, '0');
    SET padded_revise = LPAD(NEW.revise_code, 2, '0');
    SET padded_manu = LPAD(NEW.manufacture_no, 5, '0');

    SET NEW.product_id = CONCAT(padded_type, padded_revise, padded_manu);
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `product_types`
--

CREATE TABLE `product_types` (
  `product_type_id` int(11) NOT NULL,
  `type_name` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `re-manufacture`
--

CREATE TABLE `re-manufacture` (
  `re-manufacture_id` varchar(50) NOT NULL,
  `re_product_id` varchar(20) DEFAULT NULL,
  `Tested_by` varchar(100) NOT NULL,
  `Department` varchar(100) NOT NULL,
  `remarks` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Triggers `re-manufacture`
--
DELIMITER $$
CREATE TRIGGER `before_insert_re_manufacture` BEFORE INSERT ON `re-manufacture` FOR EACH ROW BEGIN
    DECLARE max_id INT DEFAULT 0;
    DECLARE new_id VARCHAR(10);

    -- Get the numeric part of the max existing ID
    SELECT 
        IFNULL(MAX(CAST(SUBSTRING(`re-manufacture_id`, 3) AS UNSIGNED)), 0)
    INTO 
        max_id 
    FROM 
        `re-manufacture`;

    -- Generate new ID
    SET new_id = CONCAT('RM', LPAD(max_id + 1, 3, '0'));

    -- Assign to new row
    SET NEW.`re-manufacture_id` = new_id;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `role`
--

CREATE TABLE `role` (
  `id` int(11) NOT NULL,
  `name` varchar(200) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `role`
--

INSERT INTO `role` (`id`, `name`) VALUES
(1, 'admin'),
(2, 'tester');

-- --------------------------------------------------------

--
-- Table structure for table `testers`
--

CREATE TABLE `testers` (
  `tester_id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `email` varchar(100) DEFAULT NULL,
  `password` varchar(20) NOT NULL,
  `department_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `testers`
--

INSERT INTO `testers` (`tester_id`, `name`, `email`, `password`, `department_id`) VALUES
(1, 'kabir', 'kabir123@gmail.com', 'kabir123', 3),
(2, 'Ahmed ', 'Ahmed123@gmail.com', '12345', 3),
(3, 'Hassan', 'Hassan123@gmail.com', 'has123', 2),
(4, 'Anas', 'Anas123@gmail.com', 'anas123', 1);

-- --------------------------------------------------------

--
-- Table structure for table `testing_types`
--

CREATE TABLE `testing_types` (
  `testing_type_id` int(11) NOT NULL,
  `test_name` varchar(100) NOT NULL,
  `department_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `testing_types`
--

INSERT INTO `testing_types` (`testing_type_id`, `test_name`, `department_id`) VALUES
(1, 'Power Testing', 1),
(2, 'Components Load Test', 2),
(3, 'Hassan', 2),
(4, 'Continuity Test', 3);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `admin`
--
ALTER TABLE `admin`
  ADD PRIMARY KEY (`id`),
  ADD KEY `role_id` (`role_id`);

--
-- Indexes for table `cpri_tests`
--
ALTER TABLE `cpri_tests`
  ADD PRIMARY KEY (`cpri_test_id`),
  ADD KEY `product_id` (`product_id`),
  ADD KEY `related_test_id` (`related_test_id`);

--
-- Indexes for table `departments`
--
ALTER TABLE `departments`
  ADD PRIMARY KEY (`department_id`);

--
-- Indexes for table `lab_test`
--
ALTER TABLE `lab_test`
  ADD PRIMARY KEY (`test_id`),
  ADD KEY `product_id` (`product_id`),
  ADD KEY `testing_type_id` (`testing_type_id`),
  ADD KEY `department_id` (`department_id`),
  ADD KEY `tester_id` (`tester_id`);

--
-- Indexes for table `products`
--
ALTER TABLE `products`
  ADD PRIMARY KEY (`product_id`),
  ADD KEY `product_type_id` (`product_type_id`);

--
-- Indexes for table `product_types`
--
ALTER TABLE `product_types`
  ADD PRIMARY KEY (`product_type_id`);

--
-- Indexes for table `re-manufacture`
--
ALTER TABLE `re-manufacture`
  ADD PRIMARY KEY (`re-manufacture_id`),
  ADD KEY `Re-Product_id` (`re_product_id`);

--
-- Indexes for table `role`
--
ALTER TABLE `role`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `testers`
--
ALTER TABLE `testers`
  ADD PRIMARY KEY (`tester_id`),
  ADD KEY `department_id` (`department_id`);

--
-- Indexes for table `testing_types`
--
ALTER TABLE `testing_types`
  ADD PRIMARY KEY (`testing_type_id`),
  ADD KEY `department_id` (`department_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `admin`
--
ALTER TABLE `admin`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT for table `cpri_tests`
--
ALTER TABLE `cpri_tests`
  MODIFY `cpri_test_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `departments`
--
ALTER TABLE `departments`
  MODIFY `department_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `product_types`
--
ALTER TABLE `product_types`
  MODIFY `product_type_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `role`
--
ALTER TABLE `role`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `testers`
--
ALTER TABLE `testers`
  MODIFY `tester_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `testing_types`
--
ALTER TABLE `testing_types`
  MODIFY `testing_type_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `admin`
--
ALTER TABLE `admin`
  ADD CONSTRAINT `admin_ibfk_1` FOREIGN KEY (`role_id`) REFERENCES `role` (`id`);

--
-- Constraints for table `cpri_tests`
--
ALTER TABLE `cpri_tests`
  ADD CONSTRAINT `cpri_tests_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`);

--
-- Constraints for table `lab_test`
--
ALTER TABLE `lab_test`
  ADD CONSTRAINT `lab_test_ibfk_2` FOREIGN KEY (`testing_type_id`) REFERENCES `testing_types` (`testing_type_id`),
  ADD CONSTRAINT `lab_test_ibfk_3` FOREIGN KEY (`department_id`) REFERENCES `departments` (`department_id`),
  ADD CONSTRAINT `lab_test_ibfk_4` FOREIGN KEY (`tester_id`) REFERENCES `testers` (`tester_id`),
  ADD CONSTRAINT `lab_test_ibfk_5` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`);

--
-- Constraints for table `products`
--
ALTER TABLE `products`
  ADD CONSTRAINT `products_ibfk_1` FOREIGN KEY (`product_type_id`) REFERENCES `product_types` (`product_type_id`);

--
-- Constraints for table `testers`
--
ALTER TABLE `testers`
  ADD CONSTRAINT `testers_ibfk_1` FOREIGN KEY (`department_id`) REFERENCES `departments` (`department_id`);

--
-- Constraints for table `testing_types`
--
ALTER TABLE `testing_types`
  ADD CONSTRAINT `testing_types_ibfk_1` FOREIGN KEY (`department_id`) REFERENCES `departments` (`department_id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
