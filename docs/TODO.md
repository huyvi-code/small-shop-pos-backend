# LỘ TRÌNH PHÁT TRIỂN DỰ ÁN (SMALL SHOP POS & INVENTORY SYSTEM)

> Danh sách công việc chi tiết để đi từ **Nền móng hiện tại** → **Hoàn thiện Phần mềm Demo & Tài liệu Bài kiểm tra số 3** → **Thi kết thúc học phần**.

---

## Quy ước Mức độ ưu tiên & Tầm quan trọng

| Ký hiệu | Mức độ | Ý nghĩa |
| :---: | :--- | :--- |
| **P0** | **Bắt buộc / Đường găng** | Phải làm trước tiên; nếu tắc ở đây mọi module phía sau đều không chạy hoặc không kiểm chứng được. |
| **P1** | **Cốt lõi (Core)** | Chức năng & giao diện chính bắt buộc phải có để chấm điểm Bài kiểm tra số 3. |
| **P2** | **Hoàn thiện (Should-have)** | Giúp đạt điểm cao (báo cáo, sao lưu, test tự động, audit log). |
| **P3** | **Đóng gói & Bảo vệ** | Tài liệu kiến trúc hoàn chỉnh, hướng dẫn chạy demo, kiểm thử tổng thể cuối kỳ. |

---

## Sơ đồ Phụ thuộc (Thứ tự thực hiện chuẩn)

```text
[T0.1 Tạo DB Postgres] ──▶ [T0.2 Chạy Flyway + Health Check]
                                  │
          ┌───────────────────────┼───────────────────────┐
          ▼                       ▼                       ▼
   [T1.1 GlobalError]     [T1.2 User + Seed]      [T1.4 AuditLog]
          │                       │                       │
          └───────────┬───────────┘                       │
                      ▼                                   │
             [T1.3 JWT + RBAC]                            │
                      │                                   │
        ┌─────────────┼─────────────┐                     │
        ▼             ▼             ▼                     │
  [T2.1-2.2       [T2.3 KH]    [T5.1-5.2 FE Auth]         │
   Products]          │             │                     │
        │             │             │                     │
        ▼             │             │                     │
  [T3.1-3.2           │             │                     │
   Inventory + Lock] ◀┼─────────────┼─────────────────────┘
        │             │             │
        ▼             ▼             │
  [T3.3-3.4 Orders + @Transactional]│
        │                           │
        ├──▶ [T4.1 Reports]         │
        ├──▶ [T4.2 Backup]          │
        ├──▶ [T4.3 Concurrency Test]│
        └──▶ [T5.3 → T5.7 Các màn hình React]
                      │
                      ▼
             [T6.1 → T6.3 Tài liệu Bài 3 & Nghiệm thu]
```

---

## Danh sách công việc chia nhỏ theo từng giai đoạn

### Giai đoạn 0: Khởi động hạ tầng cục bộ (Làm ngay đầu tiên)
| Mã | Công việc cụ thể | Ưu tiên | Tầm quan trọng | Phụ thuộc | Tiêu chí hoàn thành (DoD) |
| :---: | :--- | :---: | :--- | :---: | :--- |
| **T0.1** | Tạo database `small_shop_pos` trong PostgreSQL 16 (kiểm tra user/pass khớp `application.yml`) | **P0** | Sống còn – không có DB thì Backend không khởi động được | Không | Kết nối được DB `small_shop_pos` trên cổng `5432` |
| **T0.2** | Chạy `.\mvnw.cmd spring-boot:run` lần đầu để Flyway chạy `V1__init_schema.sql` & `V2__seed_data.sql` | **P0** | Xác nhận thông luồng Spring Boot ↔ PostgreSQL 16 | `T0.1` | 8 bảng được tạo trong DB; `GET /actuator/health` trả `"status":"UP"` |

---

