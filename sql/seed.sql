-- ============================================================================
-- Team 5 — No6: Product Management (Mini Shop)
-- File: sql/seed.sql
-- Sample seed data for Checkpoint T2 and independent module testing (A / B / C)
--
-- Demo account passwords (bcrypt hash via PHP password_hash()):
--   admin001           / admin123   (Admin, active)
--   admin002           / admin123   (Admin, locked: actived_flag = 0)
--   user01@example.com / admin123   (User, active: status = 1)
--   user02@example.com / admin123   (User, active: status = 1)
--   locked@example.com / admin123   (User, locked: status = 2)
--   newuser@example.com/ admin123   (User, unactivated: status = 0)
-- ============================================================================

SET NAMES utf8mb4;

USE `team_5_no_6`;

SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE `order_histories`;
TRUNCATE TABLE `order_details`;
TRUNCATE TABLE `orders`;
TRUNCATE TABLE `carts`;
TRUNCATE TABLE `products`;
TRUNCATE TABLE `categories`;
TRUNCATE TABLE `users`;
TRUNCATE TABLE `admins`;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. Admins
INSERT INTO `admins` (`id`, `login_id`, `password`, `actived_flag`, `created`, `updated`) VALUES
(1, 'admin001', '$2y$10$/r7hYn1UYttTWFpXg7oFj.QHUyNqjcbR2uEfA0wrkO3owc.KpnnSW', 1, '2026-10-01 08:00:00', '2026-10-01 08:00:00'),
(2, 'admin002', '$2y$10$/r7hYn1UYttTWFpXg7oFj.QHUyNqjcbR2uEfA0wrkO3owc.KpnnSW', 0, '2026-10-01 08:05:00', '2026-10-01 08:05:00');

-- 2. Users (covers status 1, 2, 0 and reset_requested flag)
INSERT INTO `users` (`id`, `email`, `password`, `name`, `avatar`, `status`, `activation_token`, `token_expired`, `last_login`, `reset_requested`, `reset_requested_at`, `created`, `updated`) VALUES
(1, 'user01@example.com', '$2y$10$/r7hYn1UYttTWFpXg7oFj.QHUyNqjcbR2uEfA0wrkO3owc.KpnnSW', 'Nguyễn Văn An', '', 1, '', NULL, '2026-12-05 09:30:00', 0, NULL, '2026-10-10 08:00:00', '2026-12-05 09:30:00'),
(2, 'user02@example.com', '$2y$10$/r7hYn1UYttTWFpXg7oFj.QHUyNqjcbR2uEfA0wrkO3owc.KpnnSW', 'Trần Thị Bình', '', 1, '', NULL, '2026-12-06 14:15:00', 1, '2026-12-06 15:00:00', '2026-10-12 09:00:00', '2026-12-06 15:00:00'),
(3, 'locked@example.com', '$2y$10$/r7hYn1UYttTWFpXg7oFj.QHUyNqjcbR2uEfA0wrkO3owc.KpnnSW', 'Lê Văn Khóa', '', 2, '', NULL, '2026-11-01 10:00:00', 0, NULL, '2026-10-15 10:00:00', '2026-11-10 11:00:00'),
(4, 'newuser@example.com', '$2y$10$/r7hYn1UYttTWFpXg7oFj.QHUyNqjcbR2uEfA0wrkO3owc.KpnnSW', 'Phạm Thị Chưa Kích Hoạt', '', 0, 'a1b2c3d4e5f60718293a4b5c6d7e8f90a1b2c3d4e5f60718293a4b5c6d7e8f90', '2026-12-08 09:00:00', NULL, 0, NULL, '2026-12-07 09:00:00', '2026-12-07 09:00:00');

-- 3. Categories (4 visible with products, 1 visible empty for delete test, 1 hidden for No15 filter test)
INSERT INTO `categories` (`id`, `name`, `sort_order`, `visible_flag`, `created`, `updated`) VALUES
(1, 'Văn phòng phẩm', 10, 1, '2026-11-01 08:00:00', '2026-11-01 08:00:00'),
(2, 'Thiết bị máy tính', 20, 1, '2026-11-01 08:05:00', '2026-11-01 08:05:00'),
(3, 'Phụ kiện điện thoại', 30, 1, '2026-11-01 08:10:00', '2026-11-01 08:10:00'),
(4, 'Đồ gia dụng', 40, 1, '2026-11-01 08:15:00', '2026-11-01 08:15:00'),
(5, 'Sách tham khảo', 50, 1, '2026-11-01 08:20:00', '2026-11-01 08:20:00'),
(6, 'Hàng ngừng kinh doanh', 90, 0, '2026-11-01 08:25:00', '2026-11-01 08:25:00');

