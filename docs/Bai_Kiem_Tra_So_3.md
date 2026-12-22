# TÀI LIỆU KIẾN TRÚC PHẦN MỀM (SOFTWARE ARCHITECTURE DOCUMENT - SAD)
## BÁO CÁO BÀI KIỂM TRA SỐ 3 – HỆ THỐNG QUẢN LÝ BÁN HÀNG CHO CỬA HÀNG NHỎ

- **Tên đề tài:** Hệ thống quản lý bán hàng cho cửa hàng nhỏ (*Small Shop POS & Inventory System*)
- **Học phần:** Kiến trúc và Thiết kế phần mềm – Trường Đại học Công nghệ Thông tin và Truyền thông (ICTU)
- **Giảng viên hướng dẫn:** Nguyễn Thanh Hải
- **Hạng mục giao nộp:** Bài kiểm tra số 3 (Tài liệu Kiến trúc Phần mềm + Thiết kế chi tiết Chương trình & Hướng dẫn Demo)
- **Phiên bản thiết kế hiện tại:** v2.0 – Kiến trúc **Polyrepo** (`small-shop-pos-backend` + `small-shop-pos-frontend`) | **Java 21 + Spring Boot 3.5.3 + React 19 + PostgreSQL 16**

---

## PHẦN 1. GIỚI THIỆU, PHẠM VI, CÁC BÊN LIÊN QUAN, GIẢ ĐỊNH, RÀNG BUỘC & THUẬT NGỮ

### 1.1. Mục đích tài liệu
Tài liệu Kiến trúc Phần mềm (Software Architecture Document – SAD) này cung cấp cái nhìn tổng thể và nhất quán về kiến trúc của **Hệ thống quản lý bán hàng cho cửa hàng nhỏ** theo mô hình **4+1 Views**, phục vụ làm cơ sở triển khai mã nguồn, kiểm thử chất lượng, trình bày demo và bảo vệ học phần. Tài liệu hợp nhất và cập nhật các đặc tả từ Bài kiểm tra số 1 và Bài kiểm tra số 2 theo phiên bản thiết kế thực tế hiện tại (**Polyrepo + Modular Monolith 3-Layer**).

### 1.2. Phạm vi hệ thống
- **Trong phạm vi (In-scope):**
  - **Bán hàng tại quầy (POS):** Tìm/quét mã vạch sản phẩm, lập hóa đơn, áp dụng chiết khấu, ghi nhận thanh toán (`CASH`, `TRANSFER`, `CARD`), xuất mẫu in hóa đơn nhiệt (58mm/80mm), hủy hóa đơn có ghi lý do.
  - **Quản lý sản phẩm & danh mục:** Thêm, sửa, tìm kiếm, lọc theo danh mục/trạng thái, ngừng kinh doanh (xóa mềm `active = false`), kiểm tra trùng lặp `sku` / `barcode`.
  - **Quản lý & đồng bộ tồn kho:** Trừ kho tự động khi bán hàng, hoàn kho khi hủy đơn, nhập hàng từ nhà cung cấp, kiểm kê điều chỉnh số lượng và lưu vết sổ cái bất biến (`inventory_transactions`).
  - **Quản lý khách hàng:** Lưu trữ thông tin khách hàng, tra cứu nhanh theo số điện thoại tại quầy và xem lịch sử hóa đơn.
  - **Báo cáo & Quản trị:** Thống kê doanh thu theo ngày/tháng, top sản phẩm bán chạy, cảnh báo mặt hàng dưới ngưỡng tồn tối thiểu, phân quyền 3 vai trò, ghi nhật ký kiểm toán (`audit_logs`) và sao lưu dữ liệu.
- **Ngoài phạm vi (Out-of-scope):**
  - Không triển khai sàn thương mại điện tử công cộng (B2C online), không quản lý chuỗi nhiều chi nhánh phân tán địa lý, không tích hợp cổng thanh toán quốc tế hay hệ thống kế toán thuế doanh nghiệp lớn.

### 1.3. Các bên liên quan (Stakeholders)
| STT | Nhóm Stakeholder | Vai trò | Mối quan tâm chính đối với kiến trúc |
| :-: | :--- | :--- | :--- |
| 1 | **Nhân viên bán hàng** *(Thu ngân)* | Người dùng trực tiếp tại quầy | Giao diện POS nhanh, quét mã vạch chính xác, tạo hóa đơn `< 2 giây`, báo ngay khi hết hàng. |
| 2 | **Nhân viên kho** | Người dùng quản lý nhập – kiểm kê | Số liệu tồn kho khớp thực tế khi nhập/điều chỉnh song song với hoạt động bán hàng tại quầy. |
| 3 | **Chủ cửa hàng / Quản lý** | Chủ đầu tư & Người quản trị | Chi phí vận hành thấp, số liệu doanh thu minh bạch, chống gian lận hủy đơn/sửa kho, dễ sao lưu và khôi phục. |
| 4 | **Khách hàng mua lẻ** | Đối tượng giao dịch gián tiếp | Thanh toán nhanh, hóa đơn rõ ràng, bảo mật số điện thoại và lịch sử mua. |
| 5 | **Người hỗ trợ kỹ thuật / Nhóm phát triển** | Bảo trì & Triển khai | Mã nguồn tách 2 repo rõ ràng (`Backend`/`Frontend`), đóng gói Docker gọn, dễ nâng cấp `<= 30 phút`. |

