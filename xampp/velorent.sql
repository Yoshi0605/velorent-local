-- VeloRent MySQL / MariaDB Schema for XAMPP (phpMyAdmin import)
-- Note: Running `npm run dev:xampp` also creates this database and tables automatically.

CREATE DATABASE IF NOT EXISTS `velorent`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `velorent`;

CREATE TABLE IF NOT EXISTS `users` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `first` VARCHAR(80) NOT NULL,
  `last` VARCHAR(80) NOT NULL,
  `email` VARCHAR(191) NOT NULL UNIQUE,
  `password_hash` VARCHAR(255) NOT NULL,
  `phone` VARCHAR(40) NOT NULL DEFAULT '',
  `license` VARCHAR(60) NOT NULL DEFAULT '',
  `license_expiry` VARCHAR(20) NULL,
  `license_file_name` VARCHAR(200) NULL,
  `license_data_url` MEDIUMTEXT NULL,
  `license_status` VARCHAR(24) NOT NULL DEFAULT 'Not uploaded',
  `dob` VARCHAR(20) NULL,
  `address` VARCHAR(300) NULL,
  `role` VARCHAR(16) NOT NULL DEFAULT 'customer',
  `banned` TINYINT(1) NOT NULL DEFAULT 0,
  `ban_reason` VARCHAR(160) NULL,
  `ban_remarks` VARCHAR(500) NULL,
  `verified` TINYINT(1) NOT NULL DEFAULT 0,
  `registered_at` VARCHAR(20) NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `sessions` (
  `token_hash` VARCHAR(64) PRIMARY KEY,
  `user_id` INT NOT NULL,
  `expires_at` BIGINT NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX `idx_sessions_user` (`user_id`),
  CONSTRAINT `fk_sessions_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `vehicles` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `owner_id` INT NOT NULL,
  `brand` VARCHAR(80) NOT NULL,
  `model` VARCHAR(80) NOT NULL,
  `year` INT NOT NULL,
  `type` VARCHAR(24) NOT NULL,
  `color` VARCHAR(50) NOT NULL,
  `plate_number` VARCHAR(30) NOT NULL,
  `seats` INT NOT NULL,
  `trans` VARCHAR(20) NOT NULL,
  `fuel` VARCHAR(20) NOT NULL,
  `rate` INT NOT NULL,
  `rating` DECIMAL(3,1) NOT NULL DEFAULT 5.0,
  `available` VARCHAR(20) NOT NULL DEFAULT 'Available',
  `hub` VARCHAR(140) NOT NULL,
  `description` TEXT NOT NULL,
  `with_driver_available` TINYINT(1) NOT NULL DEFAULT 0,
  `driver_rate` INT NOT NULL DEFAULT 0,
  `blocked_dates_json` MEDIUMTEXT NOT NULL,
  `image_url` MEDIUMTEXT NULL,
  `gallery_side` MEDIUMTEXT NULL,
  `gallery_rear` MEDIUMTEXT NULL,
  `gallery_interior` MEDIUMTEXT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX `idx_vehicles_owner` (`owner_id`),
  CONSTRAINT `fk_vehicles_owner` FOREIGN KEY (`owner_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `reservations` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `user_id` INT NOT NULL,
  `vehicle_id` INT NOT NULL,
  `start_date` VARCHAR(10) NOT NULL,
  `end_date` VARCHAR(10) NOT NULL,
  `pickup_hub` VARCHAR(140) NOT NULL,
  `with_driver` TINYINT(1) NOT NULL DEFAULT 0,
  `driver_fee_total` INT NOT NULL DEFAULT 0,
  `status` VARCHAR(24) NOT NULL DEFAULT 'Pending',
  `total` INT NOT NULL,
  `note` VARCHAR(800) NOT NULL DEFAULT '',
  `admin_note` VARCHAR(800) NULL,
  `rejection_reason` VARCHAR(500) NULL,
  `created_at` VARCHAR(20) NOT NULL,
  INDEX `idx_res_user` (`user_id`),
  INDEX `idx_res_vehicle` (`vehicle_id`, `status`),
  CONSTRAINT `fk_res_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_res_vehicle` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `payments` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `res_id` INT NOT NULL UNIQUE,
  `user_id` INT NOT NULL,
  `method` VARCHAR(32) NOT NULL,
  `account_name` VARCHAR(120) NOT NULL DEFAULT '',
  `account_number` VARCHAR(60) NOT NULL DEFAULT '',
  `ref_code` VARCHAR(120) NOT NULL,
  `amount` INT NOT NULL,
  `status` VARCHAR(24) NOT NULL DEFAULT 'Pending',
  `proof_name` VARCHAR(200) NULL,
  `proof_data_url` MEDIUMTEXT NULL,
  `rejection_reason` VARCHAR(500) NULL,
  `refund_status` VARCHAR(24) NOT NULL DEFAULT 'None',
  `refund_amount` INT NULL,
  `refund_ref` VARCHAR(80) NULL,
  `refunded_at` VARCHAR(20) NULL,
  `submitted_at` VARCHAR(20) NOT NULL,
  INDEX `idx_pay_user` (`user_id`),
  CONSTRAINT `fk_pay_res` FOREIGN KEY (`res_id`) REFERENCES `reservations`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_pay_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `feedbacks` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `reservation_id` INT NOT NULL UNIQUE,
  `vehicle_id` INT NOT NULL,
  `user_id` INT NOT NULL,
  `user_name` VARCHAR(120) NOT NULL,
  `rating` INT NOT NULL,
  `driver_rating` INT NULL,
  `comment` VARCHAR(1000) NOT NULL,
  `review_date` VARCHAR(20) NOT NULL,
  `with_driver` TINYINT(1) NOT NULL DEFAULT 0,
  INDEX `idx_fb_vehicle` (`vehicle_id`),
  CONSTRAINT `fk_fb_res` FOREIGN KEY (`reservation_id`) REFERENCES `reservations`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_fb_veh` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles`(`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_fb_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `notifications` (
  `id` VARCHAR(64) PRIMARY KEY,
  `recipient_role` VARCHAR(16) NOT NULL,
  `recipient_user_id` INT NULL,
  `title` VARCHAR(140) NOT NULL,
  `message` VARCHAR(600) NOT NULL,
  `reason` VARCHAR(500) NULL,
  `refund_amount` INT NULL,
  `kind` VARCHAR(24) NOT NULL DEFAULT 'info',
  `link` VARCHAR(180) NOT NULL,
  `is_read` TINYINT(1) NOT NULL DEFAULT 0,
  `created_at` VARCHAR(40) NOT NULL,
  INDEX `idx_notif_role_user` (`recipient_role`, `recipient_user_id`),
  CONSTRAINT `fk_notif_user` FOREIGN KEY (`recipient_user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
