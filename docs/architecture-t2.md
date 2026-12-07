# Tài liệu Luồng Hoạt động & Hợp đồng Tích hợp — Checkpoint T2 (Team 5 - No6)

Tài liệu mô tả luồng xác thực, phân quyền do **Vai trò A (Bùi Quang Chiến)** đã dựng sẵn trên nhánh `main`, kèm hợp đồng tích hợp để **Vai trò B (Lê Khả Dũng)** và **Vai trò C (Phạm Hưng)** phát triển các màn hình của mình trên nhánh riêng mà không xung đột.

## 1. Luồng Request tổng thể

1. Trình duyệt mở ứng dụng Vue 3 tại `http://127.0.0.1:5173`.
2. Trước mỗi lần chuyển trang, `src/router/index.js` gọi `fetchMe()` trong `src/stores/auth.js`.
3. `src/services/api.js` gửi `GET /app/controller/auth.php?action=me` kèm `credentials: 'include'` (để trình duyệt gửi cookie `PHPSESSID`).
   - Địa chỉ API mặc định tự đồng bộ hostname với trình duyệt (`localhost:5173 -> localhost:8000` hoặc `127.0.0.1:5173 -> 127.0.0.1:8000`) để giữ cookie `SameSite=Lax`.
4. Backend `app/common/api.php` chạy `api_init()` (bật JSON exception handler + kiểm tra CORS allowlist `localhost:5173` / `127.0.0.1:5173`).
5. `app/common/auth.php` kiểm tra tách biệt `$_SESSION['admin']` và `$_SESSION['user']`, đồng thời **đọc lại MySQL** (`admins.actived_flag = 1` hoặc `users.status = 1`) để đảm bảo tài khoản bị khóa sẽ bị thu hồi phiên ngay lập tức.
6. Backend trả JSON theo chuẩn starter: `{ success, code, message, data, errors }`, kèm `csrf_token`.
7. Mọi yêu cầu thay đổi dữ liệu (`POST`, `PUT`, `DELETE`) gửi qua `apiRequest()` đều tự động gắn header `X-CSRF-Token` và được PHP kiểm tra bằng `hash_equals()` trong `require_csrf()`.

## 2. Luồng Đăng nhập gộp & Phân quyền (No1 — Vai trò A)

File phụ trách:
- Backend: `final-api/app/controller/auth.php`, `final-api/app/model/user.php`, `final-api/app/common/auth.php`
- Frontend: `final-frontend/src/views/auth/LoginView.vue`, `src/stores/auth.js`, `src/components/AppHeader.vue`, `src/views/admin/AdminHomeView.vue`, `src/views/user/UserHomeView.vue`

Thứ tự xử lý trong `AuthController::login()`:
1. Validate dữ liệu phía server: `login_id` (>= 4 ký tự), `password` (>= 6 ký tự).
2. **Kiểm tra bảng `users` trước** bằng `SELECT ... FROM users WHERE email = :email`.
   - Nếu tồn tại email nhưng sai mật khẩu -> trả `401` (`"Tài khoản hoặc mật khẩu không đúng."`), **không** kiểm tra tiếp bảng `admins`.
   - Nếu đúng mật khẩu:
     - `status = 0` -> trả `403` (`"Tài khoản chưa được kích hoạt. Vui lòng kiểm tra email."`).
     - `status = 2` -> trả `403` (`"Tài khoản đã bị khóa. Vui lòng liên hệ quản trị viên."`).
     - `status = 1` -> `session_regenerate_id(true)`, xóa `$_SESSION['admin']`, lưu `$_SESSION['user']`, xoay vòng `csrf_token`, cập nhật `users.last_login = NOW()`.
3. Chỉ khi không tìm thấy trong `users`, mới kiểm tra bảng `admins` với `WHERE login_id = :login_id AND actived_flag = 1`.
   - Nếu đúng mật khẩu -> `session_regenerate_id(true)`, xóa `$_SESSION['user']`, lưu `$_SESSION['admin']`, xoay vòng `csrf_token`.
   - Ngược lại -> trả `401` cùng thông báo trung tính `"Tài khoản hoặc mật khẩu không đúng."` để không lộ tài khoản thuộc bảng nào.

