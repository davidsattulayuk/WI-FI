-- ==============================================================
-- DATABASE DUMP: db_wifi_net
-- Untuk: Tugas Akhir Mobile Programming (Aplikasi WIFI.net)
-- Framework: CodeIgniter 4 + MySQL XAMPP
-- Dibuat: 2026-11-10
-- ==============================================================

SET FOREIGN_KEY_CHECKS=0;
SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";

CREATE DATABASE IF NOT EXISTS `db_wifi_net` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `db_wifi_net`;

-- --------------------------------------------------------
-- Table structure for table `users`
-- --------------------------------------------------------

DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `account_code` varchar(50) NOT NULL,
  `name` varchar(100) NOT NULL,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` enum('customer','admin') NOT NULL DEFAULT 'customer',
  `customer_id` varchar(50) DEFAULT NULL,
  `service_status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `subscription_fee` int(11) NOT NULL DEFAULT 150000,
  `package_name` varchar(100) NOT NULL DEFAULT 'Paket Fiber 20 Mbps',
  `speed_mbps` int(11) NOT NULL DEFAULT 20,
  `ip_router` varchar(50) NOT NULL DEFAULT '192.168.1.1',
  `mac_address` varchar(50) NOT NULL DEFAULT '-',
  `payment_status` enum('unpaid','paid') NOT NULL DEFAULT 'unpaid',
  `notifications_enabled` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` datetime DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `account_code` (`account_code`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Dumping data for table `users`
INSERT INTO `users` (`id`, `account_code`, `name`, `username`, `password`, `role`, `customer_id`, `service_status`, `subscription_fee`, `package_name`, `speed_mbps`, `ip_router`, `mac_address`, `payment_status`, `notifications_enabled`, `created_at`, `updated_at`) VALUES
(1, 'admin-wifi', 'Admin WIFI.net', 'admin', '$2y$10$k7mFcPFc60lU1L11wW/UqOG9fMpsbU5n20i8yZgK3B2h4h5I6h8eq', 'admin', NULL, 'active', 0, 'WiFi Manager Business', 0, '-', '-', 'paid', 1, '2026-11-10 14:39:13', '2026-11-10 14:39:13'),
(2, 'customer-rudi', 'Rudi Hartono', '081234567805', '$2y$10$tUlpCa5ghMpsbU5n20i8yZgK3B2h4h5I6h8eqk7mFcPFc60lU1L11', 'customer', 'WIFI-18026', 'active', 150000, 'Paket Fiber 20 Mbps', 20, '192.168.1.18', 'A4:CF:12:8D:20:5B', 'unpaid', 1, '2026-11-10 14:39:13', '2026-11-10 14:39:13'),
(3, 'customer-siti', 'Siti Aminah', '081234567806', '$2y$10$Oah3ci1HMpsbU5n20i8yZgK3B2h4h5I6h8eqk7mFcPFc60lU1L11w', 'customer', 'WIFI-18027', 'active', 150000, 'Paket Fiber 20 Mbps', 20, '192.168.1.19', 'A4:CF:12:8D:20:5C', 'paid', 1, '2026-11-10 14:39:13', '2026-11-10 14:48:41'),
(4, 'customer-dedi', 'Dedi Irawan', '081234567807', '$2y$10$wnfMLebqMpsbU5n20i8yZgK3B2h4h5I6h8eqk7mFcPFc60lU1L11w', 'customer', 'WIFI-18028', 'active', 200000, 'Paket Fiber 30 Mbps', 30, '192.168.1.20', 'A4:CF:12:8D:20:5D', 'paid', 1, '2026-11-10 14:39:13', '2026-11-10 14:39:13'),
(5, 'customer-nina', 'Nina Marlina', '081234567808', '$2y$10$LuSkgQZyMpsbU5n20i8yZgK3B2h4h5I6h8eqk7mFcPFc60lU1L11w', 'customer', 'WIFI-18029', 'active', 300000, 'Paket Fiber 20 Mbps', 20, '192.168.1.21', 'A4:CF:12:8D:20:5E', 'unpaid', 1, '2026-11-10 14:39:13', '2026-11-10 14:39:13'),
(6, 'customer-ahmad', 'Ahmad Fauzi', '081234567809', '$2y$10$dtLPrb/0MpsbU5n20i8yZgK3B2h4h5I6h8eqk7mFcPFc60lU1L11w', 'customer', 'WIFI-18030', 'active', 350000, 'Paket Fiber 50 Mbps', 50, '192.168.1.22', 'A4:CF:12:8D:20:5F', 'paid', 1, '2026-11-10 14:39:13', '2026-11-10 14:39:13');

-- --------------------------------------------------------
-- Table structure for table `invoices`
-- --------------------------------------------------------

DROP TABLE IF EXISTS `invoices`;
CREATE TABLE `invoices` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `invoice_number` varchar(50) NOT NULL,
  `user_id` int(11) NOT NULL,
  `period` varchar(50) NOT NULL,
  `package_name` varchar(100) NOT NULL,
  `amount` int(11) NOT NULL,
  `issued_date` date NOT NULL,
  `due_date` date NOT NULL,
  `status` enum('paid','unpaid') NOT NULL DEFAULT 'unpaid',
  `paid_at` datetime DEFAULT NULL,
  `paid_via` varchar(50) DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `invoice_number` (`invoice_number`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `fk_invoices_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Dumping data for table `invoices`