### 1.4. Các giả định (Assumptions) và Ràng buộc (Constraints)
- **Giả định (Assumptions):**
  1. Cửa hàng có kết nối mạng nội bộ (LAN/Wi-Fi) ổn định giữa các máy trạm quầy thu ngân/kho với máy chủ cục bộ hoặc VPS thuê ngoài.
  2. Máy tính tại quầy thu ngân chạy trình duyệt Web hiện đại (Chrome/Edge), kết nối máy quét mã vạch chuẩn **USB/HID (Keyboard Wedge)** và máy in nhiệt khổ 58mm/80mm đã cài driver hệ điều hành.
  3. Cửa hàng có số lượng nhân sự và dữ liệu nằm trong ngưỡng thiết kế (5–10 nhân viên đồng thời, ~5.000 sản phẩm, ~20.000 khách hàng, ~100.000 hóa đơn/năm).
- **Ràng buộc hệ thống & kiến trúc (Constraints):**
  1. **Ràng buộc định hướng kiến trúc:** Phải tách rõ **Giao diện – Nghiệp vụ – Dữ liệu**; mã nguồn tổ chức theo mô hình **Polyrepo** (`small-shop-pos-backend` + `small-shop-pos-frontend`).
  2. **Ràng buộc dữ liệu & đồng thời:** Bắt buộc dùng CSDL quan hệ chuẩn **ACID** (PostgreSQL 16), đảm bảo nhất quán tồn kho qua cả 4 nghiệp vụ (`tạo đơn`, `hủy đơn`, `nhập hàng`, `điều chỉnh`), **0% tồn kho âm**.
  3. **Ràng buộc hạ tầng & chi phí:** Chạy được trên **01 máy chủ tại cửa hàng hoặc 01 VPS phổ thông** (2 vCPU, 4 GB RAM), ưu tiên 100% công nghệ mã nguồn mở miễn phí bản quyền.
  4. **Ràng buộc vận hành (Không có IT chuyên trách):** Sao lưu tự động `>= 1 lần/ngày` (`RPO <= 24h`), khôi phục hoàn toàn `<= 4 giờ` (`RTO`), nâng cấp phiên bản dừng bán hàng `<= 30 phút`.

### 1.5. Thuật ngữ và Từ viết tắt (Glossary)
| Thuật ngữ / Viết tắt | Giải thích chi tiết |
| :--- | :--- |
| **POS (Point of Sale)** | Điểm bán hàng / Màn hình tính tiền, quét mã vạch và in hóa đơn tại quầy. |
| **SAD / 4+1 Views** | *Software Architecture Document* – Tài liệu Kiến trúc Phần mềm mô hình hóa theo 5 góc nhìn của Philippe Kruchten (*Logical, Development, Process, Physical, Scenario*). |
| **Polyrepo** | Mô hình quản lý mã nguồn tách Frontend (`small-shop-pos-frontend`) và Backend (`small-shop-pos-backend`) thành 2 repository Git độc lập. |
| **Modular Monolith + 3-Layer** | Kiến trúc triển khai 1 khối ứng dụng Backend duy nhất nhưng chia tách rạch ròi các mô-đun nghiệp vụ và 3 tầng *Controller – Service – Repository*. |
| **ACID & Pessimistic Lock** | Tính chất giao dịch toàn vẹn của CSDL và cơ chế khóa bi quan cấp dòng (`SELECT ... FOR UPDATE`) chống tranh chấp đồng thời. |
| **RBAC (Role-Based Access Control)** | Kiểm soát truy cập theo vai trò (`OWNER`, `CASHIER`, `WAREHOUSE`). |
| **FR / NFR / QAS** | Yêu cầu Chức năng / Yêu cầu Phi chức năng / Kịch bản Thuộc tính Chất lượng (6 thành phần SEI). |
| **RPO / RTO** | *Recovery Point Objective* (Mất dữ liệu tối đa chấp nhận được) / *Recovery Time Objective* (Thời gian khôi phục tối đa). |
| **SKU / HID** | *Stock Keeping Unit* (Mã định danh nội bộ sản phẩm) / *Human Interface Device* (Chuẩn thiết bị nhập liệu USB như máy quét mã vạch). |

---

## PHẦN 2. CẬP NHẬT YÊU CẦU CHỨC NĂNG, PHI CHỨC NĂNG & KỊCH BẢN CHẤT LƯỢNG

Phần này cập nhật và ánh xạ trực tiếp các yêu cầu từ Bài kiểm tra số 1 sang phiên bản thiết kế **Spring Boot 3.5.3 + React 19 + PostgreSQL 16 (Polyrepo)** hiện tại:

### 2.1. Cập nhật Yêu cầu Chức năng (FRs) theo Module Thiết kế
| Mã FR | Chức năng cốt lõi | Module Backend | Màn hình Frontend | Cập nhật chi tiết thiết kế hiện tại |
| :-: | :--- | :--- | :--- | :--- |
| **FR-01** | Bán hàng tại quầy (POS) & Hóa đơn | `modules/orders` | `pages/pos`, `pages/customers` | Hỗ trợ quét barcode, tính tổng/chiết khấu, lưu `orders` + `order_items`, hỗ trợ 3 phương thức (`CASH`, `TRANSFER`, `CARD`), in bill nhiệt 58/80mm, hủy đơn (`OWNER` + ghi lý do). |
| **FR-02** | Quản lý danh mục & sản phẩm | `modules/products` | `pages/products` | Thêm, sửa, xem danh sách phân trang, tìm theo tên/SKU/barcode, lọc theo danh mục & trạng thái, ngừng kinh doanh (`active = false`), kiểm tra trùng `sku` & `barcode`. |
| **FR-03** | Quản lý & đồng bộ tồn kho | `modules/inventory` | `pages/inventory` | Tự động trừ kho (`SALE_OUT`), hoàn kho (`CANCEL_IN`), nhập hàng (`IMPORT_IN`), kiểm kê điều chỉnh (`ADJUST`) kèm khóa dòng `PESSIMISTIC_WRITE` và sổ cái `inventory_transactions`. |
| **FR-04** | Quản lý khách hàng | `modules/customers` | `pages/customers`, `pages/pos` | CRUD khách hàng, tìm nhanh theo `phone` tại quầy POS, xem lịch sử hóa đơn đã mua (mặc định có khách lẻ tại quầy). |
| **FR-05** | Báo cáo doanh thu & tồn kho | `modules/reports` | `pages/reports` | Thống kê doanh thu theo ngày/tháng (chỉ tính đơn `COMPLETED`), top sản phẩm bán chạy, danh sách cảnh báo sản phẩm có `stock_qty <= min_stock_threshold`. |
| **FR-06** | Tài khoản, phân quyền & sao lưu | `common/security`, `common/audit`, `modules/backup` | `pages/login`, `pages/reports` | Xác thực JWT + `BCrypt`, phân quyền 3 vai trò (`OWNER`, `CASHIER`, `WAREHOUSE`), ghi `audit_logs`, xuất sao lưu DB (`pg_dump` / script `backup.sh`). |

### 2.2. Cập nhật Yêu cầu Phi chức năng (NFRs) & Kịch bản Chất lượng (QAS)
| Mã NFR / QAS | Chỉ tiêu định lượng | Giải pháp kỹ thuật cập nhật theo phiên bản thiết kế hiện tại |
| :-: | :--- | :--- |
| **NFR-01 / QAS-01** *(Hiệu năng)* | Tạo đơn + trừ kho `< 2s` (p95); quét mã `< 0,5s`; 5–10 nhân viên đồng thời | Pool kết nối **HikariCP** (`maximum-pool-size: 25`), B-Tree Index trên `products(barcode)`, `products(name)`, `orders(created_at DESC)`, `customers(phone)`. |
| **NFR-02 / QAS-02** *(Nhất quán kho)* | `0%` tồn kho âm; 100% giao dịch kho đạt chuẩn ACID | Spring `@Transactional(rollbackFor = Exception.class)` + `@Lock(LockModeType.PESSIMISTIC_WRITE)` sắp xếp `id ASC` + ràng buộc vật lý `CHECK (stock_qty >= 0)` trong PostgreSQL 16. |
| **NFR-03 / QAS-03** *(Sao lưu & Phục hồi)* | Backup tự động `>= 1 lần/ngày` (`RPO <= 24h`); `RTO <= 4 giờ` | Script `deploy/backup.sh` chạy `pg_dump \| gzip` + `sha256sum` xoay vòng 30 ngày; khôi phục nhanh bằng `docker compose` + `gunzip \| psql`. |
| **NFR-04** *(Sẵn sàng)* | Uptime `>= 99%`; tự phục hồi tiến trình `<= 60s` | Spring Boot Actuator (`/actuator/health`) kết hợp Docker `restart: always` & `healthcheck` mỗi 30 giây. |
| **NFR-05 / QAS-05** *(Triển khai)* | Chạy trên 1 máy chủ/VPS; dừng bán hàng nâng cấp `<= 30 phút` | Đóng gói `deploy/docker-compose.yml` (3 container: `postgres`, `backend`, `frontend` Nginx) + **Flyway** tự động chạy SQL migration khi khởi động. |
| **NFR-06 / QAS-04** *(Mở rộng)* | 5K SP, 20K KH, 100K đơn/năm; mở rộng 2–3x giữ `< 2s` | Tách biệt hoàn toàn 2 repo nên dễ scale độc lập container `frontend` (stateless Nginx), nâng cấp CPU/RAM hoặc tách PostgreSQL sang node riêng. |
| **NFR-07** *(Bảo trì)* | Tách rõ Giao diện – Nghiệp vụ – Dữ liệu | **Polyrepo**: `small-shop-pos-frontend` (React SPA) giao tiếp qua REST + CORS với `small-shop-pos-backend` (`@RestController` → `@Service` → `@Repository`). |
| **NFR-08 / QAS-06** *(Bảo mật)* | 100% xác thực JWT, BCrypt, phân quyền & Audit Log | **Spring Security 6** + `jjwt 0.13.0` + `@PreAuthorize`, CORS giới hạn origin, `audit_logs` lưu chi tiết `JSONB`. |
| **NFR-09** *(Sử dụng & Thiết bị)* | Học thao tác `<= 30 phút`; tương thích USB/HID & máy in 58/80mm | Giao diện POS TailwindCSS trực quan, auto-focus ô quét mã vạch, CSS `@media print` tối ưu khổ giấy nhiệt. |