### Giai đoạn 1: Lớp dùng chung `common/` (Xương sống Bảo mật & Xử lý lỗi)
| Mã | Công việc cụ thể | Ưu tiên | Tầm quan trọng | Phụ thuộc | Tiêu chí hoàn thành (DoD) |
| :---: | :--- | :---: | :--- | :---: | :--- |
| **T1.1** | Tạo `GlobalExceptionHandler` (`@RestControllerAdvice`), `ApiError` DTO và `InsufficientStockException` (`409`), `ResourceNotFoundException` (`404`) | **P0** | Bắt buộc cho tiêu chí 8 Bài 3 (xử lý lỗi & validate đầu vào) | `T0.2` | Lỗi validate trả JSON `400` rõ ràng; thiếu tồn kho trả `409 Conflict` |
| **T1.2** | Tạo `User` Entity, `UserRepository` và `DataInitializer` tự tạo 4 tài khoản mẫu (`owner`, `cashier1`, `cashier2`, `warehouse1`) với `BCrypt` | **P0** | Có tài khoản thật để đăng nhập và test đa quầy cùng lúc | `T0.2` | Bảng `users` có đủ 3 vai trò với mật khẩu đã băm BCrypt |
| **T1.3** | Cấu hình Spring Security + JWT (`JwtService`, `JwtAuthFilter`, `SecurityConfig` + CORS cho `:5173`) và API `/api/auth/login`, `/api/auth/me` | **P0** | Chặn truy cập trái phép & phân quyền 3 vai trò (`NFR-08`) | `T1.1`, `T1.2` | Đăng nhập lấy được JWT; gọi API không token bị chặn `401`; sai quyền bị `403` |
| **T1.4** | Tạo `AuditLog` Entity, `AuditLogRepository`, `AuditService` trong `common/audit/` | **P2** | Ghi vết thao tác hủy đơn & chỉnh kho chống gian lận nội bộ | `T0.2` | Gọi `auditService.log(...)` lưu thành công bản ghi vào `audit_logs` |

---

### Giai đoạn 2: Các module dữ liệu nền (`products`, `customers`)
| Mã | Công việc cụ thể | Ưu tiên | Tầm quan trọng | Phụ thuộc | Tiêu chí hoàn thành (DoD) |
| :---: | :--- | :---: | :--- | :---: | :--- |
| **T2.1** | Module `products`: `Category`, `Product` Entity + Repository (tìm theo `barcode`, tên `ILIKE`, lọc danh mục) | **P1** | Dữ liệu gốc phục vụ cả POS lẫn Kho | `T0.2` | Truy vấn nhanh theo mã vạch và tên sản phẩm hoạt động chuẩn |
| **T2.2** | Module `products`: `ProductService` + `ProductController` (CRUD sản phẩm/danh mục, kiểm tra trùng SKU/barcode, ngừng kinh doanh `active=false`) | **P1** | Đáp ứng tiêu chí 6 Bài 3 (thêm, sửa, xóa mềm, tìm, lọc) | `T1.1`, `T1.3`, `T2.1` | `OWNER`/`WAREHOUSE` CRUD được SP; `CASHIER` chỉ đọc/quét mã |
| **T2.3** | Module `customers`: `Customer` Entity, Repository, Service, Controller (CRUD + tìm nhanh theo SĐT + xem lịch sử mua) | **P1** | Đáp ứng `FR-04` và chọn khách tại quầy | `T1.1`, `T1.3` | Tạo/sửa/tìm khách theo SĐT hoạt động qua REST API |

---

### Giai đoạn 3: Trái tim hệ thống – Đồng bộ tồn kho & Bán hàng (`inventory`, `orders`)
| Mã | Công việc cụ thể | Ưu tiên | Tầm quan trọng | Phụ thuộc | Tiêu chí hoàn thành (DoD) |
| :---: | :--- | :---: | :--- | :---: | :--- |
| **T3.1** | Module `inventory`: `InventoryTransaction` Entity/Repo + hàm khóa dòng trong `ProductRepository` dùng `@Lock(LockModeType.PESSIMISTIC_WRITE)` | **P0** | **Điểm ăn tiền nhất đồ án** – giải quyết bài toán tranh chấp đồng thời | `T2.1` | Hibernate sinh đúng SQL `SELECT ... FROM products ... FOR UPDATE` |
| **T3.2** | Module `inventory`: `InventoryService` + `InventoryController` (`importStock`, `adjustStock`, xem lịch sử kho; hàm nội bộ `reserveStock` & `restoreStock` sắp xếp `productId ASC`) | **P0** | Đảm bảo nhất quán kho cho 4 nghiệp vụ & chống Deadlock | `T1.4`, `T3.1` | Nhập/chỉnh kho ghi đủ `inventory_transactions` + `audit_logs`; từ chối nếu làm kho âm |
| **T3.3** | Module `orders`: `Order` & `OrderItem` Entity, Repository | **P1** | Lưu trữ hóa đơn & chi tiết bán hàng | `T2.1`, `T2.3` | Mapping JPA khớp `V1__init_schema.sql` |
| **T3.4** | Module `orders`: `OrderService` (`@Transactional`) & `OrderController` (`POST /api/orders` tạo đơn + trừ kho; `POST /api/orders/{id}/cancel` chỉ `OWNER` + hoàn kho; `GET /api/orders` lọc/tìm) | **P0** | Chức năng nghiệp vụ cốt lõi nhất của cửa hàng (`FR-01`, `QAS-01`, `QAS-02`) | `T1.4`, `T3.2`, `T3.3` | Tạo đơn `< 2s`, trừ kho chuẩn; hủy đơn hoàn kho 1 lần duy nhất; thiếu tồn `ROLLBACK` sạch |

