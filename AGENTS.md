# AGENTS.md — Quy tắc dành cho AI Coding Agents (`small-shop-pos-backend`)

Khi làm việc trong repository `small-shop-pos-backend`, mọi AI agent phải tuân thủ nghiêm ngặt các quy tắc dưới đây để tránh gây xung đột nhóm hoặc phá vỡ kiến trúc:

1. **Stack cố định (Không tự ý thay đổi):**
   - Java `21` (biên dịch trên JDK 21/25), Spring Boot `3.5.3`, Maven Wrapper (`.\mvnw.cmd`), PostgreSQL `16`, Flyway, Spring Data JPA, Spring Security (`jjwt 0.13.0`), Jakarta Validation.
   - **Không** tự ý thêm Lombok (tránh lỗi annotation processor trên JDK mới) trừ khi có yêu cầu rõ ràng.
2. **Kiến trúc Modular Monolith + 3-Layer:**
   - Mọi tính năng mới đặt đúng trong `src/main/java/com/shoppos/modules/<module>/{controller,service,repository,entity,dto}`.
   - Hạ tầng dùng chung đặt trong `src/main/java/com/shoppos/common/{security,exception,audit,config}`.
   - Quy tắc phụ thuộc một chiều: `controller` → `service` → `repository`. Không đặt `@Query`/SQL hay business logic trong `controller`; không gọi chéo `Repository` giữa các module khác nhau.
3. **An toàn đồng bộ tồn kho (Bài toán trọng tâm):**
   - Mọi cập nhật `products.stock_qty` phải nằm trong `@Transactional(rollbackFor = Exception.class)` với `@Lock(LockModeType.PESSIMISTIC_WRITE)` khóa theo thứ tự `id ASC` và ghi bản ghi vào `inventory_transactions`.
4. **Quy tắc Database / Flyway:**
   - Đọc `src/main/resources/db/migration/V1__init_schema.sql` để khớp đúng tên bảng, cột và kiểu dữ liệu.
   - **Tuyệt đối không sửa** `V1__init_schema.sql` và `V2__seed_data.sql`; nếu cần thay đổi schema phải tạo file mới `V3__...sql`.
5. **Phạm vi chỉnh sửa & Kiểm chứng:**
   - Chỉ sửa các tệp thuộc module/nhiệm vụ được giao; không sửa lan sang module khác hoặc xóa tài liệu trong `docs/`.
   - Luôn chạy `.\mvnw.cmd compile -B` (và `.\mvnw.cmd test -B` nếu có test) sau khi chỉnh sửa code để bảo đảm biên dịch thành công trước khi kết thúc.
