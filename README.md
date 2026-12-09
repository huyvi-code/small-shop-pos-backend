# Small Shop POS & Inventory System — Backend API & Architecture Docs

![Architecture](https://img.shields.io/badge/Architecture-Modular%20Monolith%20%2B%203--Layer-1565C0?style=flat-square)
![Backend](https://img.shields.io/badge/Backend-Java%2021%20%2B%20Spring%20Boot%203.5-6DB33F?style=flat-square)
![Database](https://img.shields.io/badge/Database-PostgreSQL%2016%20(ACID)-336791?style=flat-square)
![RepoType](https://img.shields.io/badge/Repository-Polyrepo%20(Backend%20%2B%20Docs)-00695C?style=flat-square)

- **Học phần:** Kiến trúc và Thiết kế phần mềm – Trường Đại học Công nghệ Thông tin và Truyền thông (ICTU)
- **Giảng viên hướng dẫn:** Nguyễn Thanh Hải
- **Đề tài:** Hệ thống quản lý bán hàng cho cửa hàng nhỏ
- **Frontend Repository (tách độc lập):** [`huyvi-code/small-shop-pos-frontend`](https://github.com/huyvi-code/small-shop-pos-frontend)

---

## 1. Tổng quan Kiến trúc & Bài toán trọng tâm

Hệ thống áp dụng kiến trúc **Polyrepo** ở mức quản lý mã nguồn (tách độc lập hoàn toàn **Frontend SPA** và **Backend REST API**), kết hợp **Modular Monolith + Phân tầng 3-Layer** bên trong Backend nhằm bảo đảm:
- Tách biệt rạch ròi **Giao diện (Presentation) – Nghiệp vụ (Business Logic) – Dữ liệu (Data Access/PostgreSQL)**.
- Giải quyết triệt để bài toán trọng tâm: **Đồng bộ tồn kho khi nhiều nhân viên tạo đơn, hủy đơn, nhập hàng hoặc điều chỉnh số lượng cùng lúc** (`< 2 giây`, tỷ lệ tồn kho âm `= 0%`).
- Chi phí triển khai thấp trên **01 máy chủ/VPS phổ thông**, tự động sao lưu hằng ngày (`RPO <= 24h`), phục hồi sự cố `<= 4 giờ` (`RTO`) và nâng cấp dừng bán hàng `<= 30 phút`.

---

## 2. Thiết kế Kiến trúc 4+1 Views & Xử lý Tranh chấp Đồng thời

- **Logical View:** Phân tách 4 lớp chức năng (`@RestController` + Spring Security JWT/RBAC → 6 Business `@Service` Modules → Spring Data JPA + Flyway → PostgreSQL 16).
  ![Logical View](./docs/diagrams/01_logical_view.png)
- **Development View (Polyrepo):** Tách 2 repository độc lập (`small-shop-pos-backend` & `small-shop-pos-frontend`), giao tiếp qua REST API + CORS/OpenAPI.
  ![Development View](./docs/diagrams/02_development_view.png)
- **Process View:** Đồng bộ thời gian thực qua HikariCP + Row-level Lock Manager (`lock_timeout = 3000ms`), kết hợp tiến trình nền Auto-Backup Cron (`23:30`), Logback & Health Check (`/actuator/health`).
  ![Process View](./docs/diagrams/03_process_view.png)
- **Deployment View:** Đóng gói 3 container (`frontend` Nginx SPA, `backend` Spring Boot :8080, `postgres` 16) trên 1 máy chủ/VPS duy nhất.
  ![Deployment View](./docs/diagrams/04_deployment_view.png)
- **Scenario View & Sơ đồ tuần tự Concurrency (`QAS-02`):** Áp dụng **ACID Transaction + `@Lock(LockModeType.PESSIMISTIC_WRITE)` (`SELECT ... FOR UPDATE ORDER BY id ASC`) + `CHECK (stock_qty >= 0)` + sổ cái `inventory_transactions`**.
  ![Concurrency Sequence](./docs/diagrams/06_concurrency_sequence.png)

---

## 3. Cấu trúc Repository Backend

```text
small-shop-pos-backend/
├── pom.xml                                  # Spring Boot 3.5.3, Web, JPA, Security, Flyway, PostgreSQL
├── mvnw / mvnw.cmd                          # Maven Wrapper (không cần cài Maven rời)
├── Dockerfile                               # Multi-stage build Java 21
├── deploy/
│   ├── docker-compose.yml                   # Chạy toàn hệ thống (Postgres + Backend + Frontend)
│   ├── backup.sh                            # Script tự động sao lưu hằng ngày
│   └── .env.example
├── docs/                                    # Hồ sơ kiến trúc & báo cáo kiểm tra
│   ├── Bai_Kiem_Tra_So_1.md / .docx         # NFRs, QAS (6 thành phần SEI) & Ràng buộc
│   ├── Bai_Kiem_Tra_So_2.md / .docx         # 4+1 Views, Phân tích đánh đổi & Concurrency
│   ├── TODO.md                              # Lộ trình & Phân công 4 thành viên
│   └── diagrams/                            # 6 sơ đồ kiến trúc & tuần tự (PNG)
└── src/main/
    ├── resources/
    │   ├── application.yml                  # HikariCP, Flyway, JWT, CORS (:5173)
    │   └── db/migration/
    │       ├── V1__init_schema.sql          # 8 bảng + CHECK (stock_qty >= 0) + Indexes
    │       └── V2__seed_data.sql            # Dữ liệu mẫu danh mục, sản phẩm, khách hàng
    └── java/com/shoppos/
        ├── SmallShopPosApplication.java
        ├── common/{security,exception,audit,config}/
        └── modules/{orders,inventory,products,customers,reports,backup}/
```

---

## 4. Hướng dẫn chạy cục bộ (Local Development)

1. Tạo database `small_shop_pos` trong **PostgreSQL 16** (cổng `5432`, cấu hình mặc định `postgres/postgres` trong `application.yml`).
2. Chạy Backend (Flyway sẽ tự động khởi tạo 8 bảng và dữ liệu mẫu):
   ```powershell
   .\mvnw.cmd spring-boot:run
   ```
3. Kiểm tra trạng thái Backend: mở `http://localhost:8080/actuator/health` → `{"status":"UP"}`.
4. Chạy song song **Frontend Repo** tại `../small-shop-pos-frontend` (cổng `5173`).

---

## 5. Tiến độ & Tài liệu giao nộp

- [x] **Bài kiểm tra số 1:** Đặc tả NFRs, QAS & Ràng buộc ([Word](./docs/Bai_Kiem_Tra_So_1.docx) | [Markdown](./docs/Bai_Kiem_Tra_So_1.md))
- [x] **Bài kiểm tra số 2:** Thiết kế 4+1 Views (Polyrepo), Đánh đổi, Công nghệ & Concurrency ([Word](./docs/Bai_Kiem_Tra_So_2.docx) | [Markdown](./docs/Bai_Kiem_Tra_So_2.md))
- [ ] **Bài kiểm tra số 3:** Tài liệu Kiến trúc Phần mềm (SAD) + Demo chương trình ([Kế hoạch chi tiết](./docs/TODO.md))
- [ ] **Thi kết thúc học phần:** Báo cáo tổng hợp, kiểm thử & triển khai