---

### Giai đoạn 4: Báo cáo, Sao lưu & Kiểm thử tự động (`reports`, `backup`, `tests`)
| Mã | Công việc cụ thể | Ưu tiên | Tầm quan trọng | Phụ thuộc | Tiêu chí hoàn thành (DoD) |
| :---: | :--- | :---: | :--- | :---: | :--- |
| **T4.1** | Module `reports`: `ReportService` & `ReportController` (doanh thu ngày/tháng, top SP bán chạy, cảnh báo SP dưới ngưỡng `min_stock_threshold`) | **P2** | Đáp ứng `FR-05` & tiêu chí thống kê của Bài 3 | `T3.4` | API trả đúng số liệu tổng hợp theo khoảng ngày |
| **T4.2** | Module `backup`: `BackupService` & `BackupController` (dành cho `OWNER`: xuất dữ liệu/chạy `pg_dump`, xem danh sách bản sao lưu) | **P2** | Minh họa trực tiếp `NFR-03` (Sao lưu & Phục hồi) | `T0.2`, `T1.3` | Chủ cửa hàng bấm tạo và tải được file backup về máy |
| **T4.3** | Viết **JUnit Concurrency Test** (bắn 2–10 luồng đồng thời mua cùng 1 sản phẩm có tồn = 4) + test validation/phân quyền | **P1** | Bằng chứng kiểm chứng `0%` tồn kho âm để báo cáo & bảo vệ | `T3.4` | Test pass 100%, khẳng định tổng số bán + tồn cuối = tồn đầu |

---

### Giai đoạn 5: Giao diện Người dùng Frontend (`frontend/` – React + TypeScript)
| Mã | Công việc cụ thể | Ưu tiên | Tầm quan trọng | Phụ thuộc | Tiêu chí hoàn thành (DoD) |
| :---: | :--- | :---: | :--- | :---: | :--- |
| **T5.1** | Xây `services/api/client.ts` (Axios + gắn JWT + xử lý lỗi 401/403/409), `AuthContext` & `MainLayout` (menu theo vai trò) | **P1** | Hạ tầng giao tiếp mọi màn hình React | `T1.3` | Lưu token sạch sẽ, tự ẩn menu không thuộc vai trò |
| **T5.2** | Trang **Đăng nhập** (`/login`) kèm nút chọn nhanh tài khoản mẫu khi demo | **P1** | Cửa ngõ vào hệ thống khi trình bày demo | `T5.1` | Đăng nhập thành công điều hướng đúng (`/pos` cho Thu ngân, `/inventory` cho Kho, `/reports` cho Chủ) |
| **T5.3** | Trang **POS Bán hàng tại quầy** (`/pos`): ô quét mã vạch auto-focus, giỏ hàng, chọn KH, thanh toán, popup báo lỗi `409` khi hết hàng, mẫu **In hóa đơn nhiệt 58/80mm** | **P0** | Màn hình quan trọng nhất khi demo trực tiếp & test 2 tab đồng thời | `T2.2`, `T2.3`, `T3.4`, `T5.1` | Quét/chọn SP, thanh toán, trừ kho tức thì & xem trước bản in bill |
| **T5.4** | Trang **Sản phẩm & Danh mục** (`/products`): bảng SP, tìm kiếm, lọc danh mục/sắp hết, form thêm/sửa/ngừng kinh doanh | **P1** | Đáp ứng tiêu chí 6 Bài 3 (CRUD + tìm + lọc) | `T2.2`, `T5.1` | Thêm/sửa/lọc SP mượt, báo lỗi validate ngay trên form |
| **T5.5** | Trang **Quản lý Kho** (`/inventory`): tab Nhập hàng, Điều chỉnh kiểm kê (bắt buộc lý do) & Bảng lịch sử biến động `inventory_transactions` | **P1** | Chứng minh đồng bộ tồn kho giữa Kho và Quầy POS | `T3.2`, `T5.1` | Nhập/chỉnh kho cập nhật ngay sang màn hình POS & lưu lịch sử |
| **T5.6** | Trang **Khách hàng & Hóa đơn** (`/customers`, `/orders`): tra cứu KH, xem chi tiết hóa đơn, nút Hủy hóa đơn (chỉ `OWNER`) | **P1** | Hoàn thiện vòng đời hóa đơn & hoàn kho | `T2.3`, `T3.4`, `T5.1` | Chủ cửa hàng hủy đơn thấy tồn kho tự cộng lại |
| **T5.7** | Trang **Báo cáo & Sao lưu** (`/reports`): thẻ KPI doanh thu, top SP, danh sách cảnh báo tồn thấp, nút Backup (chỉ `OWNER`) | **P2** | Hoàn thiện góc nhìn quản trị cho Chủ cửa hàng | `T4.1`, `T4.2`, `T5.1` | Số liệu khớp 100% với hóa đơn vừa bán ở POS |

