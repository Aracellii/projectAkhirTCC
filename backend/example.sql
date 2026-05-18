-- ============================================================
-- Database: recycling_app
-- Aplikasi donasi sampah daur ulang
-- ============================================================

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";
SET NAMES utf8mb4;

CREATE DATABASE IF NOT EXISTS `recycling_app`
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_general_ci;

USE `recycling_app`;

-- ============================================================
-- 1. Users
--    role  : 'user' | 'admin'
--    credit_points terakumulasi dari setiap donasi
-- ============================================================
CREATE TABLE `Users` (
  `id`            INT(11)      NOT NULL AUTO_INCREMENT,
  `username`      VARCHAR(255) NOT NULL,
  `email`         VARCHAR(255) NOT NULL,
  `password`      VARCHAR(255) NOT NULL,
  `role`          ENUM('user','admin') NOT NULL DEFAULT 'user',
  `credit_points` INT(11)      NOT NULL DEFAULT 0,
  `createdAt`     DATETIME     NOT NULL,
  `updatedAt`     DATETIME     NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_username` (`username`),
  UNIQUE KEY `uq_email`    (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ============================================================
-- 2. ProductCategories
--    Jenis sampah: plastik, kertas, logam, kaca, dll.
--    credit_per_kg : kredit yang diberikan per kg untuk kategori ini
-- ============================================================
CREATE TABLE `ProductCategories` (
  `id`            INT(11)      NOT NULL AUTO_INCREMENT,
  `name`          VARCHAR(100) NOT NULL,
  `description`   TEXT,
  `credit_per_kg` INT(11)      NOT NULL DEFAULT 0,
  `createdAt`     DATETIME     NOT NULL,
  `updatedAt`     DATETIME     NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_category_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

INSERT INTO `ProductCategories` (`id`,`name`,`description`,`credit_per_kg`,`createdAt`,`updatedAt`) VALUES
(1, 'Plastik',  'Botol, kantong, wadah plastik', 10, NOW(), NOW()),
(2, 'Kertas',   'Koran, kardus, majalah',         8, NOW(), NOW()),
(3, 'Logam',    'Kaleng aluminium, besi tua',     15, NOW(), NOW()),
(4, 'Kaca',     'Botol kaca, pecahan kaca',       12, NOW(), NOW()),
(5, 'Elektronik','Perangkat elektronik bekas',    25, NOW(), NOW());

-- ============================================================
-- 3. Products
--    Produk/sampah yang didaftarkan oleh user.
--    status: 'pending' | 'approved' | 'rejected' | 'donated'
-- ============================================================
CREATE TABLE `Products` (
  `id`          INT(11)       NOT NULL AUTO_INCREMENT,
  `user_id`     INT(11)       NOT NULL,
  `category_id` INT(11)       NOT NULL,
  `name`        VARCHAR(255)  NOT NULL,
  `description` TEXT,
  `weight_kg`   DECIMAL(8,2)  NOT NULL DEFAULT 0.00,
  `image_url`   VARCHAR(512),
  `status`      ENUM('pending','approved','rejected','donated') NOT NULL DEFAULT 'pending',
  `admin_note`  TEXT,
  `createdAt`   DATETIME      NOT NULL,
  `updatedAt`   DATETIME      NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_products_user`     (`user_id`),
  KEY `idx_products_category` (`category_id`),
  KEY `idx_products_status`   (`status`),
  CONSTRAINT `fk_products_user`     FOREIGN KEY (`user_id`)     REFERENCES `Users`             (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_products_category` FOREIGN KEY (`category_id`) REFERENCES `ProductCategories` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ============================================================
-- 4. DonationLocations
--    Tempat/drop-point pengumpulan sampah
-- ============================================================
CREATE TABLE `DonationLocations` (
  `id`        INT(11)      NOT NULL AUTO_INCREMENT,
  `name`      VARCHAR(255) NOT NULL,
  `address`   TEXT         NOT NULL,
  `city`      VARCHAR(100) NOT NULL,
  `latitude`  DECIMAL(10,7),
  `longitude` DECIMAL(10,7),
  `is_active` TINYINT(1)   NOT NULL DEFAULT 1,
  `createdAt` DATETIME     NOT NULL,
  `updatedAt` DATETIME     NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

INSERT INTO `DonationLocations` (`id`,`name`,`address`,`city`,`is_active`,`createdAt`,`updatedAt`) VALUES
(1, 'Drop Point Malioboro', 'Jl. Malioboro No.1', 'Yogyakarta', 1, NOW(), NOW()),
(2, 'Drop Point Sleman',    'Jl. Kaliurang KM 5', 'Sleman',     1, NOW(), NOW());

-- ============================================================
-- 5. Donations
--    Header transaksi donasi (satu donasi bisa banyak produk)
--    status: 'pending' | 'confirmed' | 'completed' | 'cancelled'
-- ============================================================
CREATE TABLE `Donations` (
  `id`           INT(11)  NOT NULL AUTO_INCREMENT,
  `user_id`      INT(11)  NOT NULL,
  `location_id`  INT(11)  NOT NULL,
  `status`       ENUM('pending','confirmed','completed','cancelled') NOT NULL DEFAULT 'pending',
  `total_credit` INT(11)  NOT NULL DEFAULT 0,
  `notes`        TEXT,
  `donated_at`   DATETIME,
  `createdAt`    DATETIME NOT NULL,
  `updatedAt`    DATETIME NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_donations_user`     (`user_id`),
  KEY `idx_donations_location` (`location_id`),
  KEY `idx_donations_status`   (`status`),
  CONSTRAINT `fk_donations_user`     FOREIGN KEY (`user_id`)     REFERENCES `Users`             (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_donations_location` FOREIGN KEY (`location_id`) REFERENCES `DonationLocations` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ============================================================
-- 6. DonationItems
--    Detail produk dalam satu donasi (pivot tabel)
--    quantity_kg bisa berbeda dari Products.weight_kg
--    (bisa donasi sebagian berat)
-- ============================================================
CREATE TABLE `DonationItems` (
  `id`           INT(11)      NOT NULL AUTO_INCREMENT,
  `donation_id`  INT(11)      NOT NULL,
  `product_id`   INT(11)      NOT NULL,
  `quantity_kg`  DECIMAL(8,2) NOT NULL DEFAULT 0.00,
  `credit_earned` INT(11)     NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_di_donation` (`donation_id`),
  KEY `idx_di_product`  (`product_id`),
  CONSTRAINT `fk_di_donation` FOREIGN KEY (`donation_id`) REFERENCES `Donations` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_di_product`  FOREIGN KEY (`product_id`)  REFERENCES `Products`  (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ============================================================
-- 7. CreditLogs
--    Riwayat perubahan kredit user
--    type: 'earn' (dapat kredit) | 'redeem' (tukar kredit)
-- ============================================================
CREATE TABLE `CreditLogs` (
  `id`          INT(11)       NOT NULL AUTO_INCREMENT,
  `user_id`     INT(11)       NOT NULL,
  `donation_id` INT(11),
  `amount`      INT(11)       NOT NULL,
  `type`        ENUM('earn','redeem') NOT NULL DEFAULT 'earn',
  `note`        TEXT,
  `createdAt`   DATETIME      NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_cl_user`     (`user_id`),
  KEY `idx_cl_donation` (`donation_id`),
  CONSTRAINT `fk_cl_user`     FOREIGN KEY (`user_id`)     REFERENCES `Users`     (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_cl_donation` FOREIGN KEY (`donation_id`) REFERENCES `Donations` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
ALTER TABLE Users
    -> ADD COLUMN role VARCHAR(50) DEFAULT 'user'; 
COMMIT;

