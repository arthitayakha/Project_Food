-- phpMyAdmin SQL Dump
-- version 5.2.0
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Mar 31, 2026 at 06:29 AM
-- Server version: 10.4.27-MariaDB
-- PHP Version: 8.1.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `food`
--

-- --------------------------------------------------------

--
-- Table structure for table `addresses`
--

CREATE TABLE `addresses` (
  `address_id` int(11) NOT NULL,
  `customer_id` int(11) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `phone` varchar(15) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `addresses`
--

INSERT INTO `addresses` (`address_id`, `customer_id`, `address`, `phone`) VALUES
(1, 2, '123 หมู่ 1 ต.เมือง อ.เมือง จ.ชลบุรี', '0123456789'),
(2, 2, '21/4 ต.บ้านบึง อ.บ้านบึง จ.ชลบุรี 20170', '0123456789'),
(14, 3, '29 ถ.สวัสดีมงคล ต.บ้านบึง อ.บ้านบึง จ.ชลบุรี 20170', '0815766144'),
(15, 5, 'dsztgsedxhy', '05402'),
(16, 6, 'swadEFGHJ', '104875284');

-- --------------------------------------------------------

--
-- Table structure for table `categories`
--

CREATE TABLE `categories` (
  `category_id` int(11) NOT NULL,
  `category_name` varchar(100) DEFAULT NULL,
  `image` varchar(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `categories`
--

INSERT INTO `categories` (`category_id`, `category_name`, `image`) VALUES
(1, 'เบอร์เกอร์', 'logo1.png'),
(2, 'ของทานเล่น', 'logo2.png'),
(3, 'ไก่ทอด', 'logo3.png'),
(4, 'ฮอตดอก', 'logo4.png'),
(5, 'เครื่องดื่ม', 'logo5.png'),
(6, 'ของหวาน', 'logo6.png'),
(7, 'เซ็ตเมนู', 'logo7.png'),
(8, 'ซอส', 'logo8.png');

-- --------------------------------------------------------

--
-- Table structure for table `customers`
--

CREATE TABLE `customers` (
  `customer_id` int(11) NOT NULL,
  `name` varchar(100) DEFAULT NULL,
  `phone` varchar(15) DEFAULT NULL,
  `username` varchar(50) DEFAULT NULL,
  `password` varchar(100) DEFAULT NULL,
  `role` varchar(20) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `customers`
--

INSERT INTO `customers` (`customer_id`, `name`, `phone`, `username`, `password`, `role`) VALUES
(1, 'Admin', '0123456789', 'admin', '1234', 'admin'),
(2, 'arthitaya', '0123456789', 'arthitaya', '1234', 'user'),
(3, 'aom', '0122345678', 'aomty', '1234', 'user'),
(4, 'aomeiei', '0123456789', 'aomeiei', '1234', 'admin'),
(5, 'film', '0231654879', 'film', '1234', 'user'),
(6, 'suki', '02188878', 'suki', '1234', 'user');

-- --------------------------------------------------------

--
-- Table structure for table `menus`
--

CREATE TABLE `menus` (
  `menu_id` int(11) NOT NULL,
  `menu_name` varchar(100) DEFAULT NULL,
  `price` decimal(10,2) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `image` varchar(255) DEFAULT NULL,
  `category_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `menus`
--

INSERT INTO `menus` (`menu_id`, `menu_name`, `price`, `description`, `image`, `category_id`) VALUES
(1, 'เบอร์เกอร์เนื้อ', '89.00', NULL, 'beef_burger.jpg', 1),
(2, 'เบอร์เกอร์ไก่', '79.00', NULL, '1774929833_8ec98b274e8752beb6fc8a70c582a048.jpeg', 1),
(3, 'เบอร์เกอร์ปลา', '85.00', NULL, '1774929881_2f61b7aeb52da7b02447bb9d0481dda5.jpeg', 1),
(4, 'ชีสเบอร์เกอร์', '95.00', NULL, '1774929913_17500094772010_ชีสเบอร์เกอร์.jpg', 1),
(5, 'ดับเบิลเบอร์เกอร์', '129.00', NULL, '1774929975_images.jpg', 1),
(6, 'เบอร์เกอร์มังสวิรัติ', '99.00', NULL, '1774930099_750x422_754509_1494579811.jpg', 1),
(7, 'เฟรนช์ฟรายส์', '49.00', NULL, '1774930130_S__5136418.jpg', 2),
(8, 'นักเก็ตไก่', '59.00', NULL, '1774930279_1.jpg', 2),
(9, 'ชีสสติ๊ก', '69.00', NULL, '1774930445_S__5136421.jpg', 2),
(10, 'หอมทอด', '55.00', NULL, '1774930457_S__5136422.jpg', 2),
(11, 'มันฝรั่งเวดจ์', '59.00', NULL, '1774930519_S__5136423.jpg', 2),
(13, 'ไก่ทอดชิ้น', '79.00', NULL, '1774930005_S__125714455.jpg', 3),
(14, 'ไก่กรอบซอสเกาหลี', '89.00', NULL, '1774930034_S__125714456.jpg', 3),
(15, 'ไก่ป๊อป', '85.00', NULL, '1774930209_S__125714457.jpg', 3),
(16, 'ไก่ทอดเซ็ต', '129.00', NULL, '1774930189_S__125714458.jpg', 3),
(17, 'ฮอตดอกคลาสสิก', '59.00', NULL, '1774930475_S__15990804.jpg', 4),
(18, 'คอร์นด็อกชีส', '69.00', NULL, '1774930617_S__15990805.jpg', 4),
(19, 'แซนวิชแฮมชีส', '65.00', NULL, '1774930323_S__15990802.jpg', 4),
(20, 'แซนวิชไก่', '69.00', NULL, '1774930337_S__15990801.jpg', 4),
(21, 'น้ำอัดลม', '29.00', NULL, '1774930760_S__125714467.jpg', 5),
(22, 'น้ำผลไม้', '35.00', NULL, '1774930777_S__125714468.jpg', 5),
(23, 'ชา / ชานม', '40.00', NULL, '1774930782_S__125714469.jpg', 5),
(24, 'กาแฟ (ร้อน/เย็น)', '45.00', NULL, '1774930808_S__125714470.jpg', 5),
(25, 'น้ำเปล่า', '15.00', NULL, '1774930825_S__125714471.jpg', 5),
(26, 'ไอศกรีมโคน', '25.00', NULL, '1774930229_S__125714459.jpg', 6),
(27, 'ซันเดย์', '35.00', NULL, '1774930370_S__125714460.jpg', 6),
(28, 'พายแอปเปิ้ล', '39.00', NULL, '1774930357_S__125714461.jpg', 6),
(29, 'เค้ก', '59.00', NULL, '1774930385_S__125714462.jpg', 6),
(30, 'โดนัท', '29.00', NULL, '1774930403_S__125714463.jpg', 6),
(31, 'เบอร์เกอร์ + เฟรนช์ฟรายส์ + เครื่องดื่ม', '129.00', NULL, '1774930501_S__125714465.jpg', 7),
(32, 'ไก่ทอด + เฟรนช์ฟรายส์ + น้ำ', '139.00', NULL, '1774930579_S__125714466.jpg', 7),
(33, 'ข้าวเเซ่บ + น้ำ + เฟรนซ์ฟรายส์', '119.00', NULL, '1774930875_S__125714472.jpg', 7),
(34, 'ซอสมะเขือเทศ', '10.00', NULL, '1774930653_unnamed.jpg', 8),
(35, 'ซอสพริก', '10.00', NULL, '1774930742__editor20240102024726_original.jpg', 8),
(36, 'ซอสมายองเนส', '15.00', NULL, '1774930749_images (1).jpg', 8),
(37, 'ซอสชีส', '20.00', NULL, '1774930953_S__15990806.jpg', 8),
(38, 'เพิ่มชีส', '25.00', NULL, '1774930968_S__125714473.jpg', 8),
(39, 'เพิ่มเบคอน', '30.00', NULL, '1774931001_S__125714474.jpg', 8);

-- --------------------------------------------------------

--
-- Table structure for table `menu_options`
--

CREATE TABLE `menu_options` (
  `menu_id` int(11) NOT NULL,
  `option_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `menu_options`
--

INSERT INTO `menu_options` (`menu_id`, `option_id`) VALUES
(1, 1),
(1, 2),
(2, 1),
(2, 2),
(3, 1),
(3, 2),
(4, 1),
(4, 2),
(5, 1),
(5, 2),
(6, 1),
(6, 2),
(13, 3),
(14, 3),
(15, 3),
(16, 3),
(17, 1),
(17, 2),
(18, 1),
(18, 2),
(19, 1),
(19, 2),
(20, 1),
(20, 2),
(21, 4),
(22, 4),
(23, 4),
(24, 4),
(25, 4),
(31, 2),
(32, 2),
(33, 2),
(34, 9);

-- --------------------------------------------------------

--
-- Table structure for table `options`
--

CREATE TABLE `options` (
  `option_id` int(11) NOT NULL,
  `option_name` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `options`
--

INSERT INTO `options` (`option_id`, `option_name`) VALUES
(1, 'เพิ่มท็อปปิ้ง'),
(2, 'เลือกซอส'),
(3, 'ระดับความเผ็ด'),
(4, 'ประเภทเครื่องดื่ม'),
(9, 'dd');

-- --------------------------------------------------------

--
-- Table structure for table `option_values`
--

CREATE TABLE `option_values` (
  `value_id` int(11) NOT NULL,
  `option_id` int(11) DEFAULT NULL,
  `value_name` varchar(100) DEFAULT NULL,
  `extra_price` decimal(10,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `option_values`
--

INSERT INTO `option_values` (`value_id`, `option_id`, `value_name`, `extra_price`) VALUES
(1, 1, 'เพิ่มชีส', '10.00'),
(2, 1, 'เพิ่มชีสพิเศษ', '20.00'),
(3, 1, 'เพิ่มเบคอน', '30.00'),
(4, 2, 'ซอสมะเขือเทศ', '0.00'),
(5, 2, 'ซอสพริก', '0.00'),
(6, 2, 'ซอสชีส', '10.00'),
(7, 3, 'ไม่เผ็ด', '0.00'),
(8, 3, 'เผ็ดน้อย', '0.00'),
(9, 3, 'เผ็ดกลาง', '0.00'),
(10, 3, 'เผ็ดมาก', '0.00'),
(11, 4, 'ร้อน', '0.00'),
(12, 4, 'เย็น', '5.00'),
(13, 4, 'ปั่น', '10.00');

-- --------------------------------------------------------

--
-- Table structure for table `orders`
--

CREATE TABLE `orders` (
  `order_id` int(11) NOT NULL,
  `customer_id` int(11) DEFAULT NULL,
  `address_id` int(11) DEFAULT NULL,
  `total_price` decimal(10,2) DEFAULT NULL,
  `status` varchar(50) DEFAULT 'pending',
  `order_date` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `orders`
--

INSERT INTO `orders` (`order_id`, `customer_id`, `address_id`, `total_price`, `status`, `order_date`) VALUES
(1, 2, 1, '99.00', 'กำลังทำ', '2026-03-30 06:42:28'),
(2, 1, NULL, '89.00', 'pending', '2026-03-30 06:42:28'),
(3, 1, NULL, '89.00', 'pending', '2026-03-30 06:42:28'),
(4, 1, NULL, '89.00', 'pending', '2026-03-30 06:42:28'),
(5, 1, NULL, '89.00', 'pending', '2026-03-30 06:42:28'),
(6, 1, NULL, '89.00', 'pending', '2026-03-30 06:42:28'),
(7, 1, NULL, '89.00', 'pending', '2026-03-30 06:42:28'),
(8, 1, NULL, '168.00', 'pending', '2026-03-30 06:42:28'),
(9, 1, NULL, '79.00', 'pending', '2026-03-30 06:42:28'),
(10, 1, NULL, '79.00', 'preparing', '2026-03-30 06:42:28'),
(11, 1, NULL, '79.00', 'preparing', '2026-03-30 06:42:28'),
(12, 1, NULL, '79.00', 'preparing', '2026-03-30 06:42:28'),
(13, 1, NULL, '79.00', 'preparing', '2026-03-30 06:42:28'),
(14, 1, NULL, '79.00', 'preparing', '2026-03-30 06:42:28'),
(15, 1, NULL, '79.00', 'preparing', '2026-03-30 06:42:28'),
(16, 1, NULL, '79.00', 'preparing', '2026-03-30 06:42:28'),
(17, 1, NULL, '79.00', 'preparing', '2026-03-30 06:42:28'),
(18, 1, NULL, '79.00', 'success', '2026-03-30 06:42:28'),
(19, 1, NULL, '79.00', 'preparing', '2026-03-30 06:42:28'),
(20, 2, 1, '79.00', 'preparing', '2026-03-30 06:42:28'),
(33, 2, 1, '326.00', 'canceled', '2026-03-30 06:42:28'),
(34, 2, 1, '95.00', 'canceled', '2026-03-30 06:42:28'),
(35, 2, 1, '79.00', 'canceled', '2026-03-30 06:42:28'),
(36, 2, 1, '168.00', 'canceled', '2026-03-30 06:42:28'),
(53, 2, 2, '214.00', 'canceled', '2026-03-30 06:42:28'),
(54, 1, 2, '214.00', 'preparing', '2026-03-30 06:42:28'),
(55, 1, 1, '144.00', 'preparing', '2026-03-30 06:42:28'),
(56, 1, 1, '89.00', 'success', '2026-03-30 06:42:28'),
(57, 1, 1, '59.00', 'canceled', '2026-03-30 06:42:28'),
(60, 1, 2, '39.00', 'success', '2026-03-30 06:42:28'),
(69, 2, 2, '59.00', 'success', '2026-03-30 13:55:13'),
(70, 3, 14, '99.00', 'success', '2026-03-30 13:56:24'),
(71, 2, 2, '99.00', 'success', '2026-03-30 14:13:26'),
(72, 3, 14, '49.00', 'success', '2026-03-30 14:16:45'),
(73, 3, 14, '59.00', 'Pending', '2026-03-31 03:03:03'),
(74, 5, 15, '129.00', 'Canceled', '2026-03-31 03:12:23'),
(75, 2, 1, '10.00', 'Pending', '2026-03-31 03:13:13'),
(76, 6, 16, '79.00', 'Pending', '2026-03-31 03:17:28'),
(77, 6, 16, '95.00', 'Pending', '2026-03-31 03:22:17'),
(78, 6, 16, '125.00', 'success', '2026-03-31 03:32:51'),
(79, 6, 16, '99.00', 'Pending', '2026-03-31 03:53:07'),
(80, 6, 16, '115.00', 'success', '2026-03-31 03:59:05'),
(81, 5, 15, '85.00', 'success', '2026-03-31 04:24:06'),
(82, 6, 16, '85.00', 'success', '2026-03-31 04:26:13');

-- --------------------------------------------------------

--
-- Table structure for table `order_details`
--

CREATE TABLE `order_details` (
  `order_detail_id` int(11) NOT NULL,
  `order_id` int(11) DEFAULT NULL,
  `menu_id` int(11) DEFAULT NULL,
  `quantity` int(11) DEFAULT NULL,
  `price` decimal(10,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `order_details`
--

INSERT INTO `order_details` (`order_detail_id`, `order_id`, `menu_id`, `quantity`, `price`) VALUES
(1, 1, 1, 1, '89.00'),
(2, 2, 1, NULL, '89.00'),
(3, 3, 1, NULL, '89.00'),
(4, 4, 1, NULL, '89.00'),
(5, 5, 1, NULL, '89.00'),
(6, 6, 1, NULL, '89.00'),
(7, 7, 1, NULL, '89.00'),
(8, 8, 1, NULL, '89.00'),
(9, 8, 2, NULL, '79.00'),
(10, 9, 2, NULL, '79.00'),
(11, 10, 2, NULL, '79.00'),
(12, 11, 2, NULL, '79.00'),
(13, 12, 2, NULL, '79.00'),
(14, 13, 2, NULL, '79.00'),
(15, 14, 2, NULL, '79.00'),
(16, 15, 2, NULL, '79.00'),
(17, 16, 2, NULL, '79.00'),
(18, 17, 2, NULL, '79.00'),
(19, 18, 2, NULL, '79.00'),
(20, 19, 2, NULL, '79.00'),
(21, 20, 2, NULL, '79.00'),
(34, 33, 2, NULL, '79.00'),
(35, 33, 2, NULL, '79.00'),
(36, 33, 2, NULL, '79.00'),
(37, 33, 1, NULL, '89.00'),
(38, 34, 4, NULL, '95.00'),
(39, 35, 2, NULL, '79.00'),
(40, 36, 1, NULL, '89.00'),
(41, 36, 2, NULL, '79.00'),
(58, 53, 32, NULL, '139.00'),
(59, 53, 27, NULL, '35.00'),
(60, 53, 23, NULL, '40.00'),
(61, 54, 32, NULL, '139.00'),
(62, 54, 27, NULL, '35.00'),
(63, 54, 23, NULL, '40.00'),
(64, 55, 3, NULL, '85.00'),
(65, 55, 8, NULL, '59.00'),
(66, 56, 1, NULL, '89.00'),
(67, 57, 8, NULL, '59.00'),
(70, 60, 28, NULL, '39.00'),
(73, 69, 8, 1, '59.00'),
(74, 70, 1, 1, '89.00'),
(75, 71, 6, 1, '99.00'),
(76, 72, 7, 1, '49.00'),
(77, 73, 8, 1, '59.00'),
(78, 74, 33, 1, '119.00'),
(79, 75, 35, 1, '10.00'),
(80, 76, 13, 1, '79.00'),
(81, 77, 4, 1, '95.00'),
(82, 78, 4, 1, '95.00'),
(83, 79, 6, 1, '99.00'),
(84, 80, 3, 1, '85.00'),
(85, 81, 15, 1, '85.00'),
(86, 82, 15, 1, '85.00');

-- --------------------------------------------------------

--
-- Table structure for table `order_detail_options`
--

CREATE TABLE `order_detail_options` (
  `id` int(11) NOT NULL,
  `order_detail_id` int(11) DEFAULT NULL,
  `value_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `order_detail_options`
--

INSERT INTO `order_detail_options` (`id`, `order_detail_id`, `value_id`) VALUES
(1, 1, 1);

-- --------------------------------------------------------

--
-- Table structure for table `payments`
--

CREATE TABLE `payments` (
  `payment_id` int(11) NOT NULL,
  `order_id` int(11) DEFAULT NULL,
  `method` varchar(50) DEFAULT NULL,
  `status` varchar(50) DEFAULT NULL,
  `slip_image` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `payments`
--

INSERT INTO `payments` (`payment_id`, `order_id`, `method`, `status`, `slip_image`) VALUES
(1, 1, 'โอนเงิน', 'ชำระแล้ว', 'slip1.jpg'),
(2, 1, 'โอนเงิน', 'ชำระแล้ว', 'slip1.jpg'),
(3, 79, 'พร้อมเพย์', 'รอตรวจสอบ', 'slip_1774929187_69cb4523e9d4c.jfif'),
(4, 80, 'พร้อมเพย์', 'รอตรวจสอบ', 'slip_1774929545_69cb468953ebc.jfif'),
(5, 81, 'พร้อมเพย์', 'รอตรวจสอบ', 'slip_1774931046_69cb4c66c0fc6.png'),
(6, 82, 'พร้อมเพย์', 'รอตรวจสอบ', 'slip_1774931173_69cb4ce5207d6.jpg');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `addresses`
--
ALTER TABLE `addresses`
  ADD PRIMARY KEY (`address_id`),
  ADD KEY `customer_id` (`customer_id`);

--
-- Indexes for table `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`category_id`);

--
-- Indexes for table `customers`
--
ALTER TABLE `customers`
  ADD PRIMARY KEY (`customer_id`);

--
-- Indexes for table `menus`
--
ALTER TABLE `menus`
  ADD PRIMARY KEY (`menu_id`),
  ADD KEY `category_id` (`category_id`);

--
-- Indexes for table `menu_options`
--
ALTER TABLE `menu_options`
  ADD PRIMARY KEY (`menu_id`,`option_id`);

--
-- Indexes for table `options`
--
ALTER TABLE `options`
  ADD PRIMARY KEY (`option_id`);

--
-- Indexes for table `option_values`
--
ALTER TABLE `option_values`
  ADD PRIMARY KEY (`value_id`),
  ADD KEY `option_id` (`option_id`);

--
-- Indexes for table `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`order_id`),
  ADD KEY `customer_id` (`customer_id`),
  ADD KEY `address_id` (`address_id`);

--
-- Indexes for table `order_details`
--
ALTER TABLE `order_details`
  ADD PRIMARY KEY (`order_detail_id`),
  ADD KEY `order_id` (`order_id`),
  ADD KEY `menu_id` (`menu_id`);

--
-- Indexes for table `order_detail_options`
--
ALTER TABLE `order_detail_options`
  ADD PRIMARY KEY (`id`),
  ADD KEY `order_detail_id` (`order_detail_id`),
  ADD KEY `value_id` (`value_id`);

--
-- Indexes for table `payments`
--
ALTER TABLE `payments`
  ADD PRIMARY KEY (`payment_id`),
  ADD KEY `order_id` (`order_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `addresses`
--
ALTER TABLE `addresses`
  MODIFY `address_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=17;

--
-- AUTO_INCREMENT for table `categories`
--
ALTER TABLE `categories`
  MODIFY `category_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `customers`
--
ALTER TABLE `customers`
  MODIFY `customer_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `menus`
--
ALTER TABLE `menus`
  MODIFY `menu_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=41;

--
-- AUTO_INCREMENT for table `options`
--
ALTER TABLE `options`
  MODIFY `option_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `option_values`
--
ALTER TABLE `option_values`
  MODIFY `value_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=17;

--
-- AUTO_INCREMENT for table `orders`
--
ALTER TABLE `orders`
  MODIFY `order_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=83;

--
-- AUTO_INCREMENT for table `order_details`
--
ALTER TABLE `order_details`
  MODIFY `order_detail_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=87;

--
-- AUTO_INCREMENT for table `order_detail_options`
--
ALTER TABLE `order_detail_options`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `payments`
--
ALTER TABLE `payments`
  MODIFY `payment_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `addresses`
--
ALTER TABLE `addresses`
  ADD CONSTRAINT `addresses_ibfk_1` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`customer_id`);

--
-- Constraints for table `menus`
--
ALTER TABLE `menus`
  ADD CONSTRAINT `menus_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `categories` (`category_id`);

--
-- Constraints for table `option_values`
--
ALTER TABLE `option_values`
  ADD CONSTRAINT `option_values_ibfk_1` FOREIGN KEY (`option_id`) REFERENCES `options` (`option_id`);

--
-- Constraints for table `orders`
--
ALTER TABLE `orders`
  ADD CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`customer_id`),
  ADD CONSTRAINT `orders_ibfk_2` FOREIGN KEY (`address_id`) REFERENCES `addresses` (`address_id`);

--
-- Constraints for table `order_details`
--
ALTER TABLE `order_details`
  ADD CONSTRAINT `order_details_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`),
  ADD CONSTRAINT `order_details_ibfk_2` FOREIGN KEY (`menu_id`) REFERENCES `menus` (`menu_id`);

--
-- Constraints for table `order_detail_options`
--
ALTER TABLE `order_detail_options`
  ADD CONSTRAINT `order_detail_options_ibfk_1` FOREIGN KEY (`order_detail_id`) REFERENCES `order_details` (`order_detail_id`),
  ADD CONSTRAINT `order_detail_options_ibfk_2` FOREIGN KEY (`value_id`) REFERENCES `option_values` (`value_id`);

--
-- Constraints for table `payments`
--
ALTER TABLE `payments`
  ADD CONSTRAINT `payments_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