---

## PHẦN 3. KIẾN TRÚC TỔNG THỂ VÀ MÔ HÌNH 4+1 VIEWS (ĐỒNG BỘ PHƯƠNG ÁN ĐÃ CHỌN)

Hệ thống giữ nhất quán quyết định kiến trúc từ Bài kiểm tra số 2: **Polyrepo (tách 2 repository Frontend & Backend độc lập) kết hợp Modular Monolith 3-Layer** bên trong Backend. Toàn bộ 5 khung nhìn của mô hình 4+1 Views và sơ đồ tuần tự đồng bộ tồn kho thống nhất như sau:

1. **Logical View (Khung nhìn Logic):** Phân tách 4 tầng rõ rệt (*Presentation React SPA* → *API & Security Spring Web/Security* → *6 Business Modules `@Service`* → *Spring Data JPA + Flyway + PostgreSQL 16*).

![Sơ đồ Khung nhìn Logic](./diagrams/01_logical_view.png)

2. **Development View (Khung nhìn Phát triển – Polyrepo):** Phản ánh chính xác 2 repository đang tổ chức trên GitHub (`small-shop-pos-backend` chứa Spring Boot + Flyway + `deploy/` + `docs/`; `small-shop-pos-frontend` chứa React 19 + Vite + Nginx) cùng quy tắc phụ thuộc một chiều qua REST + CORS.

![Sơ đồ Khung nhìn Phát triển](./diagrams/02_development_view.png)

3. **Process View (Khung nhìn Tiến trình):** Luồng Request–Response đồng bộ qua Nginx Proxy, HikariCP Pool (`25` kết nối), `@Transactional` + `lock_timeout = 3000ms` và PostgreSQL Row-level Lock Manager; kết hợp tiến trình nền Auto-Backup Cron, Logback Rotating Logs và Actuator Health Check.

![Sơ đồ Khung nhìn Tiến trình](./diagrams/03_process_view.png)

4. **Physical / Deployment View (Khung nhìn Triển khai):** Triển khai tập trung trên **01 máy chủ tại cửa hàng hoặc 01 VPS phổ thông** bằng Docker Compose (`frontend` Nginx `:80`, `backend` Spring Boot `:8080`, `postgres` `:5432` nội bộ), kết nối các máy quầy (USB/HID barcode scanner + máy in nhiệt) và kho lưu trữ sao lưu ngoài.

![Sơ đồ Khung nhìn Triển khai](./diagrams/04_deployment_view.png)

5. **Scenario View & Sơ đồ tuần tự xử lý đồng thời:** Ánh xạ 4 kịch bản sử dụng trọng tâm (`SC-01` đến `SC-04`) và luồng 22 bước xử lý tranh chấp đồng thời giữa Quầy A & Quầy B tại thời điểm `stock_qty = 4`.

![Sơ đồ Khung nhìn Kịch bản](./diagrams/05_scenario_view.png)

![Sơ đồ tuần tự xử lý tranh chấp đồng thời tồn kho](./diagrams/06_concurrency_sequence.png)

---

## PHẦN 4. CẤU TRÚC MÃ NGUỒN, PHÂN CHIA MODULE VÀ HỢP ĐỒNG API

### 4.1. Cấu trúc mã nguồn thực tế đã khởi tạo
- **Repository 1 – Backend (`small-shop-pos-backend`):**
  - `pom.xml`: Spring Boot `3.5.3` (Java `21`), `spring-boot-starter-web`, `data-jpa`, `security`, `validation`, `actuator`, `postgresql`, `flyway-core`, `flyway-database-postgresql`, `jjwt 0.13.0`.
  - `src/main/java/com/shoppos/common/`: Chứa 4 gói hạ tầng dùng chung `security`, `exception`, `audit`, `config`.
  - `src/main/java/com/shoppos/modules/`: Chứa 6 mô-đun nghiệp vụ độc lập `orders`, `inventory`, `products`, `customers`, `reports`, `backup`. Bên trong mỗi mô-đun chia đều 5 gói con: `controller/`, `service/`, `repository/`, `entity/`, `dto/`.
- **Repository 2 – Frontend (`small-shop-pos-frontend`):**
  - `package.json`: React `19.3.1`, React Router `7.18.7`, Axios `1.22.0`, Lucide React `1.89.0`, TailwindCSS `4.3.5`, TypeScript `7.0.2`, Vite `8.4.2`.
  - `src/pages/{pos, inventory, products, customers, reports}/`: Tách màn hình theo từng phân hệ.
  - `src/services/api/`, `src/components/`, `src/types/`: Tách lớp gọi API, giao diện dùng chung và kiểu dữ liệu TypeScript.

