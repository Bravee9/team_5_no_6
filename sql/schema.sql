-- ============================================================================
-- Team 5 — No6: Product Management (Mini Shop)
-- Course: MAT3542 1 - Web Application Development (HUS - VNU)
-- File: sql/schema.sql
-- Database schema matching No6_quan_ly_san_pham.md (8 core tables)
-- ============================================================================

CREATE DATABASE IF NOT EXISTS `team_5_no_6`
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE `team_5_no_6`;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS `order_histories`;
DROP TABLE IF EXISTS `order_details`;
DROP TABLE IF EXISTS `orders`;
DROP TABLE IF EXISTS `carts`;
DROP TABLE IF EXISTS `products`;
DROP TABLE IF EXISTS `categories`;
DROP TABLE IF EXISTS `users`;
DROP TABLE IF EXISTS `admins`;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. admins (created via SQL, no self-registration screen)
CREATE TABLE `admins` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `login_id` VARCHAR(20) NOT NULL,
    `password` VARCHAR(255) NOT NULL,
    `actived_flag` TINYINT(1) NOT NULL DEFAULT 1 COMMENT '0: Locked, 1: Active',
    `updated` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_admins_login_id` (`login_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. users (self-registration + email activation)
CREATE TABLE `users` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `email` VARCHAR(100) NOT NULL,
    `password` VARCHAR(255) NOT NULL,
    `name` VARCHAR(50) NOT NULL,
    `avatar` VARCHAR(250) NOT NULL DEFAULT '',
    `status` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '0: Inactive, 1: Active, 2: Locked',
    `activation_token` VARCHAR(64) NOT NULL DEFAULT '',
    `token_expired` DATETIME NULL DEFAULT NULL,
    `last_login` DATETIME NULL DEFAULT NULL,
    `reset_requested` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '0: None, 1: Requested',
    `reset_requested_at` DATETIME NULL DEFAULT NULL,
    `updated` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_users_email` (`email`),
    KEY `idx_users_status_created` (`status`, `created`),
    KEY `idx_users_activation_token` (`activation_token`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. categories
CREATE TABLE `categories` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `name` VARCHAR(50) NOT NULL,
    `sort_order` INT NOT NULL DEFAULT 0,
    `visible_flag` TINYINT(1) NOT NULL DEFAULT 1 COMMENT '1: Visible on shop, 0: Hidden',
    `updated` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_categories_name` (`name`),
    KEY `idx_categories_visible_sort` (`visible_flag`, `sort_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. products
CREATE TABLE `products` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `name` VARCHAR(100) NOT NULL,
    `category_id` INT UNSIGNED NOT NULL,
    `description` TEXT NOT NULL,
    `quantity` INT NOT NULL DEFAULT 0,
    `price` INT NOT NULL,
    `avatar` VARCHAR(250) NOT NULL DEFAULT '',
    `updated` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_products_name` (`name`),
    KEY `idx_products_category` (`category_id`),
    KEY `idx_products_price` (`price`),
    KEY `idx_products_quantity` (`quantity`),
    CONSTRAINT `fk_products_category` FOREIGN KEY (`category_id`)
        REFERENCES `categories` (`id`)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. carts
CREATE TABLE `carts` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `user_id` INT UNSIGNED NOT NULL,
    `product_id` INT UNSIGNED NOT NULL,
    `quantity` INT NOT NULL DEFAULT 1,
    `updated` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_carts_user_product` (`user_id`, `product_id`),
    CONSTRAINT `fk_carts_user` FOREIGN KEY (`user_id`)
        REFERENCES `users` (`id`)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT `fk_carts_product` FOREIGN KEY (`product_id`)
        REFERENCES `products` (`id`)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. orders
CREATE TABLE `orders` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `order_code` VARCHAR(20) NOT NULL,
    `user_id` INT UNSIGNED NOT NULL,
    `receiver_name` VARCHAR(50) NOT NULL,
    `phone` VARCHAR(15) NOT NULL,
    `address` VARCHAR(250) NOT NULL,
    `note` VARCHAR(500) NOT NULL DEFAULT '',
    `total_amount` BIGINT NOT NULL,
    `status` TINYINT(1) NOT NULL DEFAULT 1 COMMENT '1: New, 2: Shipping, 3: Completed, 9: Cancelled',
    `cancel_reason` VARCHAR(255) NOT NULL DEFAULT '',
    `cancelled_by` TINYINT(1) NULL DEFAULT NULL COMMENT '1: User, 2: Admin',
    `updated` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_orders_code` (`order_code`),
    KEY `idx_orders_user_created` (`user_id`, `created`),
    KEY `idx_orders_status_created` (`status`, `created`),
    CONSTRAINT `fk_orders_user` FOREIGN KEY (`user_id`)
        REFERENCES `users` (`id`)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. order_details (snapshots product_name & price at purchase time)
CREATE TABLE `order_details` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `order_id` INT UNSIGNED NOT NULL,
    `product_id` INT UNSIGNED NOT NULL,
    `product_name` VARCHAR(100) NOT NULL,
    `price` INT NOT NULL,
    `quantity` INT NOT NULL,
    `created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_order_details_order` (`order_id`),
    KEY `idx_order_details_product` (`product_id`),
    CONSTRAINT `fk_order_details_order` FOREIGN KEY (`order_id`)
        REFERENCES `orders` (`id`)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT `fk_order_details_product` FOREIGN KEY (`product_id`)
        REFERENCES `products` (`id`)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 8. order_histories (tracks every status transition & completion timestamp for reports)
CREATE TABLE `order_histories` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `order_id` INT UNSIGNED NOT NULL,
    `from_status` TINYINT(1) NULL DEFAULT NULL,
    `to_status` TINYINT(1) NOT NULL,
    `actor_type` TINYINT(1) NOT NULL COMMENT '1: User, 2: Admin',
    `actor_id` INT UNSIGNED NOT NULL,
    `note` VARCHAR(255) NOT NULL DEFAULT '',
    `created` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_order_histories_order` (`order_id`, `created`),
    KEY `idx_order_histories_to_status_created` (`to_status`, `created`),
    CONSTRAINT `fk_order_histories_order` FOREIGN KEY (`order_id`)
        REFERENCES `orders` (`id`)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
