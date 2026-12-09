# BÁO CÁO BÀI KIỂM TRA SỐ 2
## BẢN THIẾT KẾ KIẾN TRÚC (MODEL 4+1 VIEWS), GIẢI PHÁP CÔNG NGHỆ, PHÂN TÍCH ĐÁNH ĐỔI VÀ LUỒNG XỬ LÝ TRANH CHẤP ĐỒNG THỜI

- **Tên đề tài:** Hệ thống quản lý bán hàng cho cửa hàng nhỏ
- **Học phần:** Kiến trúc và Thiết kế phần mềm
- **Hạng mục giao nộp:** Bài kiểm tra số 2 (Bài kiểm tra kỹ năng 2 / Bài kiểm tra thường xuyên 2)
- **Đầu vào kế thừa từ Bài kiểm tra số 1:** Bộ yêu cầu chức năng (`FR-01` → `FR-06`), yêu cầu phi chức năng (`NFR-01` → `NFR-09`), kịch bản chất lượng (`QAS-01` → `QAS-06`) và 8 nhóm ràng buộc kiến trúc.

---

## PHẦN 1. ĐỀ XUẤT PHƯƠNG ÁN KIẾN TRÚC, PHÂN TÍCH ĐÁNH ĐỔI VÀ LỰA CHỌN CUỐI CÙNG

### 1.1. Tóm tắt các yêu cầu chi phối quyết định kiến trúc
Từ kết quả phân tích ở Bài kiểm tra số 1, kiến trúc hệ thống phải thỏa mãn đồng thời các điều kiện then chốt sau:
- **Định hướng cốt lõi:** Tách biệt rõ ràng **Giao diện – Nghiệp vụ – Dữ liệu** (`NFR-07`).
- **Bài toán trọng tâm:** Đồng bộ tồn kho khi nhiều nhân viên (5–10 người) tạo đơn, hủy đơn, nhập hàng hoặc điều chỉnh tồn kho cùng lúc với độ trễ tạo đơn `< 2 giây` và tỷ lệ tồn kho âm `= 0%` (`NFR-01`, `NFR-02`, `QAS-01`, `QAS-02`).
- **Triển khai & Chi phí:** Chạy trên **01 máy chủ tại cửa hàng hoặc 01 VPS chi phí thấp**, không có đội ngũ IT chuyên trách; thời gian dừng bán hàng để nâng cấp `<= 30 phút` (`NFR-05`).
- **Sao lưu & Phục hồi:** Tự động sao lưu tối thiểu 1 lần/ngày (`RPO <= 24 giờ`), phục hồi dữ liệu và dịch vụ trong `<= 4 giờ` (`NFR-03`, `QAS-03`).
- **Quy mô & Mở rộng:** Đáp ứng `5.000` sản phẩm, `20.000` khách hàng, `100.000` hóa đơn/năm và sẵn sàng mở rộng gấp 2–3 lần khi cửa hàng phát triển (`NFR-06`, `QAS-04`).

---

### 1.2. Đề xuất các phong cách / mẫu kiến trúc ứng viên

Dựa trên đặc thù bài toán quản lý bán hàng nội bộ quy mô nhỏ, nhóm đề xuất **03 phương án kiến trúc** khả thi để đưa vào phân tích đánh đổi:

#### Phương án 1: Kiến trúc Phân tầng truyền thống (Layered Architecture – 3-Layer Monolith)
- **Đặc trưng:** Toàn bộ ứng dụng backend được đóng gói thành một khối thống nhất chia theo 3 tầng ngang: *Presentation Layer (UI)* → *Business Logic Layer (BLL)* → *Data Access Layer (DAL)* kết nối tới 1 CSDL quan hệ duy nhất.
- **Cách tổ chức:** Các thành phần trong BLL thường tổ chức đơn giản theo chức năng hoặc tập trung trong các service lớn dùng chung trực tiếp các thực thể dữ liệu.

#### Phương án 2: Kiến trúc Monolith Mô-đun hóa kết hợp Phân tầng (Modular Monolith + 3-Layer)
- **Đặc trưng:** Vẫn đóng gói và triển khai như **một ứng dụng đơn lẻ** trên 1 máy chủ cùng **một CSDL quan hệ ACID**, nhưng bên trong mã nguồn được chia thành các **Mô-đun nghiệp vụ độc lập** (*Orders/POS, Inventory, Products, Customers, Reports, Auth/Backup*). Bên trong mỗi mô-đun tuân thủ nghiêm ngặt cấu trúc **3 tầng (Giao diện/API – Nghiệp vụ – Truy cập dữ liệu)** và giao tiếp giữa các mô-đun chỉ thông qua giao diện dịch vụ (Service Interface) rõ ràng.
- **Khả năng tiến hóa:** Dễ dàng trích xuất một mô-đun (ví dụ *Reports* hoặc *Inventory*) thành dịch vụ riêng trong tương lai nếu cửa hàng mở rộng thành chuỗi chi nhánh.

#### Phương án 3: Kiến trúc Vi dịch vụ (Microservices Architecture)
- **Đặc trưng:** Hệ thống bị phân rã thành nhiều dịch vụ triển khai độc lập (*Order Service, Inventory Service, Product Service, Customer Service, Report Service, Auth Service*), giao tiếp qua mạng bằng REST/gRPC hoặc Message Broker (RabbitMQ/Kafka), kết hợp API Gateway và mô hình Database-per-Service.