### 4.2. Đặc tả Hợp đồng REST API & Phạm vi chức năng Demo
Bảng dưới đây đặc tả đầy đủ các API phục vụ chức năng nghiệp vụ cốt lõi (Tiêu chí 5) và quản lý dữ liệu cơ bản thêm/sửa/xóa mềm/xem/tìm/lọc/thống kê (Tiêu chí 6):

| Nhóm chức năng | Method & Endpoint | Quyền (`@PreAuthorize`) | Mô tả xử lý & Dữ liệu đầu vào/ra |
| :--- | :--- | :--- | :--- |
| **Xác thực** | `POST /api/auth/login` | Public | Kiểm tra `username/password` (BCrypt), trả `accessToken` (JWT) + thông tin vai trò. |
| | `GET /api/auth/me` | Authenticated | Lấy hồ sơ & vai trò người dùng đang đăng nhập. |
| **Danh mục & Sản phẩm** | `GET /api/categories` | Authenticated | Lấy danh sách danh mục sản phẩm. |
| | `POST /api/categories` | `OWNER`, `WAREHOUSE` | Thêm danh mục mới (validate tên không rỗng, không trùng). |
| | `GET /api/products?q=&categoryId=&active=&page=` | Authenticated | Tìm kiếm theo tên/SKU/barcode, lọc theo danh mục/trạng thái, phân trang. |
| | `GET /api/products/barcode/{barcode}` | Authenticated | Tra cứu nhanh `< 0.5s` theo mã vạch từ máy quét tại quầy POS. |
| | `POST /api/products` · `PUT /api/products/{id}` | `OWNER`, `WAREHOUSE` | Thêm / sửa sản phẩm (kiểm tra trùng `sku`/`barcode`, giá `>= 0`). |
| | `PATCH /api/products/{id}/status` | `OWNER`, `WAREHOUSE` | Ngừng kinh doanh (`active = false`) thay vì xóa cứng để bảo toàn lịch sử hóa đơn. |
| **Khách hàng** | `GET /api/customers?q=` · `POST /api/customers` · `PUT /api/customers/{id}` | Authenticated | Xem danh sách, tìm nhanh theo SĐT tại quầy, thêm/sửa khách hàng. |
| | `GET /api/customers/{id}/orders` | Authenticated | Xem lịch sử các hóa đơn đã mua của khách hàng. |
| **Kho & Đồng bộ tồn** | `POST /api/inventory/import` | `OWNER`, `WAREHOUSE` | Nhập hàng tăng tồn kho (`IMPORT_IN`), khóa dòng `FOR UPDATE`, ghi sổ cái kho. |
| | `POST /api/inventory/adjust` | `OWNER`, `WAREHOUSE` | Điều chỉnh kiểm kê (`ADJUST`, bắt buộc lý do), chặn nếu làm tồn `< 0`, ghi `audit_logs`. |
| | `GET /api/inventory/transactions?productId=&type=` | `OWNER`, `WAREHOUSE` | Xem & lọc lịch sử biến động tồn kho (`SALE_OUT`, `CANCEL_IN`, `IMPORT_IN`, `ADJUST`). |
| **Bán hàng POS & Hóa đơn** | `POST /api/orders` | `OWNER`, `CASHIER` | **Nghiệp vụ lõi:** Tạo hóa đơn + gọi `InventoryService.reserveStock` trong 1 `@Transactional` (`< 2s`, trả `201` hoặc `409` nếu thiếu hàng). |
| | `GET /api/orders?from=&to=&status=&orderCode=` | Authenticated | Xem danh sách, lọc hóa đơn theo ngày/trạng thái, xem chi tiết `order_items`. |
| | `POST /api/orders/{id}/cancel` | `OWNER` | Hủy hóa đơn (bắt buộc lý do), khóa dòng hóa đơn chống hủy 2 lần, cộng hoàn kho (`CANCEL_IN`), ghi `audit_logs`. |
| **Báo cáo & Sao lưu** | `GET /api/reports/revenue?from=&to=` | `OWNER` | Thống kê doanh thu, số đơn thành công theo ngày/tháng. |
| | `GET /api/reports/top-products?from=&to=&limit=` | `OWNER` | Thống kê top sản phẩm bán chạy nhất. |
| | `GET /api/reports/low-stock` | `OWNER`, `WAREHOUSE` | Danh sách sản phẩm có `stock_qty <= min_stock_threshold`. |
| | `POST /api/backup/export` | `OWNER` | Kích hoạt tạo/tải bản sao lưu dữ liệu CSDL (minh họa `NFR-03`). |

---

## PHẦN 5. GIẢI PHÁP KỸ THUẬT CHO NFRs, KIỂM TRA ĐẦU VÀO VÀ XỬ LÝ LỖI

