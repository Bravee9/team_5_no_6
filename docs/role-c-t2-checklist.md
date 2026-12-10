# Vai trò C — No15, checkpoint T2

Phạm vi theo `assigne_list.md` và hợp đồng `docs/architecture-t2.md`:

- Xem sản phẩm khi chưa đăng nhập, lấy dữ liệu từ MySQL qua PHP API.
- Tìm gần đúng theo tên hoặc mô tả; ký tự `%`, `_`, `!` trong từ khóa được tìm như ký tự thường.
- Lọc theo danh mục; SQL luôn có `categories.visible_flag = 1`.
- Danh mục trong ô chọn lấy từ DB, chỉ gồm danh mục hiển thị, theo `sort_order` rồi `id` tăng dần.
- Sản phẩm mới nhất trước (`products.id DESC`), mặc định 10 dòng, chọn được 20 dòng.
- Hiển thị số kết quả, STT liên tục, ảnh hoặc nhãn khi thiếu ảnh, danh mục, giá VNĐ, tồn kho hoặc “Hết hàng”.
- Tái sử dụng helper JSON/CORS/DB/validate/phân trang và `src/services/api.js` của nhóm.

Giá từ/đến, chọn cách sắp xếp, thêm giỏ, giỏ hàng, đặt hàng, xử lý đơn và popup chưa thuộc bản T2 này.

## Các file tích hợp

| File | Chức năng |
|---|---|
| `final-api/app/model/product.php` | `ProductModel::searchPublic()` và truy vấn danh mục hiển thị |
| `final-api/app/controller/shop/products.php` | `ShopProductController::index()`, API GET công khai |
| `final-frontend/src/views/user/ShopView.vue` | Trang danh sách, tìm kiếm, phân trang và xử lý lỗi |
| `final-frontend/src/router/index.js` | Route công khai `/shop` |
| `final-frontend/src/components/AppHeader.vue` | Link “Mua hàng” cho khách và tài khoản đã đăng nhập |
| `final-frontend/src/views/user/UserHomeView.vue` | Link vào trang mua hàng từ trang chủ user |

API: `GET /app/controller/shop/products.php?q=Logitech&category_id=2&page=1&per_page=10`.

Response theo chuẩn starter; `data` chứa `items`, `pagination` và `categories`. Các trường số trả về dạng số nguyên. Không thay đổi SQL mẫu hoặc file hạ tầng chung. Khi B bổ sung model sản phẩm cho admin, giữ các phương thức public này trong cùng `ProductModel`.

## Checklist chạy thử với `sql/seed.sql` gốc

Các mục dưới đây là ca nghiệm thu cần chạy trên PHP/MySQL và trình duyệt; không phải tuyên bố đã kiểm thử thành công.

| Ca kiểm tra | Kết quả mong đợi |
|---|---|
| Mở `/shop` bằng cửa sổ riêng tư | Xem được danh sách, không bị yêu cầu đăng nhập |
| GET API không cookie, không tham số | 14 sản phẩm hiển thị; trang 1 có 10 dòng, ID 14 xuống 5 |
| `page=2&per_page=10` | 4 dòng còn lại, STT 11–14 trên Vue |
| Chọn 20 dòng | 14 sản phẩm trên 1 trang |
| `category_id=2` | 5 sản phẩm, chỉ thuộc “Thiết bị máy tính” |
| `category_id=6` (danh mục ẩn), hoặc `999` | 0 sản phẩm; danh mục 6 không xuất hiện trong ô chọn |
| `category_id=5` (danh mục trống) | Trạng thái không tìm thấy sản phẩm |
| Tìm `Logitech M331`, hoặc `Silent Plus` trong mô tả | Chỉ sản phẩm ID 5 |
| Tìm ký tự `%` | Chỉ sản phẩm ID 6 có “75%” trong mô tả, không khớp mọi sản phẩm |
| `per_page=11`, `page=0`, `category_id=-1`, `category_id[]=6`, `q[]=abc` hoặc từ khóa trên 100 ký tự | HTTP 422, JSON lỗi theo chuẩn nhóm |
| POST vào API sản phẩm | HTTP 405; không thay đổi dữ liệu |
| Sản phẩm ID 7 hoặc 14 | Hiển thị “Hết hàng” |
| Đổi từ khóa/danh mục sau khi ở trang 2 | Tìm lại từ trang 1 |
| Mất kết nối API rồi tải lại | Hiện thông báo lỗi, nút “Thử lại” hoạt động khi API khôi phục |
| Đăng nhập user, vào trang chủ và bấm link No15 | Mở `/shop`, header dùng trạng thái đăng nhập có sẵn |