*(Lưu ý: Kiến trúc SOA truyền thống có độ phức tạp triển khai ESB/dịch vụ phân tán tương đồng Microservices so với quy mô cửa hàng nhỏ nên được đại diện chung trong nhóm phân tích đánh đổi với Phương án 3).*

---

### 1.3. Phân tích ưu điểm, nhược điểm và Ma trận đánh đổi (Trade-off Analysis)

| Tiêu chí đánh giá (Trọng số) | Phương án 1: Layered Architecture truyền thống | Phương án 2: Modular Monolith + 3-Layer | Phương án 3: Microservices Architecture |
| :--- | :--- | :--- | :--- |
| **1. Tách Giao diện – Nghiệp vụ – Dữ liệu** *(15%)* | **Ưu:** Tách 3 tầng ngang đơn giản, dễ hiểu.<br>**Nhược:** Khi tính năng tăng dễ bị phụ thuộc chéo giữa các bảng ở tầng nghiệp vụ (*Big Ball of Mud*). | **Ưu:** Tách 3 tầng ngang chặt chẽ đồng thời cô lập ranh giới từng mô-đun nghiệp vụ (`Orders`, `Inventory`...). | **Ưu:** Cô lập cao ở cấp độ tiến trình.<br>**Nhược:** Quá mức cần thiết, tăng mã nguồn giao tiếp giữa các dịch vụ. |
| **2. Hiệu năng & Đồng bộ tồn kho `< 2s`, `0%` âm kho** *(25%)* | **Ưu:** Gọi hàm trong bộ nhớ, dùng chung 1 ACID Transaction + khóa dòng `SELECT ... FOR UPDATE` rất nhanh (< 50–150ms). | **Ưu:** Tương tự PA1: giao dịch ACID cục bộ trong 1 DB duy nhất, kiểm soát đồng thời đơn giản, chính xác tuyệt đối, độ trễ cực thấp. | **Nhược:** Phải xử lý giao dịch phân tán (*Saga / 2PC / Eventual Consistency*) qua mạng; tăng độ trễ và rủi ro sai lệch tạm thời tồn kho giữa *Order* và *Inventory*. |
| **3. Chi phí hạ tầng & Vận hành** *(20%)* | **Ưu:** Cực thấp, chạy gọn trên 1 máy chủ/VPS (2–4 GB RAM). | **Ưu:** Cực thấp, chạy gọn trên **01 máy chủ/VPS** bằng Docker Compose, không tốn chi phí Message Broker hay Gateway phức tạp. | **Nhược:** Chi phí cao, tiêu tốn RAM/CPU cho nhiều container, API Gateway, Service Discovery, Broker và công cụ giám sát phân tán. |
| **4. Triển khai `<= 30p` & Phục hồi `<= 4h`** *(20%)* | **Ưu:** Chỉ triển khai 1 gói ứng dụng và backup/restore 1 DB duy nhất. | **Ưu:** Đóng gói gọn trong 1 stack Docker Compose; nâng cấp trong ~5–15 phút; sao lưu/khôi phục 1 CSDL PostgreSQL trong ~1–2 giờ. | **Nhược:** Triển khai và đồng bộ nhiều phiên bản service phức tạp; sao lưu/khôi phục nhất quán nhiều DB tại cùng một mốc thời gian rất khó khi không có IT chuyên trách. |
| **5. Bảo trì & Mở rộng tương lai** *(20%)* | **Ưu:** Dễ học với người mới.<br>**Nhược:** Khó tách module nếu sau này mở chuỗi nhiều chi nhánh. | **Ưu:** Sửa lỗi/thêm báo cáo khu trú trong 1 module; hỗ trợ mở rộng dọc (nâng VPS/tách DB) cho 2–3x tải hoặc tách service khi cần. | **Ưu:** Mở rộng ngang từng service rất tốt ở quy mô lớn.<br>**Nhược:** Độ phức tạp bảo trì, debug phân tán quá lớn đối với cửa hàng 5–10 nhân viên. |
| **Điểm tổng hợp (Thang 10)** | **7.8 / 10** | **9.3 / 10 (Khuyến nghị)** | **4.9 / 10** |

---

### 1.4. Quyết định kiến trúc cuối cùng và Lý giải