---

### Giai đoạn 6: Tài liệu Bài kiểm tra số 3 & Đóng gói Thi kết thúc học phần
| Mã | Công việc cụ thể | Ưu tiên | Tầm quan trọng | Phụ thuộc | Tiêu chí hoàn thành (DoD) |
| :---: | :--- | :---: | :--- | :---: | :--- |
| **T6.1** | Hoàn thiện **Tài liệu Kiến trúc Phần mềm (SAD)** cho Bài 3 (Mục đích, Phạm vi, Thuật ngữ, Giả định, Ràng buộc, ERD 8 bảng, cập nhật 4+1 Views khớp code thật) | **P1** | Chiếm 40–50% điểm Bài kiểm tra số 3 | `T3.4`, `T5.3` | Đủ 10/10 tiêu chí Bài kiểm tra thường xuyên 3 |
| **T6.2** | Viết **Hướng dẫn cài đặt, chạy Demo & Kịch bản test 2 quầy tranh chấp đồng thời** (cập nhật `README.md` + tài liệu Word) | **P1** | Bắt buộc theo tiêu chí 10 Bài 3 & tiêu chí 9 Thi cuối kỳ | `T4.3`, `T5.7` | Người khác làm theo chạy được ngay không lỗi |
| **T6.3** | Kiểm thử toàn diện (End-to-End), tổng hợp **Báo cáo Thi kết thúc học phần** (`.docx`), commit và merge từ `dev` → `main` | **P3** | Hoàn tất nộp bài & bảo vệ cuối kỳ | `T6.1`, `T6.2` | Demo ổn định, không lỗi nghiêm trọng, repo GitHub sạch |

---

## Gợi ý nhịp làm việc hiệu quả (6 chặng nhỏ)
1. **Chặng 1:** `T0.1` → `T0.2` (Bật PostgreSQL chạy thông Backend lần đầu).
2. **Chặng 2:** `T1.1` → `T1.4` (Xong Security JWT, RBAC 3 vai trò, Xử lý lỗi, Audit Log).
3. **Chặng 3:** `T2.1` → `T2.3` + `T3.1` → `T3.4` (Xong toàn bộ lõi Backend: Sản phẩm, Khách hàng, Kho khóa bi quan & Tạo/Hủy đơn).
4. **Chặng 4:** `T4.1` → `T4.3` (Xong Báo cáo, Backup & chạy Test tranh chấp đồng thời pass).
5. **Chặng 5:** `T5.1` → `T5.7` (Xong toàn bộ giao diện React POS + Kho + Sản phẩm + Báo cáo).
6. **Chặng 6:** `T6.1` → `T6.3` (Hoàn thiện tài liệu SAD Bài 3, kiểm thử demo 2 tab đồng thời và tổng hợp báo cáo cuối kỳ).

---

## Phân công song song cho Nhóm 4 Thành viên (Tránh xung đột & Không chờ nhau)

