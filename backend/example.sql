-- phpMyAdmin SQL Dump
-- version 5.2.1
-- Host: 127.0.0.1
-- Generation Time: May 18, 2026 at 10:34 AM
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
-- Database: `user_db`
--

-- --------------------------------------------------------
-- 1. Table structure for table `Users`
-- --------------------------------------------------------
CREATE TABLE `Users` (
  `user_id` int(11) NOT NULL,
  `username` varchar(255) NOT NULL,
  `email` varchar(255) DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `createdAt` datetime NOT NULL,
  `updatedAt` datetime NOT NULL,
  `roles` enum('user','admin') NOT NULL DEFAULT 'user',
  `credit` int(99) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

INSERT INTO `Users` (`user_id`, `username`, `email`, `password`, `createdAt`, `updatedAt`, `roles`, `credit`) VALUES
(1, 'a@gmail.com', 'a@gmail.com', '$2b$10$/4PDkRqx0g3GOjdqgPFFmeB.qSnOZffVcKcALvFfVfQgyfQV74ceu', '2026-05-14 04:21:42', '2026-05-14 04:21:42', 'user', 0),
(2, 'isrop@gmail.com', 'isrop@gmail.com', '$2b$10$OV/puIePkaFi4JkpYGbE8uSm4lvjaKShgsWKykboy4l5fn5RZchJC', '2026-05-18 07:06:18', '2026-05-18 07:06:18', 'admin', 0),
(3, 'nanda@gmail.com', 'nanda@gmail.com', '$2b$10$x5mXC1is.eUYSURjp.ZheO4RtUb.S.QekI98YT6TYVI8atpCvkHk6', '2026-05-18 07:08:31', '2026-05-18 07:08:31', 'admin', 0),
(4, 'admin@gmail.com', 'admin@gmail.com', '$2b$10$NqB2vGLjnaYne3LbiTsI9.BZjicMkkhc43fi15OpGz..9wU20LHnu', '2026-05-18 07:50:43', '2026-05-18 07:50:43', 'admin', 0),
(5, 'isrop1@gmail.com', 'isrop1@gmail.com', '$2b$10$oL5FTq3x/nel9ZsgIGYqkecgTzciaOSFJW5IjAK4kZbp.kbzpzzkO', '2026-05-18 07:54:39', '2026-05-18 07:54:39', 'admin', 0);

-- --------------------------------------------------------
-- 2. Table structure for table `Categories`
-- --------------------------------------------------------
CREATE TABLE `Categories` (
  `category_id` int(11) NOT NULL,
  `category_name` varchar(255) NOT NULL,
  `credit_per_kg` int(11) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

INSERT INTO `Categories` (`category_id`, `category_name`, `credit_per_kg`) VALUES
(1, 'Plastik', 10),
(2, 'Kertas', 8),
(3, 'Logam', 15),
(4, 'Kaca', 12),
(5, 'Elektronik', 20),
(6, 'Koran Bekas', 0),
(7, 'Koran Bekas', 0),
(8, 'Koran Bekas', 0),
(9, 'koran', 132);

-- --------------------------------------------------------
-- 3. Table structure for table `Machine`
-- --------------------------------------------------------
CREATE TABLE `Machine` (
  `machine_id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `address` text NOT NULL,
  `city` varchar(255) NOT NULL,
  `latitude` decimal(10,7) DEFAULT NULL,
  `longitude` decimal(10,7) DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `createdAt` datetime NOT NULL,
  `updatedAt` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

INSERT INTO `Machine` (`machine_id`, `name`, `address`, `city`, `latitude`, `longitude`, `is_active`, `createdAt`, `updatedAt`) VALUES
(1, 'Drop Point Malioboro', 'Jl. Malioboro No.1', 'Yogyakarta', NULL, NULL, 1, '2026-05-14 04:19:31', '2026-05-14 04:19:31'),
(2, 'Drop Point Sleman', 'Jl. Kaliurang KM 5', 'Sleman', NULL, NULL, 1, '2026-05-14 04:19:31', '2026-05-14 04:19:31');

-- --------------------------------------------------------
-- 4. Table structure for table `Donations`
-- --------------------------------------------------------
CREATE TABLE `Donations` (
  `donation_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `machine_id` int(11) NOT NULL,
  `total_credit` int(11) NOT NULL DEFAULT 0,
  `createdAt` datetime NOT NULL,
  `updatedAt` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------
-- 5. Table structure for table `Products`
-- --------------------------------------------------------
CREATE TABLE `Products` (
  `product_id` int(11) NOT NULL,
  `donation_id` int(11) DEFAULT NULL, -- Menghubungkan ke setoran sampah (Bisa NULL jika belum disetor)
  `category_id` int(11) NOT NULL,
  `weight_kg` int(10) NOT NULL,
  `createdAt` datetime NOT NULL,
  `updatedAt` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

INSERT INTO `Products` (`product_id`, `donation_id`, `category_id`, `weight_kg`, `createdAt`, `updatedAt`) VALUES
(3, NULL, 1, 1, '2026-05-14 12:23:38', '2026-05-14 12:23:38'),
(4, NULL, 3, 1, '2026-05-14 13:36:24', '2026-05-14 13:36:28'),
(5, NULL, 2, 1, '2026-05-18 07:56:07', '2026-05-18 07:56:07');

--
-- Indexes for dumped tables
--

ALTER TABLE `Categories`
  ADD PRIMARY KEY (`category_id`);

ALTER TABLE `Donations`
  ADD PRIMARY KEY (`donation_id`),
  ADD KEY `idx_donations_user` (`user_id`),
  ADD KEY `idx_donations_location` (`machine_id`);

ALTER TABLE `Machine`
  ADD PRIMARY KEY (`machine_id`);

ALTER TABLE `Products`
  ADD PRIMARY KEY (`product_id`),
  ADD KEY `idx_products_category` (`category_id`),
  ADD KEY `idx_products_donation` (`donation_id`);

ALTER TABLE `Users`
  ADD PRIMARY KEY (`user_id`),
  ADD UNIQUE KEY `uq_username` (`username`),
  ADD UNIQUE KEY `uq_email` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

ALTER TABLE `Categories`
  MODIFY `category_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

ALTER TABLE `Donations`
  MODIFY `donation_id` int(11) NOT NULL AUTO_INCREMENT;

ALTER TABLE `Machine`
  MODIFY `machine_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

ALTER TABLE `Products`
  MODIFY `product_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

ALTER TABLE `Users`
  MODIFY `user_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- Constraints for Foreign Keys (TERKONEKSI SEMUA DENGAN BENAR)
--

-- Relasi untuk tabel Donations
ALTER TABLE `Donations`
  ADD CONSTRAINT `fk_donations_location` FOREIGN KEY (`machine_id`) REFERENCES `Machine` (`machine_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_donations_user` FOREIGN KEY (`user_id`) REFERENCES `Users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE;

-- Relasi untuk tabel Products
ALTER TABLE `Products`
  ADD CONSTRAINT `fk_products_category` FOREIGN KEY (`category_id`) REFERENCES `Categories` (`category_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_products_donation` FOREIGN KEY (`donation_id`) REFERENCES `Donations` (`donation_id`) ON DELETE SET NULL ON UPDATE CASCADE;

COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;