-- 4. Products (16 items: normal stock, low stock 1-10, out of stock 0, and 2 inside hidden category 6)
INSERT INTO `products` (`id`, `name`, `category_id`, `description`, `quantity`, `price`, `avatar`, `created`, `updated`) VALUES
(1, 'Bút bi Thiên Long TL-027', 1, 'Bút bi mực xanh đầu bi 0.5mm viết trơn, phù hợp học sinh và văn phòng.', 120, 5000, '', '2026-11-02 09:00:00', '2026-11-02 09:00:00'),
(2, 'Vở kẻ ngang Campus 200 trang', 1, 'Giấy trắng tự nhiên định lượng 70gsm, không lem mực, gáy dán bền đẹp.', 45, 18000, '', '2026-11-02 09:10:00', '2026-11-02 09:10:00'),
(3, 'Giấy in A4 Double A 80gsm', 1, 'Ram 500 tờ giấy in A4 chất lượng cao, dùng cho máy in laser và in phun.', 8, 85000, '', '2026-11-02 09:20:00', '2026-11-02 09:20:00'),
(4, 'Bấm kim số 10 Deli E0225', 1, 'Bấm kim nhỏ gọn thân kim loại, bấm tối đa 15 tờ định lượng chuẩn.', 30, 22000, '', '2026-11-02 09:30:00', '2026-11-02 09:30:00'),
(5, 'Chuột không dây Logitech M331', 2, 'Chuột không dây giảm tiếng ồn Silent Plus, pin sử dụng tới 24 tháng.', 18, 320000, '', '2026-11-03 10:00:00', '2026-11-03 10:00:00'),
(6, 'Bàn phím cơ Keychron K2 V2', 2, 'Bàn phím cơ layout 75% hỗ trợ Bluetooth và cáp USB-C, switch Brown.', 6, 1790000, '', '2026-11-03 10:15:00', '2026-11-03 10:15:00'),
(7, 'Balo laptop 15.6 inch chống sốc', 2, 'Ngăn chống sốc dày dặn, vải trượt nước, nhiều ngăn phụ tiện lợi.', 0, 450000, '', '2026-11-03 10:30:00', '2026-11-03 10:30:00'),
(8, 'USB 3.2 SanDisk Ultra 64GB', 2, 'Tốc độ đọc lên đến 130MB/s, thiết kế nắp trượt gọn nhẹ.', 35, 165000, '', '2026-11-03 10:45:00', '2026-11-03 10:45:00'),
(9, 'Giá đỡ laptop hợp kim nhôm', 2, 'Có thể gấp gọn, điều chỉnh 6 mức độ nghiêng giúp tản nhiệt tốt.', 14, 195000, '', '2026-11-04 08:30:00', '2026-11-04 08:30:00'),
(10, 'Cáp sạc nhanh USB-C Anker 1.8m', 3, 'Hỗ trợ công suất sạc tối đa 60W, vỏ bện dù chống gãy đầu cáp.', 50, 145000, '', '2026-11-04 09:00:00', '2026-11-04 09:00:00'),
(11, 'Củ sạc nhanh GaN 33W Ugreen', 3, 'Sạc nhanh PD 3.0 nhỏ gọn, tích hợp 1 cổng USB-C và 1 cổng USB-A.', 9, 285000, '', '2026-11-04 09:30:00', '2026-11-04 09:30:00'),
(12, 'Giá đỡ điện thoại để bàn xoay 360', 3, 'Chân đế nặng chắc chắn, phù hợp cho điện thoại và máy tính bảng nhỏ.', 24, 95000, '', '2026-11-04 10:00:00', '2026-11-04 10:00:00'),
(13, 'Bình giữ nhiệt LocknLock 500ml', 4, 'Chất liệu inox 304 giữ nóng và lạnh đến 8 giờ, nắp bật chống rò rỉ.', 22, 245000, '', '2026-11-05 11:00:00', '2026-11-05 11:00:00'),
(14, 'Đèn bàn học chống cận Rạng Đông', 4, 'Ánh sáng LED dịu mắt không nhấp nháy, điều chỉnh được góc chiếu.', 0, 210000, '', '2026-11-05 11:30:00', '2026-11-05 11:30:00'),
(15, 'Sản phẩm cũ trong danh mục ẩn 01', 6, 'Sản phẩm kiểm thử quy tắc danh mục ẩn không hiện trên trang mua hàng.', 10, 50000, '', '2026-11-06 08:00:00', '2026-11-06 08:00:00'),
(16, 'Sản phẩm cũ trong danh mục ẩn 02', 6, 'Sản phẩm kiểm thử thứ 2 thuộc danh mục có visible_flag = 0.', 5, 75000, '', '2026-11-06 08:10:00', '2026-11-06 08:10:00');