- **Quyết định:** Lựa chọn **Phương án 2 – Kiến trúc Monolith Mô-đun hóa kết hợp Phân tầng 3-Layer (Layered Modular Monolith)**.
- **Lý do lựa chọn dựa trên NFRs, FRs và Ràng buộc đề tài:**
  1. **Giải quyết triệt để bài toán trọng tâm (Đồng bộ tồn kho):** Nhờ dùng chung một CSDL quan hệ chuẩn ACID trong phạm vi một tiến trình Backend, nghiệp vụ `OrderService` và `InventoryService` thực thi chung trong một **Database Transaction** duy nhất. Hệ thống dễ dàng áp dụng khóa cấp dòng (*Row-level Pessimistic Lock*) để đảm bảo `0%` tồn kho âm và tốc độ phản hồi `< 2 giây` mà không phải đánh đổi bằng tính nhất quán cuối (*Eventual Consistency*) hay cơ chế *Saga* phức tạp của Microservices.
  2. **Tuân thủ tuyệt đối định hướng đề tài:** Tổ chức 3 tầng *Presentation – Business Logic – Data Access* rõ ràng, đồng thời phân rã thành các mô-đun nghiệp vụ (*Orders, Inventory, Products, Customers, Reports, Auth/Backup*) giúp nâng cao tính bảo trì (`NFR-07`).
  3. **Phù hợp ngân sách thấp và không có đội IT chuyên trách:** Toàn bộ hệ thống triển khai trên **01 máy chủ cửa hàng hoặc 01 VPS phổ thông** bằng Docker Compose, dễ nâng cấp trong `<= 30 phút` (`NFR-05`) và sao lưu/phục hồi toàn bộ 1 CSDL duy nhất trong `<= 4 giờ` (`NFR-03`).
  4. **Đủ dư địa mở rộng 2–3 lần (`NFR-06`, `QAS-04`):** Khi quy mô tăng lên 15.000 sản phẩm và 300.000 hóa đơn/năm, chỉ cần nâng cấp RAM/CPU hoặc tách container PostgreSQL sang một máy chủ riêng mà không cần viết lại mã nguồn.

---

## PHẦN 2. THIẾT KẾ MÔ HÌNH KIẾN TRÚC 4+1 VIEWS

Mô hình kiến trúc được trình bày đầy đủ theo 5 khung nhìn của **Philippe Kruchten (4+1 Architectural View Model)**: *Logical View, Development View, Process View, Physical/Deployment View* và *Scenario View*.

### 2.1. Logical View (Khung nhìn Logic)

Khung nhìn Logic mô tả sự phân tách các tầng và trách nhiệm của từng thành phần nghiệp vụ cốt lõi cùng mối quan hệ giữa chúng.

![Sơ đồ Khung nhìn Logic](./diagrams/01_logical_view.png)

#### Chi tiết trách nhiệm các thành phần nghiệp vụ chính:

| Tầng | Thành phần / Mô-đun | Trách nhiệm chính | Quan hệ phụ thuộc |
| :--- | :--- | :--- | :--- |
| **Presentation** | **POS Web UI & Back-office UI** | Giao diện bán hàng tại quầy (quét mã vạch, giỏ hàng, in hóa đơn nhiệt), giao diện quản lý sản phẩm, nhập/kiểm kho, khách hàng, báo cáo và sao lưu. | Chỉ gọi REST API (JSON) tới tầng Điều phối API; không chứa logic tính tồn kho hay câu lệnh SQL. |
| **API & Cross-cutting** | **@RestController, Spring Security, Bean Validation, Audit Logger** | Tiếp nhận yêu cầu HTTP, kiểm tra dữ liệu đầu vào (`@Valid` DTO), xác thực JWT và phân quyền 3 vai trò (`OWNER`, `CASHIER`, `WAREHOUSE`) qua Spring Security (`@PreAuthorize`), xử lý lỗi tập trung (`@RestControllerAdvice`) và ghi log thao tác nhạy cảm. | Chuyển yêu cầu hợp lệ xuống các `@Service` ở tầng Nghiệp vụ. |
| **Business Logic** | **Order & POS Service** | Điều phối lập hóa đơn (`FR-01`), tính tổng tiền, chiết khấu, xử lý hủy đơn; phối hợp chặt với `InventoryService` trong cùng một `@Transactional`. | Gọi `InventoryService`, `ProductService`, `CustomerService` và `OrderRepository`. |
| **Business Logic** | **Inventory Service *(Thành phần lõi)*** | Quản lý biến động tồn kho (`FR-03`): kiểm tra và giữ/trừ tồn kho khi tạo đơn, hoàn kho khi hủy đơn, nhập hàng, điều chỉnh tồn; thực thi khóa dòng chống tranh chấp đồng thời. | Gọi `InventoryRepository` với `@Lock(LockModeType.PESSIMISTIC_WRITE)`. |
| **Business Logic** | **Product & Category Service** | Thêm, sửa, ngừng kinh doanh sản phẩm (`FR-02`), kiểm tra trùng lặp mã vạch/SKU, tìm kiếm nhanh. | Gọi `ProductRepository`. |
| **Business Logic** | **Customer Service** | Quản lý hồ sơ khách hàng (`FR-04`), tra cứu nhanh theo số điện thoại tại quầy, truy xuất lịch sử hóa đơn. | Gọi `CustomerRepository`. |
| **Business Logic** | **Report & Analytics Service** | Tổng hợp báo cáo doanh thu ngày/tháng, top sản phẩm bán chạy, danh sách cảnh báo tồn kho thấp (`FR-05`). | Đọc dữ liệu tổng hợp từ các Repository (`@Transactional(readOnly = true)`). |
| **Business Logic** | **Auth & Backup Service** | Quản lý tài khoản, băm mật khẩu (`BCryptPasswordEncoder`), kích hoạt sao lưu thủ công/tự động và kiểm tra trạng thái bản sao lưu (`FR-06`). | Gọi `UserRepository` và Backup CLI/Script. |
| **Data Access** | **Spring Data JPA Repositories & Flyway** | Ánh xạ đối tượng – quan hệ (Hibernate/JPA), cung cấp phiên giao dịch ACID (`@Transactional`), chạy khóa bi quan `SELECT ... FOR UPDATE` (`PESSIMISTIC_WRITE`) và quản lý script Migration bằng Flyway. | Giao tiếp trực tiếp với PostgreSQL RDBMS. |

