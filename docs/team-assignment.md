# Bảng Phân công Công việc — Team 5 (Đề No6: Quản lý Sản phẩm — Mini Shop)

- **Học phần:** MAT3542 1 — Phát triển ứng dụng web (HUS - VNU)
- **Repository:** `team_5_no_6` (nhánh chính: `main`)
- **Lịch vấn đáp dự kiến:** Sáng 14/01/2027

## 1. Danh sách thành viên và vai trò

| Vai trò | Họ và tên | MSSV | Lớp | Ca | Email liên hệ | Trách nhiệm chính | Điểm (BB + NC) |
|---|---|---|---|---|---|---|---|
| **A (Trưởng nhóm)** | Bùi Quang Chiến | 23001837 | 68KHMT&TT | 1 | `quangchienb2005@gmail.com` | Tài khoản, phân quyền server, email, báo cáo, quản trị Git/PR | **11 BB + 2 NC** |
| **B** | Lê Khả Dũng | 23001847 | 68KHMT&TT | 2 | `23001847@hus.edu.vn` | Danh mục, sản phẩm, danh sách đơn hàng (Admin), upload ảnh | **11 BB + 0 NC** |
| **C** | Phạm Hưng | 22001598 | 67KHMT&TT | 2 | `hungls170104@gmail.com` | Mua hàng, giỏ hàng, đặt hàng transaction, xử lý & hủy đơn | **12 BB + 1 NC** |

## 2. Phân công chi tiết theo màn hình và mốc Checkpoint

| Người | Màn hình / Hạng mục | Điểm BB | Điểm NC | Mốc nộp | Trạng thái hiện tại (T2) |
|---|---|---:|---:|---|---|
| **Chung (A khởi tạo)** | `sql/schema.sql` (8 bảng) + `sql/seed.sql` (dữ liệu mẫu) + kế thừa `final-api` + Docker | — | — | **T2** | Hoàn thành trên `main` |
| **A (Chiến)** | `No1` Login + Home (T2: đăng nhập gộp, tách session, quyền server, khung 2 trang chủ; T4: quên mật khẩu) | 3 | 0 | **T2 / T4** | Hoàn thành phần T2 trên `main` |
| **A (Chiến)** | File chung: `auth.php`, `common.php`, `src/services/api.js`, `src/stores/auth.js`, `AppHeader.vue` (T2); `mail.php` (T4) | — | — | **T2 / T4** | Hoàn thành phần T2 trên `main` |
| **A (Chiến)** | `No11` [Admin] Quản lý user (khóa / mở khóa / xóa / reset mật khẩu + email) | 2 | 0 | T4 | Chờ mốc T4 |
| **A (Chiến)** | `No12` [User] Đăng ký + email kích hoạt | 2 | 0 | T4 | Chờ mốc T4 |
| **A (Chiến)** | `No13` [User] Kích hoạt email | 1 | 0 | T4 | Chờ mốc T4 |
| **A (Chiến)** | `No14` [User] Hồ sơ | 2 | 0 | T5 | Chờ mốc T5 |
| **A (Chiến)** | `No10` [Admin] Báo cáo bán hàng — **NC:** 2 biểu đồ Chart.js | 1 | 1 | T5 | Chờ mốc T5 |
| **A (Chiến)** | *BATCH* Xóa user chưa kích hoạt (`batch/delete_inactive_users.php`) | 0 | 1 | NC: T5 | Chờ mốc T5 |
| **B (Dũng)** | `No2` [Admin] Danh mục > tìm kiếm (phân trang 10/20, đếm SP, xóa an toàn) | 1 | 0 | **T2** | Đang làm trên nhánh `feat/role-b-t2-categories` |
| **B (Dũng)** | `No3` [Admin] Danh mục > Đăng ký (3 bước: Nhập -> Xác nhận -> Hoàn tất) | 1 | 0 | **T2** | Đang làm trên nhánh `feat/role-b-t2-categories` |
| **B (Dũng)** | `No4` [Admin] Danh mục > Sửa (3 bước) | 1 | 0 | T4 | Chờ mốc T4 |
| **B (Dũng)** | `No5` [Admin] Sản phẩm > tìm kiếm (đủ lọc, popup xem ảnh, xóa an toàn) | 2 | 0 | T4 | Chờ mốc T4 |
| **B (Dũng)** | `No6` [Admin] Sản phẩm > Đăng ký (3 bước, `upload.php` kiểm MIME thực) | 2 | 0 | T4 | Chờ mốc T4 |
| **B (Dũng)** | `No7` [Admin] Sản phẩm > Sửa (3 bước, giữ/thay ảnh an toàn) | 2 | 0 | T4 | Chờ mốc T4 |
| **B (Dũng)** | `No8` [Admin] Đơn hàng > tìm kiếm (lọc mặc định 1+2, dòng tổng) | 2 | 0 | T4 | Chờ mốc T4 |
| **C (Hưng)** | `No15` [User] Mua hàng > tìm kiếm (T2: xem/tìm SP mẫu; T4: đủ lọc giá, sort whitelist, thêm giỏ) | 3 | 0 | **T2 / T4** | Đang làm trên nhánh `feat/role-c-t2-shop` |
| **C (Hưng)** | `No16` [User] Giỏ hàng (- / +, kiểm kho) | 2 | 0 | T4 | Chờ mốc T4 |
| **C (Hưng)** | `No17` [User] Đặt hàng (3 bước, transaction trừ kho, email xác nhận) | 3 | 0 | T4 | Chờ mốc T4 |
| **C (Hưng)** | `No9` [Admin] Đơn hàng > Chi tiết (đổi trạng thái, hủy đơn hoàn kho, email) | 3 | 0 | T4 | Chờ mốc T4 |
| **C (Hưng)** | `No18` [User] Đơn hàng của tôi — **NC:** popup chọn lý do hủy | 1 | 1 | T5 | Chờ mốc T5 |

## 3. Quy trình nhánh Git và Pull Request cho Checkpoint T2

1. Mỗi thành viên tạo nhánh riêng từ `main`:
   - **Dũng (B):** `feat/role-b-t2-categories` (làm `No2`, `No3`).
   - **Hưng (C):** `feat/role-c-t2-shop` (làm `No15` bản T2).
2. Không sửa trực tiếp các file hạ tầng chung (`api.php`, `db.php`, `auth.php`, `api.js`, `stores/auth.js`) nếu chưa thống nhất với trưởng nhóm.
3. Khi mở PR vào `main`, kiểm tra:
   - Không có lỗi build (`npm run build` trong `final-frontend`).
   - Đã kiểm tra quyền trên server (`require_admin()` với API Admin, `require_csrf()` với mọi POST/PUT/DELETE).
   - Không đưa các tính năng của mốc T4/T5 vào PR của mốc T2.

## 4. Lịch Review chéo nội bộ

- **Chiến (A)** review phần **Hưng (C)**
- **Dũng (B)** review phần **Chiến (A)**
- **Hưng (C)** review phần **Dũng (B)**
