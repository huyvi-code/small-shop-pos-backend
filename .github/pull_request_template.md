## Mô tả thay đổi
- Mã công việc trong `docs/TODO.md`: *(VD: T2.2 - CRUD Sản phẩm)*
- Tóm tắt ngắn gọn nội dung đã làm:

## Loại thay đổi
- [ ] `feat` (Tính năng mới)
- [ ] `fix` (Sửa lỗi)
- [ ] `refactor` (Tái cấu trúc mã nguồn - không đổi hành vi)
- [ ] `docs` (Tài liệu / Sơ đồ)
- [ ] `test` / `chore` (Kiểm thử / Cấu hình)

## Checklist bắt buộc trước khi gửi Review
- [ ] Nhánh tách đúng từ `dev` (hoặc `main` nếu là `hotfix`) và đã cập nhật code mới nhất từ nhánh gốc.
- [ ] Không sửa trái phép vào module của thành viên khác hoặc sửa đè `V1__init_schema.sql` / `V2__seed_data.sql`.
- [ ] Tuân thủ 3-Layer (`controller -> service -> repository`) và không có SQL/logic kho trong Controller.
- [ ] Đã chạy `.\mvnw.cmd compile -B` / `.\mvnw.cmd test -B` thành công ở máy cá nhân.
- [ ] Nếu có thay đổi API Endpoint hoặc DTO JSON, đã thông báo cho nhóm Frontend (`small-shop-pos-frontend`).