---

### 2.2. Development View (Khung nhìn Phát triển)

Khung nhìn Phát triển áp dụng mô hình **Polyrepo (2 Repository Git độc lập)**: tách biệt hoàn toàn vòng đời mã nguồn, build và phát hành giữa **Frontend (`small-shop-pos-frontend`)** và **Backend (`small-shop-pos-backend`)**, nhằm tuân thủ triệt để nguyên tắc **Giao diện – Nghiệp vụ – Dữ liệu** và sẵn sàng mở rộng đa client (Web POS, Mobile App) về sau.

![Sơ đồ Khung nhìn Phát triển](./diagrams/02_development_view.png)

#### Quy tắc tổ chức và ràng buộc mã nguồn:
1. **Tách biệt hoàn toàn thành 2 Repository độc lập (Polyrepo):**
   - `small-shop-pos-backend`: Chứa mã nguồn Java 21 / Spring Boot 3 (`pom.xml`), Flyway SQL Migrations, cấu hình `deploy/` (`docker-compose.yml`, `backup.sh`) và hồ sơ tài liệu kiến trúc (`docs/`).
   - `small-shop-pos-frontend`: Chứa ứng dụng SPA React 19 + TypeScript + Vite (`package.json`), cấu hình `Dockerfile` và `nginx.conf` để phục vụ static bundle và proxy `/api`.
   - Hai repository giao tiếp chặt chẽ qua **hợp đồng REST API (DTO/OpenAPI)** và cấu hình **CORS** tại Spring Security (`localhost:5173` lúc phát triển, domain thực tế khi triển khai).
   - *Đánh đổi với `NFR-05` (Triển khai đơn giản):* Dù tách 2 repo ở góc độ phát triển (Development View), khi đóng gói vận hành thực tế (Deployment View) hệ thống vẫn gom chung vào 1 Docker Compose stack trên 01 máy chủ/VPS duy nhất (`<= 30 phút` nâng cấp).
2. **Cấu trúc chuẩn trong mỗi mô-đun Backend (`src/main/java/com/shoppos/modules/<module_name>/`):**
   - `controller/`: Lớp `@RestController` định tuyến API, kiểm tra quyền `@PreAuthorize` và `@Valid` DTO.
   - `service/`: Lớp `@Service` chứa toàn bộ luật nghiệp vụ (Business Rules) và biên ranh giới `@Transactional`.
   - `repository/`: Giao diện Spring Data JPA (`JpaRepository`) kèm `@Lock(LockModeType.PESSIMISTIC_WRITE)` cho các truy vấn khóa dòng.
   - `dto/` & `entity/`: Định nghĩa đối tượng truyền tải (Request/Response DTO) và thực thể `@Entity`.
3. **Quy tắc phụ thuộc một chiều (Dependency Rule):**
   - `Frontend Repo (React SPA)` → `REST + CORS` → `Controller (Spring Web)` → `Business Service (@Service)` → `Repository (JPA)` → `PostgreSQL`.
   - Cấm tuyệt đối tầng Giao diện truy cập thẳng tầng Dữ liệu; cấm mô-đun này truy vấn trực tiếp bảng CSDL thuộc quyền sở hữu của mô-đun khác (ví dụ `OrderService` muốn trừ kho bắt buộc phải gọi phương thức công khai `inventoryService.reserveStock(items)` trong cùng Transaction).

---

### 2.3. Process View (Khung nhìn Tiến trình / Runtime)

Khung nhìn Tiến trình mô tả hoạt động thực thi lúc chạy (runtime), cách xử lý song song các kết nối từ 5–10 nhân viên, cơ chế xếp hàng khóa dữ liệu và các tiến trình nền tự động.

![Sơ đồ Khung nhìn Tiến trình](./diagrams/03_process_view.png)

#### Mô tả các luồng xử lý Runtime:
1. **Luồng đồng bộ thời gian thực (Synchronous Request–Response):**
   - Yêu cầu từ các quầy thu ngân và máy kho đi qua **Nginx Reverse Proxy** (chấm dứt HTTPS, nén Gzip, thiết lập timeout bảo vệ) vào tiến trình **Backend JVM Process (Spring Boot 3)**.
   - Backend sử dụng **HikariCP Connection Pool** (duy trì 20–30 kết nối sẵn) để tái sử dụng kết nối PostgreSQL, tránh độ trễ khởi tạo TCP/handshake mỗi lần quét hàng hoặc tạo đơn (`< 2 giây`).
   - Khi nhiều yêu cầu ghi cùng tác động vào một mã sản phẩm, **PostgreSQL Row-Level Lock Manager** tự động tuần tự hóa tại dòng dữ liệu đó trong vài mili-giây (`lock_timeout = 3000ms`), đảm bảo tính nhất quán tuyệt đối.
