-- phpMyAdmin SQL Dump
-- version 5.2.0
-- https://www.phpmyadmin.net/
--
-- Host: localhost
-- Generation Time: 07 ديسمبر 2026 الساعة 01:06
-- إصدار الخادم: 10.4.24-MariaDB
-- PHP Version: 8.1.6

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `elite_store`
--

-- --------------------------------------------------------

--
-- بنية الجدول `orders`
--

CREATE TABLE `orders` (
  `id` int(11) NOT NULL,
  `customer_name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `items_summary` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `total_price` decimal(10,2) NOT NULL,
  `STATUS` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT 'قيد التجهيز',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- إرجاع أو استيراد بيانات الجدول `orders`
--

INSERT INTO `orders` (`id`, `customer_name`, `items_summary`, `total_price`, `STATUS`, `created_at`) VALUES
(1, 'عميل المتجر', 'ساعة ذكية رياضية + عطر شرقي فاخر', '770.00', 'قيد التجهيز', '2026-12-02 02:08:59'),
(2, 'عميل المتجر', 'ساعة ذكية رياضية + حقيبة ظهر عصرية + عطر شرقي فاخر', '950.00', 'قيد التجهيز', '2026-12-02 02:19:57');

-- --------------------------------------------------------

--
-- بنية الجدول `products`
--

CREATE TABLE `products` (
  `id` int(11) NOT NULL,
  `NAME` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `category` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `price` decimal(10,2) NOT NULL,
  `icon_name` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT 'bag',
  `color_hex` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT '0xFF4F46E5',
  `image_url` text COLLATE utf8mb4_unicode_ci DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- إرجاع أو استيراد بيانات الجدول `products`
--

INSERT INTO `products` (`id`, `NAME`, `category`, `price`, `icon_name`, `color_hex`, `image_url`) VALUES
(1, 'سماعة لاسلكية برو', 'إلكترونيات', '299.00', 'headphones', '0xFF4F46E5', 'https://unsplash.com'),
(2, 'ساعة ذكية رياضية', 'ساعات', '450.00', 'watch', '0xFF0D9488', 'https://unsplash.com'),
(3, 'حقيبة ظهر عصرية', 'أزياء', '180.00', 'backpack', '0xFFD97706', 'https://unsplash.com'),
(4, 'عطر شرقي فاخر', 'عطور', '320.00', 'spa', '0xFFE11D48', 'https://unsplash.com'),
(6, 'هاتف ايفون 18 ماكس برو', 'إلكترونيات', '4700.00', 'bag', '0xFF4F46E5', 'assets/images/phone.jpg');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `products`
--
ALTER TABLE `products`
  ADD PRIMARY KEY (`id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `orders`
--
ALTER TABLE `orders`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `products`
--
ALTER TABLE `products`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