## 3. Hợp đồng Tích hợp cho Vai trò B và Vai trò C

### 3.1. Helper Backend đã có sẵn trên `main`

- **`app/common/api.php`:** `api_init()`, `json_response()`, `require_method([...])`, `read_json_body()`, `ApiException`.
- **`app/common/db.php`:** `db()` trả về kết nối `PDO` singleton (đã tắt `ATTR_EMULATE_PREPARES`).
- **`app/common/auth.php`:**
  - `require_admin()` — bắt buộc gọi đầu mọi endpoint `/admin/*` (trả `401` nếu chưa đăng nhập/bị khóa, `403` nếu đang dùng session User).
  - `require_user()` — bắt buộc gọi đầu mọi endpoint riêng của khách hàng (giỏ hàng, đặt hàng, đơn hàng của tôi).
  - `require_csrf()` — bắt buộc gọi ở mọi thao tác `POST`, `PUT`, `DELETE` sau khi đã đăng nhập.
- **`app/controller/common.php`:**
  - `positive_integer($val, $field)` — kiểm tra ID hoặc số nguyên dương.
  - `pagination_params_10_20($_GET)` — chuẩn phân trang đề No6 (mặc định 10, chỉ cho phép 10 hoặc 20).
  - `search_keyword($_GET)` và `escape_like($q)` — xử lý từ khóa tìm kiếm UTF-8 và thoát ký tự `%`, `_`, `!` (dùng kèm `ESCAPE '!'` trong SQL).

### 3.2. Helper Frontend đã có sẵn trên `main`

- **`src/services/api.js`:** Gọi `apiRequest(path, { method, params, body })` — tự gắn `credentials: 'include'`, `X-CSRF-Token`, và ném `ApiError(status, message, errors)` khi lỗi.
- **`src/stores/auth.js`:** Đọc `authState.authenticated`, `authState.role`, `authState.account`.
- **`src/router/index.js`:** Khi mở PR, thêm route vào đúng vùng chú thích:
  - Vai trò B thêm `/admin/categories`, `/admin/categories/create` với `meta: { requiresRole: 'admin' }`.
  - Vai trò C thêm `/shop` (public, không gắn `requiresRole`).
- **`src/components/AppHeader.vue` & `AdminHomeView.vue` / `UserHomeView.vue`:** Gắn thêm liên kết điều hướng khi màn hình của B/C sẵn sàng merge.

### 3.3. Yêu cầu tối thiểu cho PR Checkpoint T2 của B và C

- **Vai trò B (`feat/role-b-t2-categories` — No2 & No3):**
  - Endpoint đề xuất: `final-api/app/controller/admin/categories.php` + `final-api/app/model/category.php`.
  - Bắt buộc `require_admin()` cho mọi request và `require_csrf()` cho `POST`/`DELETE`.
  - `No2`: Đếm sản phẩm qua `LEFT JOIN products`, sắp `ORDER BY c.id DESC`, phân trang 10/20, chặn xóa nếu `COUNT(products) > 0` (trả `409`).
  - `No3`: Luồng 3 bước (`Nhập -> Xác nhận -> Hoàn tất`), kiểm tra trùng tên và validate ở cả bước xác nhận lẫn bước lưu.
- **Vai trò C (`feat/role-c-t2-shop` — No15 bản T2):**
  - Endpoint đề xuất: `final-api/app/controller/shop/products.php` + `final-api/app/model/product.php`.
  - Cho phép khách chưa đăng nhập truy cập, luôn lọc cứng `categories.visible_flag = 1` ở SQL phía server (kể cả khi client truyền `category_id` của danh mục ẩn).
  - Hỗ trợ tìm theo từ khóa, lọc danh mục hiển thị và phân trang 10/20.