2. **Luồng xử lý bất đồng bộ & Tiến trình nền (Background Jobs):**
   - **Auto-Backup Scheduler (Cron):** Chạy tự động hằng ngày vào khung giờ đóng cửa (ví dụ `23:30`) để xuất bản sao lưu `pg_dump`, nén `.sql.gz`, tạo mã kiểm tra `SHA-256` và đẩy ra thiết bị lưu trữ ngoài/Cloud (`NFR-03`).
   - **Audit & Error Logging Worker:** Ghi nhật ký chi tiết thao tác hủy hóa đơn, điều chỉnh kho và lỗi hệ thống ra tệp log xoay vòng (Logback Rotating Log) mà không làm nghẽn luồng thanh toán chính.
   - **Health Check & Auto-Recovery:** Endpoint `/actuator/health` (Spring Boot Actuator) được Docker kiểm tra mỗi 30 giây; nếu tiến trình Backend gặp sự cố ngoài ý muốn, cơ chế `restart: always` tự khởi động lại trong `<= 60 giây` (`NFR-04`).

---

### 2.4. Physical / Deployment View (Khung nhìn Triển khai / Vật lý)

Khung nhìn Triển khai thể hiện hạ tầng phần cứng, mạng và phân bố các thành phần phần mềm trên môi trường thực tế tại cửa hàng nhỏ.

![Sơ đồ Khung nhìn Triển khai](./diagrams/04_deployment_view.png)

#### Mô tả môi trường triển khai và phương án dự phòng:
- **Nút máy trạm tại cửa hàng (Client Terminals):**
  - Các máy tính quầy thu ngân (Windows 10/11) chạy trình duyệt Web (Chrome/Edge), kết nối trực tiếp **máy quét mã vạch USB/HID** (nhập liệu dạng bàn phím tự động kèm phím `Enter`) và **máy in hóa đơn nhiệt 58mm/80mm** (in trực tiếp qua trình duyệt bằng CSS `@media print` hoặc Local Print Bridge).
  - Máy tính nhân viên kho và chủ cửa hàng truy cập cùng địa chỉ nội bộ (LAN) hoặc tên miền HTTPS (nếu thuê VPS).
- **Nút máy chủ duy nhất (Single Server / VPS Node):**
  - Chỉ yêu cầu **01 máy chủ tại cửa hàng hoặc 01 VPS cấu hình phổ thông** (`2 vCPU, 4 GB RAM, 40 GB SSD`), cài sẵn **Docker & Docker Compose** gồm 3 container chính: `nginx-proxy`, `shop-pos-backend` và `postgres-16` (kèm volume dữ liệu bền vững và cổng `5432` khóa kín nội bộ).
  - **Nâng cấp phiên bản (`<= 30 phút`):** Chỉ cần chạy script sao lưu nhanh, tải image phiên bản mới, chạy `docker compose up -d` kèm migration tự động (tổng thời gian gián đoạn thực tế chỉ khoảng `5–10 phút`).
- **Phương án sao lưu ngoài & Phục hồi sự cố (`RTO <= 4 giờ`, `RPO <= 24 giờ`):**
  - Bản sao lưu từ `Backup Agent` được đồng bộ ra **Cloud Storage hoặc Ổ cứng/NAS tách rời** khỏi máy chủ chính, lưu xoay vòng 30 ngày.
  - Khi máy chủ chính hỏng phần cứng hoàn toàn, kỹ thuật viên/người hỗ trợ chỉ cần chuẩn bị máy thay thế, cài Docker, kéo gói `deploy/` và chạy lệnh `restore.sh` từ file `.sql.gz` gần nhất — tổng thời gian phục hồi đạt mức `1,5 – 2,5 giờ` (đạt yêu cầu `<= 4 giờ`).

---

### 2.5. Scenario View (Khung nhìn Kịch bản)

Khung nhìn Kịch bản gắn kết 4 khung nhìn trên với các tình huống sử dụng thực tế của 3 nhóm người dùng cốt lõi (*Nhân viên bán hàng, Nhân viên kho, Chủ cửa hàng*).

![Sơ đồ Khung nhìn Kịch bản](./diagrams/05_scenario_view.png)

1. **SC-01 – Bán hàng tại quầy & Đồng bộ trừ tồn kho:** Nhân viên bán hàng quét mã vạch sản phẩm → kiểm tra giá/tồn → nhấn Thanh toán → Backend khóa dòng sản phẩm, trừ kho, lưu hóa đơn trong 1 giao dịch ACID (`< 2s`) → Trình duyệt hiển thị và kích hoạt in hóa đơn nhiệt.
2. **SC-02 – Hủy hóa đơn & Hoàn trả tồn kho:** Chủ cửa hàng chọn hóa đơn cần hủy → xác thực quyền `OWNER` → nhập lý do hủy → Backend cập nhật trạng thái `CANCELLED`, cộng hoàn số lượng tồn kho, ghi sổ cái `inventory_transactions` và `audit_logs`.
3. **SC-03 – Nhập hàng & Kiểm kê điều chỉnh tồn kho:** Nhân viên kho tạo phiếu nhập hoặc phiếu điều chỉnh → Backend khóa dòng sản phẩm tương ứng (tránh xung đột với quầy đang bán) → cập nhật `stock_qty` và ghi nhận lý do biến động.
4. **SC-04 – Quản lý khách hàng, Báo cáo & Sao lưu phục hồi:** Nhân viên bán hàng lưu/tra cứu khách hàng theo SĐT; Chủ cửa hàng xem biểu đồ doanh thu ngày/tháng và danh sách mặt hàng dưới ngưỡng tồn tối thiểu; Hệ thống tự động sao lưu hằng ngày và sẵn sàng phục hồi `<= 4 giờ`.