-- 5. Sample Orders (4 statuses for independent testing in T4/T5)
INSERT INTO `orders` (`id`, `order_code`, `user_id`, `receiver_name`, `phone`, `address`, `note`, `total_amount`, `status`, `cancel_reason`, `cancelled_by`, `created`, `updated`) VALUES
(1, 'OD20261110-0001', 1, 'Nguyễn Văn An', '0912345678', '334 Nguyễn Trãi, Thanh Xuân, Hà Nội', 'Giao giờ hành chính', 370000, 3, '', NULL, '2026-11-10 09:00:00', '2026-11-12 15:00:00'),
(2, 'OD20261120-0002', 2, 'Trần Thị Bình', '0987654321', '144 Xuân Thủy, Cầu Giấy, Hà Nội', '', 430000, 2, '', NULL, '2026-11-20 10:30:00', '2026-11-21 08:00:00'),
(3, 'OD20261201-0003', 1, 'Nguyễn Văn An', '0912345678', '334 Nguyễn Trãi, Thanh Xuân, Hà Nội', 'Gọi trước khi giao', 245000, 1, '', NULL, '2026-12-01 14:00:00', '2026-12-01 14:00:00'),
(4, 'OD20261202-0004', 2, 'Trần Thị Bình', '0987654321', '144 Xuân Thủy, Cầu Giấy, Hà Nội', '', 165000, 9, 'Đặt nhầm', 1, '2026-12-02 16:00:00', '2026-12-02 16:30:00');

INSERT INTO `order_details` (`order_id`, `product_id`, `product_name`, `price`, `quantity`, `created`) VALUES
(1, 5, 'Chuột không dây Logitech M331', 320000, 1, '2026-11-10 09:00:00'),
(1, 1, 'Bút bi Thiên Long TL-027', 5000, 10, '2026-11-10 09:00:00'),
(2, 10, 'Cáp sạc nhanh USB-C Anker 1.8m', 145000, 1, '2026-11-20 10:30:00'),
(2, 11, 'Củ sạc nhanh GaN 33W Ugreen', 285000, 1, '2026-11-20 10:30:00'),
(3, 13, 'Bình giữ nhiệt LocknLock 500ml', 245000, 1, '2026-12-01 14:00:00'),
(4, 8, 'USB 3.2 SanDisk Ultra 64GB', 165000, 1, '2026-12-02 16:00:00');

INSERT INTO `order_histories` (`order_id`, `from_status`, `to_status`, `actor_type`, `actor_id`, `note`, `created`) VALUES
(1, NULL, 1, 1, 1, 'Đặt hàng mới', '2026-11-10 09:00:00'),
(1, 1, 2, 2, 1, 'Đã bàn giao đơn vị vận chuyển', '2026-11-11 08:30:00'),
(1, 2, 3, 2, 1, 'Khách đã nhận hàng', '2026-11-12 15:00:00'),
(2, NULL, 1, 1, 2, 'Đặt hàng mới', '2026-11-20 10:30:00'),
(2, 1, 2, 2, 1, 'Đang giao hàng', '2026-11-21 08:00:00'),
(3, NULL, 1, 1, 1, 'Đặt hàng mới', '2026-12-01 14:00:00'),
(4, NULL, 1, 1, 2, 'Đặt hàng mới', '2026-12-02 16:00:00'),
(4, 1, 9, 1, 2, 'Đặt nhầm', '2026-12-02 16:30:00');
