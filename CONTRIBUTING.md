# QUY ĐỊNH ĐÓNG GÓP & PHỐI HỢP NHÓM (BACKEND REPOSITORY)

Tài liệu này quy định chuẩn làm việc chung cho toàn bộ thành viên và **công cụ AI hỗ trợ lập trình** khi phát triển trên repository `small-shop-pos-backend` nhằm tránh xung đột Git (merge conflict), lỗi tích hợp và phá vỡ kiến trúc đã thiết kế.

---

## 1. Quy trình phân nhánh (Gitflow cho nhóm 4 người)

| Nhánh | Mục đích | Quy tắc bảo vệ |
| :--- | :--- | :--- |
| **`main`** | Bản ổn định / Nộp bài / Release | **CẤM** `git push` trực tiếp. Chỉ nhận Pull Request từ `dev` hoặc `hotfix/*`. |
| **`dev`** | Nhánh tích hợp chung toàn nhóm | **CẤM** commit thẳng khi chưa test; mọi code mới phải đi qua Pull Request. |
| **`feat/<ten>`** | Phát triển tính năng mới *(tách từ `dev`)* | VD: `feat/product-crud`, `feat/pos-order-lock` |
| **`fix/<ten>`** | Sửa lỗi thông thường *(tách từ `dev`)* | VD: `fix/cors-header`, `fix/stock-validation` |
| **`refactor/<ten>`** | Tái cấu trúc mã nguồn *(tách từ `dev`)* | Chỉ dọn/tối ưu cấu trúc code, **không trộn tính năng mới** vào cùng PR. |
| **`docs/<ten>`** | Cập nhật tài liệu, sơ đồ *(tách từ `dev`)* | VD: `docs/sad-report-3` |
| **`hotfix/<ten>`** | Sửa lỗi khẩn cấp trên `main` *(tách từ `main`)* | Sau khi sửa xong phải merge vào **cả `main` và `dev`**. |

### Luồng thao tác chuẩn trước khi bắt đầu làm 1 đầu việc:
```powershell
git checkout dev
git pull origin dev
git checkout -b feat/ten-viec-cua-ban
```

---

## 2. Chuẩn thông điệp Commit (*Conventional Commits*)

Cú pháp bắt buộc: `<type>(<scope>): <mô tả ngắn gọn>`

| Type | Khi nào dùng | Ví dụ chuẩn |
| :--- | :--- | :--- |
| `feat` | Thêm tính năng hoặc endpoint mới | `feat(orders): add pessimistic lock on checkout` |
| `fix` | Sửa lỗi logic / bug | `fix(inventory): prevent negative stock adjustment` |
| `refactor` | Tái cấu trúc code (không đổi hành vi) | `refactor(products): extract sku uniqueness check` |
| `test` | Thêm hoặc sửa JUnit test | `test(orders): add concurrent checkout test` |
| `docs` | Sửa tài liệu, README, TODO | `docs(sad): update api contract table` |
| `chore` | Cấu hình build, dependencies, Docker | `chore: tune hikaricp connection pool` |

---

## 3. Phân vùng sở hữu để tránh xung đột Git (4 thành viên)

Theo [docs/TODO.md](./docs/TODO.md), mỗi người chỉ chỉnh sửa trong vùng module được phân công:
- **Thành viên 1 (Core & Concurrency):** `common/security/`, `common/exception/`, `modules/inventory/`, `modules/orders/`, `tests/`
- **Thành viên 2 (Backend Modules):** `common/audit/`, `modules/products/`, `modules/customers/`, `modules/reports/`, `modules/backup/`
- **Tệp dùng chung nhạy cảm** (`pom.xml`, `application.yml`, `V1__init_schema.sql`, `SmallShopPosApplication.java`): **Không tự ý sửa** nếu chưa báo cả nhóm; cần thay đổi phải tạo PR nhỏ riêng và báo trưởng nhóm duyệt trước.

---