---

## PHẦN 3. ĐỀ XUẤT GIẢI PHÁP CÔNG NGHỆ DỰ KIẾN (TECHNOLOGY STACK)

Các công nghệ được lựa chọn theo nguyên tắc: **miễn phí bản quyền / mã nguồn mở, chi phí vận hành thấp, phổ biến dễ tuyển người bảo trì, hỗ trợ tốt định hướng tách 3 tầng và xử lý đồng thời ACID**.

| Hạng mục kỹ thuật | Công nghệ đề xuất | Lý do lựa chọn & Sự phù hợp với NFRs / Ràng buộc |
| :--- | :--- | :--- |
| **Giao diện (Frontend)** | **React 18 + TypeScript + Vite + TailwindCSS** | - Chạy dạng Web SPA trên mọi trình duyệt Windows/Linux tại quầy mà không cần cài đặt phức tạp từng máy.<br>- Tách biệt hoàn toàn khỏi Backend qua REST API; hỗ trợ phím tắt POS (`F2` tìm hàng, `F9` thanh toán) giúp thao tác nhanh (`NFR-09`). |
| **Backend & API** | **Java 21 LTS + Spring Boot 3.x (Spring Web, Validation, Actuator)** | - Hệ sinh thái Java/Spring rất phổ biến, ổn định lâu dài, dễ tuyển/bàn giao bảo trì.<br>- Cấu trúc chuẩn **Controller – Service – Repository** ép buộc tách biệt Giao diện, Nghiệp vụ và Dữ liệu (`NFR-07`).<br>- Đóng gói thành 1 tệp `.jar` / container chạy gọn trên VPS 4 GB RAM (`NFR-05`). |
| **Truy cập dữ liệu & Migration** | **Spring Data JPA (Hibernate) + HikariCP + Flyway** | - Hỗ trợ sẵn `@Transactional` và `@Lock(LockModeType.PESSIMISTIC_WRITE)` ánh xạ trực tiếp sang `SELECT ... FOR UPDATE` cực kỳ tường minh.<br>- **Flyway** quản lý phiên bản script SQL migration tự động khi nâng cấp (`<= 30 phút`). |
| **Cơ sở dữ liệu (Database)** | **PostgreSQL 16** | - Mã nguồn mở miễn phí 100%, không giới hạn dung lượng như bản Express thương mại.<br>- Chuẩn **ACID** mạnh mẽ, hỗ trợ khóa cấp dòng (*Row-level Lock*), `lock_timeout` và ràng buộc vật lý `CHECK (stock_qty >= 0)` đảm bảo `0%` tồn kho âm (`NFR-02`).<br>- Truy vấn B-Tree Index trên `5.000` SP và `100.000–300.000` hóa đơn đạt `< 50 ms` (`NFR-01`, `NFR-06`). |
| **Xác thực & Phân quyền** | **Spring Security 6 + JWT (Access + HttpOnly Refresh Token) + BCrypt** | - Mã hóa mật khẩu một chiều an toàn; kiểm soát chặt 3 vai trò `OWNER`, `CASHIER`, `WAREHOUSE` tại mỗi endpoint bằng `@PreAuthorize` (`NFR-08`). |
| **Tích hợp Thiết bị Quầy** | **USB/HID Keyboard Wedge** (Quét mã vạch) & **CSS `@media print` / QZ Tray** (In hóa đơn 58/80mm) | - Tận dụng phần cứng phổ thông mà không phụ thuộc SDK đắt tiền của từng hãng máy quét/máy in (`Ràng buộc thiết bị`). |
| **Logging & Monitoring** | **SLF4J + Logback (Rotating Logs) + Bảng `audit_logs` + Spring Actuator (`/actuator/health`)** | - Lưu vết mọi thao tác hủy đơn, nhập/điều chỉnh kho trong DB (`NFR-08`); log xoay vòng theo ngày giúp người hỗ trợ dễ tra cứu khi có lỗi. |
| **Triển khai & Sao lưu** | **Docker + Docker Compose + Nginx + Cron `pg_dump` + rclone** | - Đóng gói toàn hệ thống bằng 1 tệp `docker-compose.yml`, cài đặt/nâng cấp nhanh chóng (`<= 30 phút`).<br>- Tự động sao lưu mỗi ngày và đồng bộ ra Cloud/ổ ngoài phục hồi `<= 4 giờ` (`NFR-03`). |

---

## PHẦN 4. LUỒNG THIẾT KẾ XỬ LÝ BÀI TOÁN TRANH CHẤP ĐỒNG THỜI (ĐỒNG BỘ TỒN KHO)