INSERT INTO `invoices` (`id`, `invoice_number`, `user_id`, `period`, `package_name`, `amount`, `issued_date`, `due_date`, `status`, `paid_at`, `paid_via`, `created_at`, `updated_at`) VALUES
(1, 'INV-AGU-WIFI18026', 2, 'Agustus 2026', 'Paket Fiber 20 Mbps', 150000, '2026-08-01', '2026-08-27', 'paid', '2026-08-18 10:15:00', 'BCA', '2026-11-10 14:39:13', '2026-11-10 14:39:13'),
(2, 'INV-SEP-WIFI18026', 2, 'September 2026', 'Paket Fiber 20 Mbps', 150000, '2026-09-01', '2026-09-27', 'paid', '2026-09-18 14:30:00', 'QRIS', '2026-11-10 14:39:13', '2026-11-10 14:39:13'),
(3, 'INV-OKT-WIFI18026', 2, 'Oktober 2026', 'Paket Fiber 20 Mbps', 150000, '2026-10-01', '2026-10-27', 'unpaid', NULL, NULL, '2026-11-10 14:39:13', '2026-11-10 14:39:13'),
(4, 'INV-AGU-WIFI18027', 3, 'Agustus 2026', 'Paket Fiber 20 Mbps', 150000, '2026-08-01', '2026-08-27', 'paid', '2026-08-18 10:15:00', 'BCA', '2026-11-10 14:39:13', '2026-11-10 14:39:13'),
(5, 'INV-SEP-WIFI18027', 3, 'September 2026', 'Paket Fiber 20 Mbps', 150000, '2026-09-01', '2026-09-27', 'paid', '2026-09-18 14:30:00', 'QRIS', '2026-11-10 14:39:13', '2026-11-10 14:39:13'),
(6, 'INV-OKT-WIFI18027', 3, 'Oktober 2026', 'Paket Fiber 20 Mbps', 150000, '2026-10-01', '2026-10-27', 'paid', '2026-11-10 14:48:41', 'QRIS', '2026-11-10 14:39:13', '2026-11-10 14:48:41'),
(7, 'INV-AGU-WIFI18028', 4, 'Agustus 2026', 'Paket Fiber 30 Mbps', 200000, '2026-08-01', '2026-08-27', 'paid', '2026-08-18 10:15:00', 'BCA', '2026-11-10 14:39:13', '2026-11-10 14:39:13'),
(8, 'INV-SEP-WIFI18028', 4, 'September 2026', 'Paket Fiber 30 Mbps', 200000, '2026-09-01', '2026-09-27', 'paid', '2026-09-18 14:30:00', 'QRIS', '2026-11-10 14:39:13', '2026-11-10 14:39:13'),
(9, 'INV-OKT-WIFI18028', 4, 'Oktober 2026', 'Paket Fiber 30 Mbps', 200000, '2026-10-01', '2026-10-27', 'paid', '2026-10-20 09:00:00', 'QRIS', '2026-11-10 14:39:13', '2026-11-10 14:39:13'),
(10, 'INV-AGU-WIFI18029', 5, 'Agustus 2026', 'Paket Fiber 20 Mbps', 300000, '2026-08-01', '2026-08-27', 'paid', '2026-08-18 10:15:00', 'BCA', '2026-11-10 14:39:13', '2026-11-10 14:39:13'),
(11, 'INV-SEP-WIFI18029', 5, 'September 2026', 'Paket Fiber 20 Mbps', 300000, '2026-09-01', '2026-09-27', 'paid', '2026-09-18 14:30:00', 'QRIS', '2026-11-10 14:39:13', '2026-11-10 14:39:13'),
(12, 'INV-OKT-WIFI18029', 5, 'Oktober 2026', 'Paket Fiber 20 Mbps', 300000, '2026-10-01', '2026-10-27', 'unpaid', NULL, NULL, '2026-11-10 14:39:13', '2026-11-10 14:39:13'),
(13, 'INV-AGU-WIFI18030', 6, 'Agustus 2026', 'Paket Fiber 50 Mbps', 350000, '2026-08-01', '2026-08-27', 'paid', '2026-08-18 10:15:00', 'BCA', '2026-11-10 14:39:13', '2026-11-10 14:39:13'),
(14, 'INV-SEP-WIFI18030', 6, 'September 2026', 'Paket Fiber 50 Mbps', 350000, '2026-09-01', '2026-09-27', 'paid', '2026-09-18 14:30:00', 'QRIS', '2026-11-10 14:39:13', '2026-11-10 14:39:13'),
(15, 'INV-OKT-WIFI18030', 6, 'Oktober 2026', 'Paket Fiber 50 Mbps', 350000, '2026-10-01', '2026-10-27', 'paid', '2026-10-20 09:00:00', 'QRIS', '2026-11-10 14:39:13', '2026-11-10 14:39:13');