## Ghép vào dự án

Làm việc trên nhánh `feat/role-c-t2-shop` từ `main`. Trước khi mở PR: import SQL mẫu, chạy PHP và Vue theo README, chạy các ca trên, chạy `npm ci` và `npm run build`, ghi lại kết quả thực tế. Reviewer phần C là A (Chiến). Chỉ đánh dấu phần C hoàn thành trên `main` sau khi PR đã được review và merge.

## Kết quả kiểm thử trên GitHub Codespaces — 08/12/2026

| Thành phần | Phiên bản đã chạy |
|---|---|
| PHP | 8.6.0 |
| Node.js | 26.14.0 |
| Vue.js | 3.5.47 |
| MySQL | 8.0.46 |

- `npm ci` và `npm run build`: đạt.
- `php -l`: đạt với `app/model/product.php` và `app/controller/shop/products.php`.
- 23 ca API chạy qua HTTP vào PHP/PDO/MySQL thật: đạt. Bao gồm danh sách công khai không cookie, 10/20 dòng, trang 2, danh mục hiển thị/ẩn/trống/không tồn tại, tìm tên/mô tả/tiếng Việt, ký tự `%`/`_`, chuỗi giống SQL injection, kết hợp bộ lọc, kiểu dữ liệu số trong JSON, tham số sai, từ khóa quá dài, HTTP method và CORS.
- Trình duyệt: đã kiểm tra xem khi chưa đăng nhập; tìm “Chuột” ra 1 sản phẩm; xóa bộ lọc; trang 2 có STT 11–14; chọn 20 dòng hiển thị 14 sản phẩm; danh mục trống hiện thông báo; đăng nhập tài khoản mẫu và mở No15 từ trang chủ user.
- `git diff --check`: đạt. Không thay đổi phiên bản dependency hoặc các helper dùng chung.

Hai lỗi cấu hình ban đầu đã sửa sau khi chạy thật:

1. `docker/php/Dockerfile`: thêm `mbstring` và thư viện `libonig-dev`, vì `search_keyword()` dùng `mb_check_encoding()`; thiếu extension khiến API trả HTTP 500.
2. `sql/seed.sql`: thêm `SET NAMES utf8mb4;`, vì import mặc định làm sai tiếng Việt và không tìm được từ khóa “Chuột”. Đã nhập lại dữ liệu mẫu và xác nhận tìm tiếng Việt thành công, kể cả khi không truyền tùy chọn charset cho MySQL client.

Codespaces dùng cấu hình proxy riêng trong `/tmp/role-c-vite.config.mjs` và `/tmp/role-c-compose.override.json` để Vue gọi API trên cùng origin. Cấu hình này chỉ phục vụ môi trường thử online, không sửa CORS hoặc lớp API dùng chung và không đưa vào phần tính năng T2.

Chạy lại trong Codespace hiện tại:

```bash
docker compose -f docker-compose.yml -f /tmp/role-c-compose.override.json up -d --build
python3 /tmp/role-c-api-test.py
```

Các file `/tmp` cần được tạo lại nếu rebuild toàn bộ môi trường Codespace.

Nhánh phần C là `feat/role-c-t2-shop`. PR cần được A (Chiến) review trước khi merge vào `main`.