### 4.1. Phân tích gốc rễ vấn đề tranh chấp (Race Condition)
Trong giờ cao điểm, nếu hệ thống thực hiện kiểm tra tồn kho theo kiểu rời rạc (*Check-Then-Act*): đọc `stock_qty` trước (`SELECT stock_qty`) rồi mới tính toán và cập nhật (`UPDATE stock_qty = ...`) ở hai câu lệnh tách biệt không khóa dòng, thì khi Quầy A (mua 3) và Quầy B (mua 2) cùng nhấn thanh toán lúc kho đang còn `4` sản phẩm X:
- Cả hai luồng đều đọc được `stock_qty = 4`.
- Cả hai luồng đều thấy điều kiện `4 >= qty` là đúng và đồng thời ghi đè hoặc trừ kho → dẫn đến **bán vượt quá tồn kho (âm kho `-1`)** hoặc **mất cập nhật (Lost Update)**.

### 4.2. So sánh kỹ thuật kiểm soát đồng thời & Chiến lược phòng thủ 3 lớp

| Kỹ thuật | Cơ chế hoạt động | Đánh giá trong bối cảnh cửa hàng nhỏ |
| :--- | :--- | :--- |
| **1. Pessimistic Locking (`SELECT ... FOR UPDATE`) *(Được chọn)*** | Khóa độc quyền dòng sản phẩm đang giao dịch trong Database Transaction cho tới khi `COMMIT` hoặc `ROLLBACK`. Các giao dịch sau cùng sản phẩm tự động xếp hàng chờ vài mili-giây rồi đọc giá trị mới nhất. | **Phù hợp nhất:** Giờ cao điểm nhiều quầy hay bán trùng mặt hàng bán chạy; khóa bi quan không làm thất bại oan do xung đột phiên bản như Optimistic Lock, không cần code retry phức tạp, thời gian giữ khóa chỉ `10–30ms` (`<< 2s`). |
| **2. Optimistic Locking (Cột `version`)** | Không khóa khi đọc; khi `UPDATE` kiểm tra `WHERE id = ? AND version = ?`. Nếu thất bại thì ứng dụng phải tự retry nhiều lần. | Thích hợp khi ít xung đột ghi; nếu nhiều quầy cùng bán 1 mặt hàng hot sẽ phát sinh nhiều lần retry/lỗi trùng phiên bản. |
| **3. Distributed Lock (Redis)** | Dùng khóa phân tán ngoài CSDL. | Dư thừa hạ tầng cho hệ thống chạy 1 CSDL PostgreSQL duy nhất; tăng điểm lỗi và chi phí vận hành. |

**Chiến lược Phòng thủ nhiều lớp (Defense in Depth) được thiết kế cho hệ thống:**
1. **Lớp 1 – ACID Transaction + Pessimistic Row Lock có sắp xếp thứ tự:** Tất cả 4 nghiệp vụ làm thay đổi tồn kho (**Tạo đơn, Hủy đơn, Nhập hàng, Điều chỉnh kho**) đều phải đi qua `InventoryService`, chạy trong `BEGIN ... COMMIT` với `SELECT id, stock_qty FROM products WHERE id IN (...) ORDER BY id ASC FOR UPDATE`. Việc **sắp xếp `product_id ASC`** trước khi khóa triệt tiêu hoàn toàn nguy cơ **Deadlock chéo** khi 2 quầy bán nhiều mặt hàng giống nhau theo thứ tự quét khác nhau.
2. **Lớp 2 – Chốt chặn vật lý tại tầng CSDL:** Thiết lập ràng buộc `CHECK (stock_qty >= 0)` trực tiếp trên bảng `products` của PostgreSQL để ngăn tuyệt đối mọi khả năng âm kho.
3. **Lớp 3 – Sổ cái biến động kho (`inventory_transactions`):** Mỗi lần `stock_qty` thay đổi đều chèn 1 bản ghi bất biến ghi rõ loại giao dịch (`SALE_OUT`, `CANCEL_IN`, `IMPORT_IN`, `ADJUST`), số lượng thay đổi, tồn trước/sau và mã chứng từ tham chiếu trong cùng Transaction.

---

### 4.3. Sơ đồ tuần tự chi tiết xử lý tranh chấp đồng thời (Sequence Diagram)

Sơ đồ dưới đây mô tả chi tiết tương tác giữa **Quầy A (Thu ngân A)**, **Quầy B (Thu ngân B)**, **OrderController (API)**, **OrderService**, **InventoryService** và **PostgreSQL DB** trong kịch bản thực tế `QAS-02` (Tồn kho sản phẩm `X = 4`; Quầy A đặt `3`, Quầy B đặt `2` cùng một thời điểm):

![Sơ đồ tuần tự xử lý tranh chấp đồng thời tồn kho](./diagrams/06_concurrency_sequence.png)