### 5.1. Kiểm soát đồng thời & Hiệu năng (`NFR-01`, `NFR-02`)
Để giải quyết bài toán **đồng bộ tồn kho khi nhiều nhân viên tạo đơn đồng thời**, tầng `repository` và `service` triển khai mô hình khóa bi quan 3 lớp:
1. **Sắp xếp danh sách mã sản phẩm tăng dần (`ORDER BY id ASC`):** Trước khi khóa nhiều dòng trong một giỏ hàng, `OrderService` sắp xếp `productId` tăng dần để loại bỏ hoàn toàn nguy cơ Deadlock giữa các quầy.
2. **Khóa cấp dòng trong ACID Transaction:** Repository sử dụng `@Lock(LockModeType.PESSIMISTIC_WRITE)` sinh câu lệnh `SELECT ... FROM products WHERE id IN (...) ORDER BY id ASC FOR UPDATE`, kết hợp `lock_timeout = 3000ms` và `statement_timeout = 5000ms` đã cấu hình sẵn trong `HikariCP` (`application.yml`).
3. **Chốt chặn vật lý & Sổ cái:** Tầng PostgreSQL giữ ràng buộc `CHECK (stock_qty >= 0)` trên bảng `products` và ghi bất biến `inventory_transactions` (`stock_before`, `quantity_delta`, `stock_after`) trong cùng giao dịch.

### 5.2. Bảo mật, Phân quyền & Logging (`NFR-08`)
- **Xác thực & Phân quyền:** Mật khẩu lưu dưới dạng `BCrypt` trong `users.password_hash`. Khi đăng nhập, Backend phát hành JWT ký bằng thuật toán HMAC-SHA256 (`jjwt 0.13.0`, thời hạn access token `1 giờ`). Bộ lọc `JwtAuthenticationFilter` trích xuất vai trò (`ROLE_OWNER`, `ROLE_CASHIER`, `ROLE_WAREHOUSE`) để `@PreAuthorize` kiểm tra trước khi vào Service.
- **CORS giữa 2 Repo:** `SecurityConfig` cho phép origin của Frontend (`http://localhost:5173` lúc dev và domain Nginx khi deploy) gọi API qua header `Authorization: Bearer <token>`.
- **Logging & Audit:** `logback-spring.xml` (đã cấu hình sẵn) ghi log xoay vòng tối đa `20MB/tệp`, lưu `30 ngày` (`totalSizeCap: 500MB`). Các thao tác nhạy cảm (`CANCEL_ORDER`, `ADJUST_STOCK`) được ghi chi tiết vào bảng `audit_logs` dưới dạng `JSONB`.

### 5.3. Kiểm tra dữ liệu đầu vào & Xử lý lỗi tập trung
Tất cả DTO đầu vào sử dụng **Jakarta Bean Validation** (`@NotBlank`, `@NotNull`, `@Positive`, `@Min(0)`, `@NotEmpty`) kết hợp `@RestControllerAdvice` (`GlobalExceptionHandler`) trả về cấu trúc JSON thống nhất cho Frontend hiển thị thông báo rõ ràng:

| Mã HTTP | Tình huống lỗi thường gặp | Thông điệp phản hồi chuẩn cho người dùng |
| :---: | :--- | :--- |
| **`400 Bad Request`** | Sai dữ liệu đầu vào (giá âm, số lượng `<= 0`, thiếu tên sản phẩm, thiếu lý do hủy/điều chỉnh) | Trả chi tiết từng trường lỗi (`fieldErrors`) để form React tô đỏ và báo ngay dưới ô nhập. |
| **`401 Unauthorized`** | Sai tài khoản/mật khẩu hoặc JWT hết hạn | Hiển thị *"Tài khoản hoặc mật khẩu không đúng"* hoặc tự động chuyển về trang `/login`. |
| **`403 Forbidden`** | Thu ngân cố tình gọi API hủy đơn hoặc chỉnh sửa tồn kho | Hiển thị *"Bạn không có quyền thực hiện thao tác này"* và ẩn nút chức năng trên UI. |
| **`404 Not Found`** | Không tìm thấy mã sản phẩm, mã vạch hoặc hóa đơn | Hiển thị *"Không tìm thấy sản phẩm / hóa đơn tương ứng"*. |
| **`409 Conflict`** | Trùng `sku`/`barcode`, hoặc **tồn kho không đủ khi tranh chấp đồng thời**, hoặc hóa đơn đã bị hủy trước đó | Hiển thị cảnh báo nổi bật tại quầy POS: *"Sản phẩm [Tên SP] chỉ còn [X] trong kho, không đủ để bán [Y]"* giúp thu ngân xử lý ngay. |

---

## PHẦN 6. MÔ HÌNH DỮ LIỆU (ERD), QUAN HỆ THỰC THỂ & DỮ LIỆU MẪU

### 6.1. Sơ đồ Thực thể – Liên kết (ERD)
Sơ đồ dưới đây phản ánh chính xác 100% cấu trúc 8 bảng đã được định nghĩa trong tệp Flyway migration `V1__init_schema.sql`:

![Sơ đồ Mô hình dữ liệu quan hệ ERD](./diagrams/07_erd_data_model.png)