## 4. Quy tắc Kiến trúc & Cơ sở dữ liệu (Bắt buộc)

1. **Giữ đúng 3-Layer & ranh giới Module:**
   - Luồng phụ thuộc một chiều: `controller (@RestController)` → `service (@Service)` → `repository (@Repository)` → `PostgreSQL`.
   - **Cấm** viết truy vấn DB hoặc logic nghiệp vụ trong `controller`.
   - **Cấm** module này gọi thẳng `Repository` của module khác (VD: `OrderService` muốn trừ kho phải gọi qua `InventoryService`).
2. **An toàn đồng bộ tồn kho:**
   - Mọi thao tác làm đổi `products.stock_qty` (bán hàng, hủy đơn, nhập hàng, điều chỉnh) phải chạy trong `@Transactional(rollbackFor = Exception.class)` và khóa dòng theo thứ tự `ORDER BY id ASC` bằng `@Lock(LockModeType.PESSIMISTIC_WRITE)`.
   - Không bỏ ràng buộc `CHECK (stock_qty >= 0)` trong CSDL.
3. **Quy tắc Flyway Migration (Cực kỳ quan trọng):**
   - **TUYỆT ĐỐI KHÔNG sửa** `V1__init_schema.sql` hay `V2__seed_data.sql` sau khi nhóm đã chạy qua.
   - Nếu cần thêm bảng/cột mới, tạo tệp mới theo thứ tự `V3__mo_ta.sql`, `V4__mo_ta.sql`, ...
4. **Hợp đồng API & Bảo mật:**
   - Khi đổi đường dẫn API hoặc trường JSON Request/Response, phải thông báo ngay cho thành viên làm `small-shop-pos-frontend` cập nhật đồng bộ.
   - Không commit mật khẩu thật, file `.env`, `target/`, `logs/`, hoặc file tạm Word `~$*.docx`.

---

## 5. Kiểm tra bắt buộc trước khi mở Pull Request

Trước khi `git push` và tạo Pull Request vào `dev`, bắt buộc chạy lệnh sau tại `small-shop-pos-backend`:
```powershell
.\mvnw.cmd test -B
```
*(Nếu chưa cài DB test cục bộ cho tác vụ nhỏ, tối thiểu phải chạy `.\mvnw.cmd compile -B` đạt `BUILD SUCCESS`)*.

**Quy tắc Merge PR:** Tối thiểu **1 thành viên khác review & Approve** mới được bấm Merge. Không tự mở PR quá lớn gộp nhiều tính năng cùng lúc.

---

## 6. Quy tắc bắt buộc khi dùng AI hỗ trợ code

Khi giao việc cho AI trong dự án này, thành viên **phải giữ AI tuân thủ 5 nguyên tắc sau**:
1. **Đọc ngữ cảnh trước khi code:** Yêu cầu AI đọc `AGENTS.md`, `docs/Bai_Kiem_Tra_So_3.md` và `V1__init_schema.sql` trước khi sinh code.
2. **Khóa Stack công nghệ:** Giữ nguyên **Java 21 + Spring Boot 3.5.3 + Spring Data JPA + Spring Security (JWT) + Flyway + PostgreSQL 16**. Không cho AI tự ý thêm Lombok, Prisma, NestJS hay đổi sang MySQL/H2 làm hỏng cấu hình chung.
3. **Khóa phạm vi sửa đổi:** Chỉ định rõ cho AI chỉ sửa trong đúng thư mục module của bạn (VD: *"chỉ code trong `modules/products`"*), cấm sửa lan sang module người khác.
4. **Không ghi đè migration cũ:** Nhắc AI tạo `V3__...sql` nếu cần sửa schema, không sửa `V1`/`V2`.
5. **Bắt buộc verify bằng lệnh build:** Luôn yêu cầu AI chạy `.\mvnw.cmd compile` hoặc `.\mvnw.cmd test` sau khi viết xong và sửa sạch lỗi biên dịch trước khi commit.