#### Diễn giải từng bước luồng xử lý trên sơ đồ tuần tự:
1. **Bước 1–4 (Khởi tạo giao dịch Luồng A):** Thu ngân A bấm thanh toán `3` sản phẩm X (`POST /api/orders`). `OrderController` (`@RestController`) xác thực JWT/quyền `CASHIER` qua Spring Security, chuyển vào `OrderService.createOrder()`. Service đánh dấu `@Transactional(rollbackFor = Exception.class)` mở Transaction (`BEGIN`, thiết lập `SET LOCAL lock_timeout = '3000ms'`) và gọi `InventoryService.reserveStock(sortedItems)`.
2. **Bước 5–9 (Chiếm khóa & Trừ kho an toàn):** `InventoryService` gọi `ProductRepository.findAllByIdInOrderByIdAscForUpdate(...)` với `@Lock(LockModeType.PESSIMISTIC_WRITE)` sinh câu lệnh `SELECT stock_qty FROM products WHERE id = X FOR UPDATE`. Vì Luồng A tới trước vài mili-giây, PostgreSQL cấp **Row-level Lock** trên dòng sản phẩm X và trả về `stock_qty = 4`. Kiểm tra `4 >= 3` hợp lệ → cập nhật `stock_qty = 4 - 3 = 1` và chèn bản ghi `OUT (-3)` vào `inventory_transactions`.
3. **Bước 10–12 (Hoàn tất Luồng A):** `OrderService` lưu bản ghi vào `orders` và `order_items`, sau đó thực hiện **`COMMIT`**. Ngay khi `COMMIT`, khóa dòng X được giải phóng; hệ thống trả `HTTP 201 Created` về Quầy A để in hóa đơn (tổng thời gian `< 2 giây`).
4. **Bước 13–17 (Luồng B gửi đồng thời & Xếp hàng chờ khóa):** Gần như cùng lúc với Luồng A, Thu ngân B bấm thanh toán `2` sản phẩm X. Luồng B cũng mở Transaction và chạy `SELECT ... FOR UPDATE` trên dòng X. Lúc này dòng X đang bị Luồng A giữ khóa nên PostgreSQL đặt Luồng B ở trạng thái **chờ khóa (Lock Wait)** — hoàn toàn không đọc dữ liệu bẩn (Dirty Read).
5. **Bước 18–22 (Đọc tồn mới nhất & Từ chối an toàn):** Ngay sau khi Luồng A `COMMIT`, Luồng B lập tức nhận được khóa và đọc được **giá trị mới nhất `stock_qty = 1`**. `InventoryService` kiểm tra `1 < 2` (không đủ tồn) → ném ngoại lệ `InsufficientStockError(avail = 1)` → `OrderService` thực hiện **`ROLLBACK`** (giải phóng khóa, không tạo hóa đơn rác, không trừ âm kho) → `OrderController` trả **`HTTP 409 Conflict`** kèm thông báo *"Sản phẩm X chỉ còn 1 trong kho"* để giao diện Quầy B hiển thị kịp thời cho thu ngân xử lý với khách.

---

### 4.4. Xử lý đồng bộ cho các nghiệp vụ kho liên quan & Phòng ngừa sự cố khóa

- **Hủy hóa đơn (`CANCEL_IN`):** Mở Transaction → khóa dòng hóa đơn (`orders ... FOR UPDATE`) kiểm tra trạng thái chưa bị hủy trước đó (tránh 2 người bấm hủy cùng lúc hoàn kho 2 lần) → khóa các `product_id` theo thứ tự tăng dần → cộng hoàn `stock_qty` → ghi `inventory_transactions` và `audit_logs` → `COMMIT`.
- **Nhập hàng (`IMPORT_IN`) & Điều chỉnh kiểm kê (`ADJUST`):** Thực hiện theo đúng chuẩn khóa dòng `ORDER BY product_id ASC FOR UPDATE` trong Transaction. Ví dụ khi Luồng A đang trừ 3 sản phẩm và Luồng Nhập kho cộng 20 sản phẩm cùng lúc, kết quả cuối cùng luôn chính xác bằng `4 - 3 + 20 = 21`, tuyệt đối không bị mất phép cộng/trừ.
- **Giới hạn thời gian chờ (`lock_timeout = 3000ms` & `statement_timeout = 5000ms`):** Bảo đảm nếu có sự cố bất thường giữ kết nối quá lâu, PostgreSQL tự ngắt và rollback nhanh chóng, không làm treo hàng loạt máy quầy thu ngân vượt ngưỡng `2 giây` của hệ thống.

---

## PHẦN 5. TÀI LIỆU THAM KHẢO

1. Philippe Kruchten (1995), *Architectural Blueprints — The "4+1" View Model of Software Architecture*, IEEE Software, 12(6), pp. 42–50.
2. Len Bass, Paul Clements, Rick Kazman (2021), *Software Architecture in Practice (4th Edition)*, Addison-Wesley Professional.
3. Martin Kleppmann (2017), *Designing Data-Intensive Applications*, O'Reilly Media. *(Tham khảo Chương 7: Transactions, Row-level Locking & Prevention of Lost Updates).*
4. Mark Richards, Neal Ford (2020), *Fundamentals of Software Architecture*, O'Reilly Media. *(Tham khảo Modular Monolith, Layered Architecture & Trade-off Analysis).*
5. PostgreSQL 16 Official Documentation — *Chapter 13. Concurrency Control (Row-Level Locks & Deadlock Prevention)*.
6. Báo cáo Bài kiểm tra số 1 của đề tài: [Bai_Kiem_Tra_So_1.md](./Bai_Kiem_Tra_So_1.md).