### 6.2. Mô tả các thực thể chính & Mối quan hệ
| Thực thể (Bảng) | Khóa chính & Khóa ngoại | Ràng buộc & Mối quan hệ chính |
| :--- | :--- | :--- |
| **`users`** | PK: `id` | Lưu tài khoản nhân sự với `role IN ('OWNER', 'CASHIER', 'WAREHOUSE')`. Quan hệ `1-N` tới `orders` (`cashier_id`, `cancelled_by`), `inventory_transactions` (`performed_by`) và `audit_logs`. |
| **`categories`** | PK: `id` | Danh mục hàng hóa (`name` duy nhất). Quan hệ `1-N` tới `products`. |
| **`products`** | PK: `id`<br>FK: `category_id` | Lưu thông tin sản phẩm (`sku` & `barcode` duy nhất). Chứa chốt chặn **`CHECK (stock_qty >= 0)`**, `cost_price >= 0`, `sale_price >= 0`, và các B-Tree Index cho tìm kiếm nhanh. Quan hệ `1-N` tới `order_items` và `inventory_transactions`. |
| **`customers`** | PK: `id` | Lưu thông tin khách hàng (`phone` duy nhất, có index). Quan hệ `1-N` tới `orders`. |
| **`orders`** | PK: `id`<br>FK: `cashier_id`, `customer_id`, `cancelled_by` | Lưu hóa đơn bán hàng (`order_code` duy nhất, `status IN ('COMPLETED', 'CANCELLED')`, `payment_method IN ('CASH', 'TRANSFER', 'CARD')`). Quan hệ `1-N` tới `order_items` (`ON DELETE CASCADE`). |
| **`order_items`** | PK: `id`<br>FK: `order_id`, `product_id` | Lưu chi tiết từng dòng hàng bán (`quantity > 0`), lưu `product_name_snapshot` và `unit_price` tại thời điểm bán để không bị sai lịch sử khi đổi giá sản phẩm về sau. |
| **`inventory_transactions`** | PK: `id`<br>FK: `product_id`, `performed_by` | Sổ cái biến động kho bất biến (`tx_type IN ('SALE_OUT', 'CANCEL_IN', 'IMPORT_IN', 'ADJUST')`), ghi nhận `stock_before`, `quantity_delta`, `stock_after` và `reference_type/id`. |
| **`audit_logs`** | PK: `id`<br>FK: `user_id` | Nhật ký kiểm toán các thao tác nhạy cảm (`action`, `entity_type`, `entity_id`, `details JSONB`). |

### 6.3. Dữ liệu mẫu khởi tạo (`V2__seed_data.sql` & Tài khoản mẫu)
Hệ thống đã cấu hình sẵn tệp `V2__seed_data.sql` để Flyway tự động nạp ngay khi khởi động lần đầu:
- **4 danh mục:** *Đồ uống*, *Bánh kẹo*, *Nhu yếu phẩm*, *Hóa mỹ phẩm*.
- **7 sản phẩm mẫu (`SP001` → `SP007`):** Có đủ mã vạch chuẩn EAN-13, giá vốn/giá bán và ngưỡng tồn tối thiểu. Đặc biệt sản phẩm **`SP003` (*Trà xanh Không Độ 455ml*) có `stock_qty = 4`** được thiết kế khớp trực tiếp với kịch bản kiểm thử tranh chấp đồng thời `QAS-02`.
- **3 khách hàng mẫu:** *Khách lẻ tại quầy* (mặc định), *Nguyễn Văn An* (`0912345678`), *Trần Thị Bình* (`0987654321`).
- **4 tài khoản mẫu (mật khẩu băm `BCrypt` qua `DataInitializer` khi chạy demo):**

| Tên đăng nhập | Vai trò (`role`) | Mật khẩu mẫu (Dev/Demo) | Phạm vi thao tác |
| :--- | :---: | :---: | :--- |
| `owner` | `OWNER` | `123456` | Toàn quyền: Bán hàng, SP, Kho, Hủy đơn, Báo cáo, Sao lưu |
| `cashier1` | `CASHIER` | `123456` | Bán hàng tại quầy POS (Quầy A), xem SP/KH, xem hóa đơn |
| `cashier2` | `CASHIER` | `123456` | Bán hàng tại quầy POS (Quầy B – dùng test đồng thời với Quầy A) |
| `warehouse1` | `WAREHOUSE` | `123456` | Quản lý danh mục/SP, Nhập hàng, Điều chỉnh kho, Xem cảnh báo tồn |

---

## PHẦN 7. HƯỚNG DẪN CÀI ĐẶT, CHẠY CHƯƠNG TRÌNH VÀ KỊCH BẢN DEMO

### 7.1. Yêu cầu môi trường
- **Chạy trực tiếp trên máy (Local Development):** Java `21+` (đã kiểm chứng biên dịch với JDK `25.0.1`), Node.js `20+` & npm, PostgreSQL `16` (đang chạy ở cổng `5432`). Không cần cài Maven rời vì Backend đã kèm sẵn Maven Wrapper (`mvnw.cmd`).
- **Hoặc chạy qua Docker:** Docker & Docker Compose (sử dụng tệp `deploy/docker-compose.yml` trong `small-shop-pos-backend`).

### 7.2. Các bước khởi chạy hệ thống (Từ 2 Repository độc lập)

**Bước 1 – Chuẩn bị Cơ sở dữ liệu PostgreSQL 16:**
Tạo database trống tên `small_shop_pos` (với user/password mặc định `postgres`/`postgres`, hoặc truyền biến môi trường `DB_URL`, `DB_USER`, `DB_PASSWORD`):
```sql
CREATE DATABASE small_shop_pos;
```