-- --------------------------------------------------------
-- Table structure for table `expenses`
-- --------------------------------------------------------

DROP TABLE IF EXISTS `expenses`;
CREATE TABLE `expenses` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `expense_code` varchar(50) NOT NULL,
  `title` varchar(255) NOT NULL,
  `category` enum('network','maintenance','operations','other') NOT NULL DEFAULT 'operations',
  `amount` int(11) NOT NULL,
  `incurred_at` datetime NOT NULL,
  `note` text DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `expense_code` (`expense_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Dumping data for table `expenses`
INSERT INTO `expenses` (`id`, `expense_code`, `title`, `category`, `amount`, `incurred_at`, `note`, `created_at`, `updated_at`) VALUES
(1, 'expense-1', 'Perawatan perangkat OLT', 'maintenance', 175000, '2026-10-23 08:00:00', 'Pemeriksaan rutin', '2026-11-10 14:39:13', '2026-11-10 14:39:13'),
(2, 'expense-2', 'Kabel fiber optik', 'network', 120000, '2026-10-18 08:00:00', 'Penggantian jalur pelanggan', '2026-11-10 14:39:13', '2026-11-10 14:39:13'),
(3, 'expense-3', 'Router backup kantor', 'operations', 250000, '2026-10-05 10:30:00', 'Pengadaan perangkat cadangan', '2026-11-10 14:39:13', '2026-11-10 14:39:13');

-- --------------------------------------------------------
-- Table structure for table `tickets`
-- --------------------------------------------------------

DROP TABLE IF EXISTS `tickets`;
CREATE TABLE `tickets` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `category` varchar(100) NOT NULL,
  `description` text NOT NULL,
  `admin_reply` text DEFAULT NULL,
  `replied_at` datetime DEFAULT NULL,
  `status` enum('open','in_progress','resolved') NOT NULL DEFAULT 'open',
  `created_at` datetime DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `fk_tickets_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- --------------------------------------------------------
-- Table structure for table `payment_methods`
-- --------------------------------------------------------

DROP TABLE IF EXISTS `payment_methods`;
CREATE TABLE `payment_methods` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `code` varchar(50) NOT NULL,
  `title` varchar(100) NOT NULL,
  `caption` varchar(255) NOT NULL,
  `bank` varchar(50) DEFAULT NULL,
  `account_number` varchar(50) DEFAULT NULL,
  `accent` varchar(50) NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Dumping data for table `payment_methods`
INSERT INTO `payment_methods` (`id`, `code`, `title`, `caption`, `bank`, `account_number`, `accent`, `is_active`) VALUES
(1, 'qris', 'Instant QRIS', 'Semua e-wallet & m-banking', NULL, NULL, 'qris', 1),
(2, 'bca', 'Virtual Account BCA', 'Konfirmasi otomatis', 'BCA', '1234567890', 'bca', 1),
(3, 'mandiri', 'Virtual Account Mandiri', 'Konfirmasi otomatis', 'mandiri', '9876543210', 'mandiri', 1),
(4, 'bri', 'Virtual Account BRI', 'Konfirmasi otomatis', 'BRI', '5550123456', 'bri', 1),
(5, 'bsi', 'Virtual Account BSI', 'Layanan perbankan syariah', 'BSI', '7788001122', 'bsi', 1);

SET FOREIGN_KEY_CHECKS=1;
COMMIT;