> **Nguyên tắc chia:** Hệ thống tách 2 Repository độc lập (`small-shop-pos-backend` và `small-shop-pos-frontend`). Nhóm làm theo **4 Sprint ngắn**, tạo nhánh `feature/<ma-viec>` từ `dev` trên từng repo tương ứng và mở Pull Request gộp vào `dev`.

| Thành viên | Vai trò chính | Các đầu việc phụ trách (`TODO`) | Repo & Thư mục sở hữu chính (Hạn chế conflict) |
| :--- | :--- | :--- | :--- |
| **Thành viên 1** *(Trưởng nhóm / Core BE)* | Hạ tầng DB, Bảo mật & Lõi Đồng bộ Tồn kho | `T0.1`, `T0.2`, `T1.1`, `T1.2`, `T1.3`, `T3.1`, `T3.2`, `T3.3`, `T3.4`, `T4.3` | **Backend Repo:** `common/security`, `common/exception`, `modules/inventory`, `modules/orders`, `tests/` |
| **Thành viên 2** *(Backend Modules)* | Nghiệp vụ Sản phẩm, Khách hàng, Audit, Báo cáo & Backup | `T1.4`, `T2.1`, `T2.2`, `T2.3`, `T4.1`, `T4.2` | **Backend Repo:** `common/audit`, `modules/products`, `modules/customers`, `modules/reports`, `modules/backup` |
| **Thành viên 3** *(Frontend Core & POS)* | Khung React, Đăng nhập, Bán hàng POS, In Bill & Hóa đơn | `T5.1`, `T5.2`, `T5.3`, `T5.6` | **Frontend Repo:** `src/services`, `src/components`, `src/pages/pos`, `src/pages/customers` |
| **Thành viên 4** *(Frontend Admin, QA & Docs)* | Giao diện Quản trị Kho/SP/Báo cáo, Kiểm thử & Tài liệu Bài 3 | `T5.4`, `T5.5`, `T5.7`, `T6.1`, `T6.2`, `T6.3` | **Frontend Repo:** `pages/products`, `pages/inventory`, `pages/reports` & **Backend Repo:** `docs/` |

### Lịch chạy song song 4 người theo Sprint (Không bị nghẽn)

| Sprint | Thành viên 1 | Thành viên 2 | Thành viên 3 | Thành viên 4 | Điểm đồng bộ (Merge vào `dev`) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Sprint 1** *(Khởi động & Khung)* | `T0.1–T0.2` (Chạy DB + Flyway) → `T1.1–T1.3` (Security/JWT) | `T2.1` + `T1.4` (`Product/Category/Audit` Entity & Repo từ `V1__init_schema.sql`) | `T5.1` + `T5.2` (Axios, AuthContext, Layout, Login UI) | Thiết kế bộ khung UI & mock dữ liệu cho `T5.4–T5.5` + Khởi tạo sườn Tài liệu Bài 3 (`T6.1`) | Merge Security + Entity + UI Layout lên `dev` |
| **Sprint 2** *(Lõi nghiệp vụ)* | `T3.1–T3.2` (`InventoryService` khóa dòng) → `T3.3–T3.4` (`OrderService`) | `T2.2` (`ProductController`) + `T2.3` (`Customer` CRUD) | `T5.3` (Màn hình POS, quét mã vạch, in bill 58/80mm) | `T5.4` (Trang Sản phẩm) + `T5.5` (Trang Quản lý Kho) | Nối API thật cho POS, Sản phẩm, Kho |
| **Sprint 3** *(Hoàn thiện & Test)* | `T4.3` (JUnit Concurrency Test chống âm kho) + Fix lỗi đồng bộ | `T4.1` (Báo cáo doanh thu) + `T4.2` (Backup `pg_dump`) | `T5.6` (Khách hàng, Lịch sử hóa đơn, Hủy đơn `OWNER`) | `T5.7` (Trang Báo cáo & Backup) + Test End-to-End 2 tab POS | Đóng băng tính năng (Feature Freeze) |
| **Sprint 4** *(Tài liệu & Bảo vệ)* | Rà soát tối ưu hiệu năng `< 2s` & chuẩn bị trả lời phần Concurrency | Chuẩn bị demo phần Products/Reports/Backup | Quay/chụp minh họa demo luồng POS & Hủy đơn | `T6.1`, `T6.2`, `T6.3` (Hoàn thiện SAD Bài 3, Hướng dẫn chạy & Báo cáo cuối kỳ) | Merge `dev` → `main` & Nộp bài |