**Bước 2 – Khởi chạy Backend (`small-shop-pos-backend`):**
```powershell
cd D:\small-shop-pos-workspace\small-shop-pos-backend
.\mvnw.cmd spring-boot:run
```
- Flyway sẽ tự động thực thi `V1__init_schema.sql` và `V2__seed_data.sql`.
- Kiểm tra Backend sẵn sàng tại: `http://localhost:8080/actuator/health` → trả về `{"status":"UP"}`.

**Bước 3 – Khởi chạy Frontend (`small-shop-pos-frontend`):**
```powershell
cd D:\small-shop-pos-workspace\small-shop-pos-frontend
npm install
npm run dev
```
- Mở trình duyệt tại: `http://localhost:5173`. Mọi request `/api/*` sẽ được Vite tự động proxy sang `http://localhost:8080`.

*(Tùy chọn chạy bằng Docker toàn hệ thống trên 1 máy chủ/VPS)*:
```powershell
cd D:\small-shop-pos-workspace\small-shop-pos-backend\deploy
docker compose up -d --build
```

### 7.3. Kịch bản Trình bày Demo chuẩn (Bao phủ Tiêu chí 5, 6, 7, 8)
1. **Kiểm tra cấu trúc & dữ liệu khởi tạo:** Chỉ ra 2 repo độc lập, 8 bảng PostgreSQL vừa tạo qua Flyway và 7 sản phẩm mẫu.
2. **Demo Quản lý dữ liệu & Kiểm tra đầu vào / Phân quyền (`Tiêu chí 6, 8`):**
   - Đăng nhập bằng `warehouse1` (`WAREHOUSE`): thêm mới 1 sản phẩm, thử nhập giá âm hoặc mã vạch trùng để thấy hệ thống báo lỗi `400`/`409` rõ ràng; tìm kiếm & lọc sản phẩm theo danh mục.
   - Thử truy cập màn hình Báo cáo doanh thu bằng tài khoản `cashier1` → hệ thống từ chối (`403 Forbidden`).
3. **Demo Bán hàng POS & In hóa đơn (`Tiêu chí 5`):**
   - Đăng nhập bằng `cashier1` trên màn hình `/pos`, quét/nhập mã vạch `8934588012112` (`SP001`), chọn khách hàng theo SĐT `0912345678`, bấm Thanh toán và xem trước mẫu in hóa đơn nhiệt.
4. **Demo Bài toán Trọng tâm – Tranh chấp đồng thời tồn kho (`Tiêu chí 7 – QAS-02`):**
   - Mở **2 cửa sổ trình duyệt song song**: Tab 1 đăng nhập `cashier1` (Quầy A), Tab 2 đăng nhập `cashier2` (Quầy B).
   - Chọn sản phẩm **`SP003` (*Trà xanh Không Độ 455ml*, hiện tồn đúng `4` chai)**.
   - Quầy A đặt mua **`3` chai**, Quầy B đặt mua **`2` chai** và bấm **Thanh toán đồng thời**.
   - **Kết quả kỳ vọng:** Quầy đến trước thanh toán thành công (`HTTP 201`, tồn kho cập nhật về `1`), Quầy còn lại nhận thông báo `HTTP 409 Conflict` (*"Sản phẩm chỉ còn 1 trong kho"*), **tuyệt đối không để tồn kho âm**.
5. **Demo Hủy hóa đơn, Báo cáo & Kiểm kê (`Tiêu chí 5, 6`):**
   - Đăng nhập `owner` → kiểm tra trang Báo cáo doanh thu & cảnh báo `SP003` dưới ngưỡng tồn (`1 <= 10`) → thực hiện hủy hóa đơn vừa tạo → kiểm tra tồn kho `SP003` tự động hoàn về `4` và xuất hiện bản ghi `CANCEL_IN` trong lịch sử kho + `audit_logs`.

---

## PHẦN 8. TÀI LIỆU THAM KHẢO

1. Philippe Kruchten (1995), *Architectural Blueprints — The "4+1" View Model of Software Architecture*, IEEE Software, 12(6), pp. 42–50.
2. Len Bass, Paul Clements, Rick Kazman (2021), *Software Architecture in Practice (4th Edition)*, Addison-Wesley Professional.
3. Martin Kleppmann (2017), *Designing Data-Intensive Applications*, O'Reilly Media *(Chương 7: Transactions & Pessimistic Locking)*.
4. Spring Boot 3.5 & Spring Data JPA Reference Documentation — *Transaction Management & Pessimistic Locking*.
5. PostgreSQL 16 Official Documentation — *Chapter 13. Concurrency Control*.
6. Tài liệu đặc tả đề tài [ktra và thi.docx](file:///d:/kiến%20truc&%20thietke%20phan%20mem/ktra%20và%20thi.docx), [Bai_Kiem_Tra_So_1.md](./Bai_Kiem_Tra_So_1.md) và [Bai_Kiem_Tra_So_2.md](./Bai_Kiem_Tra_So_2.md).
