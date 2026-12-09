# BÁO CÁO BÀI KIỂM TRA SỐ 1
## ĐẶC TẢ YÊU CẦU PHI CHỨC NĂNG (NFRs), KỊCH BẢN CHẤT LƯỢNG (QAS) VÀ RÀNG BUỘC HỆ THỐNG

- **Tên đề tài:** Hệ thống quản lý bán hàng cho cửa hàng nhỏ
- **Học phần:** Kiến trúc và Thiết kế phần mềm
- **Hạng mục giao nộp:** Bài kiểm tra số 1 (Bài kiểm tra kỹ năng 1 / Bài kiểm tra thường xuyên 1)
- **Định hướng kiến trúc cốt lõi:** Tách biệt Giao diện – Nghiệp vụ – Dữ liệu; giải quyết bài toán đồng bộ tồn kho khi nhiều nhân viên tạo đơn đồng thời.

---

## PHẦN 1. TỔNG QUAN ĐỀ TÀI, BỐI CẢNH VÀ PHẠM VI HỆ THỐNG

### 1.1. Tên hệ thống và Bối cảnh xây dựng
- **Tên hệ thống:** Hệ thống quản lý bán hàng cho cửa hàng nhỏ (*Small Shop Point-of-Sale & Inventory Management System*).
- **Bối cảnh xây dựng:** Các cửa hàng bán lẻ quy mô nhỏ hiện nay thường vận hành với đội ngũ từ 5 đến 10 nhân viên, quản lý vài nghìn mặt hàng và lượng lớn giao dịch bán hàng mỗi ngày. Việc quản lý bằng sổ sách hoặc bảng tính rời rạc dễ gây sai lệch số lượng tồn kho, chậm trễ khi thanh toán trong giờ cao điểm và khó kiểm soát doanh thu. Trong khi đó, các giải pháp phần mềm doanh nghiệp lớn lại có chi phí cao và đòi hỏi nhân sự vận hành kỹ thuật chuyên trách. Vì vậy, cửa hàng cần một hệ thống quản lý bán hàng nội bộ gọn nhẹ, chi phí thấp, dễ cài đặt, dễ sao lưu và đảm bảo dữ liệu tồn kho luôn nhất quán.

### 1.2. Mục tiêu nghiệp vụ và Bài toán trọng tâm
- **Mục tiêu nghiệp vụ:**
  1. Hỗ trợ bán hàng nhanh chóng, chính xác tại quầy thông qua máy quét mã vạch và máy in hóa đơn.
  2. Quản lý tập trung danh mục sản phẩm, thông tin khách hàng, hóa đơn bán hàng và biến động tồn kho.
  3. Cung cấp báo cáo doanh thu và tình trạng tồn kho cơ bản giúp chủ cửa hàng ra quyết định nhập hàng kịp thời.
  4. Đảm bảo hệ thống vận hành ổn định, chi phí đầu tư/thuê hạ tầng thấp và có thể tự sao lưu, phục hồi dễ dàng mà không cần đội ngũ IT chuyên trách.
- **Định hướng kiến trúc & Bài toán trọng tâm cần giải quyết:**
  - Hệ thống được định hướng thiết kế **tách biệt rõ 3 tầng: Giao diện (Presentation) – Nghiệp vụ (Business Logic) – Dữ liệu (Data Access/Database)** nhằm dễ bảo trì, nâng cấp từng phần mà không làm xáo trộn toàn hệ thống.
  - **Bài toán trọng tâm:** *Đồng bộ tồn kho khi nhân viên tạo đơn*. Vào các khung giờ đông khách, nhiều nhân viên bán hàng có thể lập hóa đơn cùng một thời điểm, đồng thời nhân viên kho cũng có thể thực hiện nhập hàng mới hoặc điều chỉnh số lượng tồn kho. Hệ thống phải xử lý đồng thời (concurrency control) để cập nhật tồn kho nhất quán và tuyệt đối không xảy ra tình trạng bán vượt quá số lượng thực tế (tồn kho âm).

### 1.3. Phạm vi chức năng chính
- **Trong phạm vi (In-scope):**
  - Bán hàng tại quầy (POS): quét mã vạch, thêm sản phẩm vào giỏ, tính tiền, lưu hóa đơn, in hóa đơn, hủy đơn.
  - Quản lý sản phẩm và danh mục sản phẩm (giá bán, đơn vị tính, mã vạch, ngưỡng tồn tối thiểu).
  - Quản lý tồn kho: trừ kho tự động khi bán hàng, hoàn kho khi hủy đơn, nhập kho, kiểm kê và điều chỉnh tồn kho.
  - Quản lý khách hàng: lưu thông tin cơ bản, tra cứu khách hàng và lịch sử mua hàng.
  - Báo cáo cơ bản: doanh thu theo ngày/tháng, sản phẩm bán chạy, báo cáo nhập–xuất–tồn.
  - Quản trị nội bộ: phân quyền cơ bản (Chủ cửa hàng, Nhân viên bán hàng, Nhân viên kho) và sao lưu/phục hồi dữ liệu.
- **Ngoài phạm vi (Out-of-scope):**
  - Không triển khai sàn thương mại điện tử công cộng (e-commerce B2C), không quản lý chuỗi nhiều chi nhánh phân tán toàn quốc, không tích hợp hệ thống kế toán thuế phức tạp hoặc cổng thanh toán đa quốc gia trong giai đoạn hiện tại.

---

## PHẦN 2. CÁC BÊN LIÊN QUAN (STAKEHOLDERS) VÀ NHÓM NGƯỜI DÙNG

| STT | Nhóm người dùng / Stakeholder | Vai trò | Tần suất tương tác | Mối quan tâm chính đối với hệ thống |
| :-: | :--- | :--- | :--- | :--- |
| 1 | **Nhân viên bán hàng** (Thu ngân / Tại quầy) | Người dùng trực tiếp | Liên tục hàng ngày (đặc biệt giờ cao điểm) | - Giao diện bán hàng trực quan, thao tác nhanh bằng máy quét mã vạch.<br>- Thời gian tạo hóa đơn và in bill < 2 giây.<br>- Cảnh báo ngay nếu sản phẩm hết hàng khi nhiều quầy cùng bán.<br>- Ít bước thao tác, dễ học với nhân viên mới. |
| 2 | **Nhân viên kho** | Người dùng trực tiếp | Hàng ngày / định kỳ nhập – kiểm kê | - Nhập hàng, kiểm kê và điều chỉnh tồn kho chính xác.<br>- Số liệu tồn kho khớp với thực tế, không bị sai lệch khi nhân viên bán hàng đang xuất đơn song song.<br>- Theo dõi mặt hàng sắp hết để đề xuất nhập. |
| 3 | **Chủ cửa hàng / Quản lý** | Người dùng trực tiếp & Chủ đầu tư | Hàng ngày / theo tuần, tháng | - Chi phí đầu tư, triển khai và duy trì thấp.<br>- Số liệu doanh thu, hóa đơn, tồn kho minh bạch, chống thất thoát/gian lận (giới hạn quyền sửa/hủy hóa đơn, điều chỉnh kho).<br>- Hệ thống ổn định, tự động sao lưu hằng ngày và khôi phục nhanh khi máy hỏng.<br>- Cập nhật phần mềm không làm gián đoạn bán hàng lâu. |
| 4 | **Khách hàng mua lẻ** | Stakeholder gián tiếp | Tại quầy thanh toán | - Thời gian chờ thanh toán và nhận hóa đơn nhanh.<br>- Thông tin hóa đơn chính xác (tên hàng, đơn giá, số lượng, tổng tiền).<br>- Bảo mật thông tin cá nhân cơ bản (số điện thoại, lịch sử mua). |
| 5 | **Người hỗ trợ kỹ thuật / Bảo trì** (Nhân sự kiêm nhiệm hoặc bên cung cấp) | Vận hành & Bảo trì không chuyên trách | Định kỳ bảo trì / khi có sự cố | - Hệ thống đóng gói đơn giản, dễ cài đặt trên 1 máy chủ hoặc VPS phổ thông.<br>- Kiến trúc tách rõ giao diện – nghiệp vụ – dữ liệu để dễ sửa lỗi, nâng cấp trong <= 30 phút.<br>- Cơ chế sao lưu/phục hồi rõ ràng, có log để tra cứu lỗi. |
| 6 | **Thiết bị ngoại vi & Nhà cung cấp phần cứng** | Tác nhân tích hợp phần cứng | Liên tục tại quầy | - Tương thích chuẩn giao tiếp phổ thông của máy quét mã vạch (USB/HID) và máy in hóa đơn nhiệt (58mm/80mm) trên máy tính tại quầy. |

---

## PHẦN 3. ĐẶC TẢ YÊU CẦU CHỨC NĂNG CỐT LÕI (FUNCTIONAL REQUIREMENTS)

| Mã FR | Tên chức năng | Tác nhân sử dụng | Mô tả chi tiết & Quy tắc nghiệp vụ |
| :-: | :--- | :--- | :--- |
| **FR-01** | **Bán hàng tại quầy (POS) & Quản lý hóa đơn** | Nhân viên bán hàng, Chủ cửa hàng | - Tìm kiếm sản phẩm bằng tên, mã SKU hoặc quét mã vạch.<br>- Tạo hóa đơn bán hàng, tính tổng tiền, chiết khấu (nếu có), ghi nhận thanh toán và in hóa đơn.<br>- Hỗ trợ hủy hóa đơn (chỉ với quyền cho phép và phải ghi lý do).<br>- Khi tạo/hủy đơn, hệ thống phải đồng bộ cập nhật tồn kho trong cùng một giao dịch (transaction). |
| **FR-02** | **Quản lý danh mục & sản phẩm** | Chủ cửa hàng, Nhân viên kho | - Thêm, sửa, xem, tìm kiếm và ngừng kinh doanh sản phẩm (hỗ trợ gắn mã vạch, đơn vị tính, giá vốn, giá bán, danh mục).<br>- Kiểm tra tính duy nhất của mã sản phẩm / mã vạch. |
| **FR-03** | **Quản lý và đồng bộ tồn kho** | Nhân viên kho, Chủ cửa hàng, Hệ thống | - Ghi nhận phiếu nhập hàng từ nhà cung cấp (tăng tồn kho).<br>- Kiểm kê và điều chỉnh số lượng tồn kho khi có hư hỏng, thất thoát (bắt buộc lưu vết người điều chỉnh và lý do).<br>- Cơ chế kiểm tra và khóa/kiểm soát đồng thời: từ chối tạo đơn nếu số lượng tồn không đủ, tuyệt đối không để tồn kho âm. |
| **FR-04** | **Quản lý khách hàng** | Nhân viên bán hàng, Chủ cửa hàng | - Thêm mới, cập nhật, tìm kiếm khách hàng nhanh theo số điện thoại/tên tại quầy.<br>- Xem lịch sử hóa đơn đã mua của khách hàng. |
| **FR-05** | **Báo cáo doanh thu & tồn kho cơ bản** | Chủ cửa hàng | - Thống kê doanh thu, số lượng hóa đơn theo ngày, tuần, tháng.<br>- Thống kê top sản phẩm bán chạy, sản phẩm sắp hết hàng (dưới ngưỡng định mức) và lịch sử biến động tồn kho. |
| **FR-06** | **Quản lý tài khoản, phân quyền & sao lưu** | Chủ cửa hàng / Người hỗ trợ kỹ thuật | - Đăng nhập theo tài khoản và phân quyền theo 3 vai trò: Chủ cửa hàng, Nhân viên bán hàng, Nhân viên kho.<br>- Ghi nhận nhật ký thao tác nhạy cảm (hủy đơn, điều chỉnh kho).<br>- Thiết lập lịch sao lưu tự động và chức năng phục hồi dữ liệu khi cần. |

---

## PHẦN 4. ĐẶC TẢ YÊU CẦU PHI CHỨC NĂNG (NON-FUNCTIONAL REQUIREMENTS - NFRs)

### 4.1. Danh mục NFRs và Tiêu chí định lượng kiểm chứng

Các yêu cầu phi chức năng được chuẩn hóa theo các đặc tính chất lượng của tiêu chuẩn ISO/IEC 25010 và các chỉ tiêu định lượng từ bài toán thực tế của cửa hàng nhỏ:

| Mã NFR | Thuộc tính chất lượng | Mô tả yêu cầu | Tiêu chí định lượng cụ thể | Điều kiện & Phương pháp kiểm chứng |
| :-: | :--- | :--- | :--- | :--- |
| **NFR-01** | **Hiệu năng (Performance)** | Hệ thống phải phản hồi nhanh các thao tác bán hàng tại quầy, đặc biệt là bước tạo hóa đơn và cập nhật tồn kho trong giờ cao điểm. | - Tạo hóa đơn + cập nhật tồn kho: **< 2 giây** (ở mức phân vị p95).<br>- Quét mã vạch/tìm kiếm sản phẩm (trên tập 5.000 SP): **< 0,5 giây**.<br>- Hỗ trợ **5–10 nhân viên** thao tác đồng thời mượt mà. | Kiểm thử tải (Load Testing) bằng công cụ giả lập (ví dụ JMeter/k6) với 10 luồng đồng thời trên CSDL chứa sẵn 5.000 SP, 20.000 KH và 100.000 hóa đơn; đo p95 response time < 2s. |
| **NFR-02** | **Tính nhất quán & Toàn vẹn dữ liệu (Consistency & Integrity)** | Dữ liệu tồn kho phải được cập nhật chính xác và nhất quán trong mọi tình huống tạo đơn, hủy đơn, nhập hàng, điều chỉnh kho song song. | - Tỷ lệ giao dịch gây **tồn kho âm = 0%**.<br>- **100%** thao tác tạo đơn, hủy đơn, nhập hàng, điều chỉnh kho phải thực thi theo nguyên tắc ACID (thành công toàn bộ hoặc rollback toàn bộ). | Kiểm thử tranh chấp đồng thời (Concurrency Test): gửi đồng thời 10 yêu cầu mua cùng 1 sản phẩm khi tồn kho chỉ còn 3 đơn vị; xác minh đúng 3 đơn thành công, 7 đơn bị từ chối hợp lệ, tồn kho cuối = 0. |
| **NFR-03** | **Sao lưu & Khả năng phục hồi (Backup & Recoverability)** | Hệ thống phải tự động sao lưu định kỳ và cho phép khôi phục nhanh toàn bộ dữ liệu bán hàng khi máy chủ/CSDL gặp sự cố. | - Tần suất sao lưu tự động: **>= 1 lần/ngày** (Mục tiêu điểm khôi phục **RPO <= 24 giờ**).<br>- Thời gian phục hồi hoàn toàn dữ liệu & dịch vụ (**RTO <= 4 giờ**).<br>- Tỷ lệ toàn vẹn bản sao lưu khôi phục thành công = **100%**. | Diễn tập sự cố (Disaster Recovery Drill): xóa/làm hỏng dữ liệu trên môi trường thử nghiệm, thực hiện quy trình cài đặt lại và restore từ bản backup gần nhất; bấm giờ tổng thời gian <= 4 giờ và đối chiếu checksum/số lượng hóa đơn khớp 100%. |
| **NFR-04** | **Tính sẵn sàng (Availability)** | Hệ thống phải hoạt động ổn định xuyên suốt thời gian mở cửa của cửa hàng (khoảng 12–14 giờ/ngày, 7 ngày/tuần), hạn chế gián đoạn ngoài ý muốn. | - Thời gian hoạt động sẵn sàng (Uptime) trong khung giờ bán hàng đạt **>= 99,0%** (tương đương gián đoạn ngoài kế hoạch tối đa ~3–4 giờ/tháng).<br>- Tự khởi động lại dịch vụ trong **<= 60 giây** nếu tiến trình ứng dụng gặp lỗi bất ngờ. | Theo dõi nhật ký hoạt động (health check logs) trong 30 ngày vận hành thử nghiệm; kiểm thử tắt tiến trình ứng dụng đột ngột để đo thời gian tự khởi động lại. |
| **NFR-05** | **Khả năng triển khai & Nâng cấp (Deployability)** | Hệ thống đóng gói gọn nhẹ, cài đặt đơn giản trên 1 máy chủ tại cửa hàng hoặc VPS phổ thông và dễ dàng cập nhật phiên bản mới. | - Triển khai trên **01 máy chủ đơn lẻ** (hoặc 1 VPS cấu hình phổ thông <= 4 GB RAM).<br>- Thời gian dừng bán hàng để nâng cấp phiên bản mới: **<= 30 phút**.<br>- Thời gian cài đặt mới toàn bộ hệ thống bởi người có kiến thức cơ bản theo tài liệu: **<= 60 phút**. | Thực hành đóng gói và cài đặt mới theo tài liệu hướng dẫn trên máy sạch; thực hiện nâng cấp từ phiên bản v1.0 lên v1.1 có thay đổi schema CSDL và đo tổng thời gian gián đoạn <= 30 phút. |
| **NFR-06** | **Khả năng mở rộng (Scalability)** | Hệ thống đáp ứng tốt quy mô hiện tại và cho phép mở rộng lưu trữ/người dùng khi cửa hàng phát triển mà không phải viết lại kiến trúc. | - Quy mô cơ sở tối thiểu: **5–10 nhân viên**, **5.000 sản phẩm**, **20.000 khách hàng**, **100.000 hóa đơn/năm**.<br>- Mở rộng ổn định lên gấp **2–3 lần** (20 nhân viên, 15.000 SP, 300.000 hóa đơn/năm) vẫn giữ phản hồi **< 2 giây** bằng cách nâng cấp phần cứng (vertical scaling) hoặc tách máy chủ CSDL. | Kiểm thử hiệu năng trên tập dữ liệu sinh tự động gấp 3 lần quy mô gốc (300.000 hóa đơn, 15.000 SP) và 20 kết nối đồng thời, kiểm tra độ suy giảm thời gian phản hồi không vượt ngưỡng 2 giây. |
| **NFR-07** | **Khả năng bảo trì (Maintainability)** | Mã nguồn phải tuân thủ định hướng tách rõ Giao diện – Nghiệp vụ – Dữ liệu để dễ sửa lỗi và mở rộng tính năng. | - **100%** nghiệp vụ xử lý đơn hàng và tồn kho nằm ở tầng Nghiệp vụ (không viết trực tiếp truy vấn SQL trong tầng Giao diện).<br>- Thay đổi một giao diện màn hình hoặc bổ sung 1 báo cáo mới chỉ tác động trong phạm vi module tương ứng. | Kiểm tra cấu trúc mã nguồn (Static Code Review / Dependency Check): xác minh tách biệt rõ 3 tầng, không có phụ thuộc ngược từ tầng Dữ liệu/Nghiệp vụ lên tầng Giao diện. |
| **NFR-08** | **Bảo mật & Kiểm soát truy cập (Security)** | Ngăn chặn truy cập trái phép, bảo vệ thông tin khách hàng và ngăn gian lận nội bộ trong thao tác hóa đơn/tồn kho. | - **100%** người dùng phải xác thực trước khi thao tác; mật khẩu lưu dưới dạng băm an toàn (bcrypt/Argon2).<br>- **100%** thao tác hủy đơn, điều chỉnh tồn kho được phân quyền và ghi audit log (ai, lúc nào, lý do).<br>- Giao tiếp qua mạng (nếu dùng VPS) mã hóa HTTPS/TLS. | Kiểm thử phân quyền (Authorization Test): đăng nhập bằng tài khoản Nhân viên bán hàng và thử gọi chức năng điều chỉnh kho/xem báo cáo doanh thu tổng/xóa hóa đơn -> hệ thống chặn 100% (HTTP 403/Access Denied). |
| **NFR-09** | **Khả năng sử dụng & Tương thích (Usability & Compatibility)** | Giao diện POS thân thiện cho thao tác tại quầy và tương thích tốt với thiết bị bán hàng phổ thông. | - Nhân viên mới làm quen và thực hiện bán hàng thành thạo sau **<= 30 phút** hướng dẫn.<br>- Tương thích **100%** với máy quét mã vạch chuẩn USB/HID và máy in hóa đơn nhiệt khổ 58mm/80mm.<br>- Hỗ trợ hoàn tất 1 hóa đơn 5 mặt hàng bằng phím tắt/máy quét trong **<= 15 giây**. | Kiểm thử nghiệm thu người dùng (UAT) với người dùng mẫu thực hiện kịch bản bán hàng bằng máy quét mã vạch và in ra giấy qua máy in nhiệt. |

---

### 4.2. Phân loại mức độ ưu tiên NFRs và Lý do ưu tiên

Áp dụng phương pháp phân loại **MoSCoW** (Must-have / Should-have / Could-have) gắn trực tiếp với bối cảnh cửa hàng nhỏ không có đội ngũ IT chuyên trách:

| Mức độ ưu tiên | Nhóm NFRs áp dụng | Giải thích lý do ưu tiên dựa trên mục tiêu hệ thống |
| :--- | :--- | :--- |
| **Ưu tiên Cao (Must-have)** | - **NFR-02** (Nhất quán tồn kho)<br>- **NFR-01** (Hiệu năng < 2s)<br>- **NFR-03** (Sao lưu & Phục hồi <= 4h)<br>- **NFR-05** (Dễ triển khai, dừng <= 30p) | 1. **Sống còn đối với nghiệp vụ bán lẻ:** Sai lệch tồn kho hoặc tồn kho âm khi nhiều nhân viên tạo đơn cùng lúc là bài toán cốt lõi phải giải quyết triệt để; đồng thời giao dịch tại quầy chậm quá 2 giây sẽ gây ùn ứ khách vào giờ cao điểm.<br>2. **Phù hợp thực tế không có đội IT:** Cửa hàng nhỏ không có kỹ sư túc trực, nếu cài đặt phức tạp hoặc mất dữ liệu mà không tự sao lưu/khôi phục kịp trong 4 giờ thì hoạt động kinh doanh sẽ tê liệt hoàn toàn. |
| **Ưu tiên Trung bình (Should-have)** | - **NFR-04** (Tính sẵn sàng >= 99%)<br>- **NFR-07** (Bảo trì tách 3 tầng)<br>- **NFR-08** (Bảo mật & Audit log)<br>- **NFR-09** (Usability & Thiết bị) | 1. Bảo đảm tính ổn định dài hạn, tránh gian lận nội bộ (hủy đơn/sửa kho) và đảm bảo nhân viên thao tác nhanh với máy quét/máy in tại quầy.<br>2. Tách biệt Giao diện – Nghiệp vụ – Dữ liệu là định hướng kiến trúc bắt buộc để phần mềm có thể nâng cấp về sau mà không tốn nhiều chi phí viết lại. |
| **Ưu tiên Thấp hơn / Dài hạn (Could-have)** | - **NFR-06** (Khả năng mở rộng quy mô lớn gấp 2–3x) | Ở thời điểm hiện tại, cửa hàng chỉ có 5–10 nhân viên và ~100.000 hóa đơn/năm nên chưa cần kiến trúc phân tán phức tạp (tránh đội chi phí). Tuy nhiên, cần giữ thiết kế sạch để có thể mở rộng khi cửa hàng tăng trưởng trong tương lai 2–3 năm tới. |

---

## PHẦN 5. KỊCH BẢN THUỘC TÍNH CHẤT LƯỢNG (QUALITY ATTRIBUTE SCENARIOS - QAS)

Các kịch bản chất lượng được xây dựng theo **mô hình 6 thành phần chuẩn của SEI** (*Software Engineering Institute*): Nguồn kích thích, Kích thích, Môi trường, Thành phần bị tác động, Phản hồi và Thước đo phản hồi. Trong đó tập trung giải quyết bài toán cốt lõi về hiệu năng, đồng bộ đồng thời, tính sẵn sàng/phục hồi, khả năng mở rộng, triển khai và bảo mật.

### QAS-01: Hiệu năng xử lý bán hàng trong giờ cao điểm (Performance)
- **Liên kết NFR:** NFR-01 (Hiệu năng)

| Thành phần QAS | Nội dung chi tiết |
| :--- | :--- |
| **1. Nguồn kích thích** *(Source of Stimulus)* | 10 nhân viên bán hàng đang đứng quầy và 1 nhân viên kho thao tác cùng lúc. |
| **2. Kích thích** *(Stimulus)* | Thực hiện đồng thời các yêu cầu quét mã vạch tra cứu sản phẩm, tạo hóa đơn bán hàng (trung bình 5 dòng sản phẩm/hóa đơn), trừ tồn kho và xuất dữ liệu in hóa đơn. |
| **3. Môi trường** *(Environment)* | Giờ cao điểm cuối tuần; cơ sở dữ liệu đã tích lũy 5.000 sản phẩm, 20.000 khách hàng và 100.000 hóa đơn; hệ thống chạy trên 1 máy chủ/VPS cấu hình phổ thông. |
| **4. Thành phần bị tác động** *(Artifact)* | Tầng Giao diện POS, Tầng Nghiệp vụ bán hàng – kho và Hệ quản trị Cơ sở dữ liệu. |
| **5. Phản hồi** *(Response)* | Hệ thống xử lý các yêu cầu song song ổn định, hoàn tất tính toán hóa đơn, ghi nhận vào cơ sở dữ liệu, cập nhật tồn kho mới và trả kết quả để hiển thị/in hóa đơn mà không bị treo hay nghẽn kết nối. |
| **6. Thước đo phản hồi** *(Response Measure)* | - Thời gian phản hồi tạo hóa đơn và cập nhật tồn kho ở phân vị p95 **< 2 giây**.<br>- Thời gian tra cứu sản phẩm qua mã vạch **< 0,5 giây**.<br>- Tỷ lệ lỗi timeout hoặc lỗi hệ thống = **0%**. |

---

### QAS-02: Nhất quán tồn kho khi nhiều nhân viên tranh chấp cùng một sản phẩm (Consistency & Concurrency)
- **Liên kết NFR:** NFR-02 (Nhất quán tồn kho) – *Giải quyết trực tiếp bài toán trọng tâm*

| Thành phần QAS | Nội dung chi tiết |
| :--- | :--- |
| **1. Nguồn kích thích** *(Source of Stimulus)* | Hai nhân viên bán hàng (Quầy A và Quầy B) và một nhân viên kho. |
| **2. Kích thích** *(Stimulus)* | Quầy A và Quầy B nhấn thanh toán tạo đơn cho cùng một sản phẩm X (Quầy A đặt mua 3 sản phẩm, Quầy B đặt mua 2 sản phẩm) đúng thời điểm số lượng tồn của X trong kho chỉ còn **4 sản phẩm**; đồng thời ngay sau đó nhân viên kho thực hiện phiếu điều chỉnh/nhập thêm hàng cho X. |
| **3. Môi trường** *(Environment)* | Giờ đông khách, các yêu cầu đến máy chủ gần như đồng thời (chênh lệch vài mili-giây) trong trạng thái vận hành bình thường. |
| **4. Thành phần bị tác động** *(Artifact)* | Dịch vụ xử lý đơn hàng, Dịch vụ quản lý tồn kho (Tầng Nghiệp vụ) và Bảng dữ liệu Tồn kho/Chi tiết hóa đơn (Tầng Dữ liệu). |
| **5. Phản hồi** *(Response)* | Cơ chế kiểm soát giao dịch đồng thời (transaction + khóa bi quan `SELECT ... FOR UPDATE` hoặc khóa lạc quan `version`) tuần tự hóa việc cập nhật bản ghi tồn kho của sản phẩm X: yêu cầu đến trước được trừ kho thành công (tồn giảm từ 4 xuống 1 hoặc 2); yêu cầu thứ hai kiểm tra thấy tồn còn lại không đủ nên bị từ chối giao dịch, rollback hoàn toàn và trả thông báo rõ ràng số lượng tồn khả dụng về giao diện cho nhân viên bán hàng; giao dịch nhập/điều chỉnh kho chỉ thực thi trên giá trị tồn nhất quán mới nhất. |
| **6. Thước đo phản hồi** *(Response Measure)* | - **0%** trường hợp tồn kho sản phẩm X bị ghi nhận giá trị âm (< 0).<br>- **100%** tổng số lượng bán thành công + tồn kho còn lại luôn khớp với số lượng trước giao dịch (bảo toàn bất biến dữ liệu).<br>- Thời gian hoàn tất xử lý và phản hồi thông báo hết hàng cho quầy bị từ chối **< 2 giây**. |

---

### QAS-03: Tính sẵn sàng và Phục hồi dữ liệu sau sự cố máy chủ (Availability & Recoverability)
- **Liên kết NFR:** NFR-03 (Sao lưu & Phục hồi), NFR-04 (Tính sẵn sàng)

| Thành phần QAS | Nội dung chi tiết |
| :--- | :--- |
| **1. Nguồn kích thích** *(Source of Stimulus)* | Sự cố phần cứng (hỏng ổ cứng máy tính cửa hàng) hoặc lỗi hệ điều hành/CSDL ngoài ý muốn. |
| **2. Kích thích** *(Stimulus)* | Máy chủ chạy hệ thống bán hàng ngừng hoạt động hoàn toàn, dữ liệu trên máy chủ hiện tại không thể truy cập trực tiếp. |
| **3. Môi trường** *(Environment)* | Đang trong ngày làm việc bình thường của cửa hàng; hệ thống đã kích hoạt tác vụ sao lưu tự động hằng ngày (lưu ra ổ đĩa rời/đám mây). |
| **4. Thành phần bị tác động** *(Artifact)* | Máy chủ ứng dụng, Cơ sở dữ liệu và Hệ thống lưu trữ bản sao lưu (Backup Storage). |
| **5. Phản hồi** *(Response)* | Chủ cửa hàng hoặc người hỗ trợ kỹ thuật cài đặt lại gói ứng dụng lên máy tính dự phòng hoặc VPS mới theo hướng dẫn chuẩn, thực hiện khôi phục dữ liệu từ bản sao lưu tự động gần nhất và kết nối lại các thiết bị tại quầy để tiếp tục bán hàng. |
| **6. Thước đo phản hồi** *(Response Measure)* | - Thời gian khôi phục hoàn toàn hệ thống và dữ liệu bán hàng (**RTO**) **<= 4 giờ**.<br>- Lượng dữ liệu có nguy cơ mất mát tối đa (**RPO**) **<= 24 giờ** (do sao lưu tự động tối thiểu 1 lần/ngày).<br>- Dữ liệu hóa đơn, sản phẩm và tồn kho đến thời điểm sao lưu cuối cùng được khôi phục nguyên vẹn **100%**. |

---

### QAS-04: Khả năng mở rộng quy mô dữ liệu và người dùng khi cửa hàng phát triển (Scalability)
- **Liên kết NFR:** NFR-06 (Khả năng mở rộng)

| Thành phần QAS | Nội dung chi tiết |
| :--- | :--- |
| **1. Nguồn kích thích** *(Source of Stimulus)* | Sự gia tăng tự nhiên của hoạt động kinh doanh sau 2–3 năm vận hành (mở rộng thêm quầy thu ngân và đa dạng hóa mặt hàng). |
| **2. Kích thích** *(Stimulus)* | Số lượng nhân viên truy cập đồng thời tăng từ 5–10 lên **20 nhân viên**; số lượng sản phẩm tăng từ 5.000 lên **15.000 sản phẩm**; dữ liệu lịch sử hóa đơn tích lũy lên **300.000 hóa đơn/năm** (gấp 3 lần thiết kế ban đầu). |
| **3. Môi trường** *(Environment)* | Vận hành liên tục trong giờ cao điểm, có kết hợp chạy báo cáo doanh thu cuối ngày song song với bán hàng tại quầy. |
| **4. Thành phần bị tác động** *(Artifact)* | Tầng Nghiệp vụ, Cơ sở dữ liệu (chỉ mục truy vấn, cấu trúc bảng hóa đơn/tồn kho) và Hạ tầng máy chủ. |
| **5. Phản hồi** *(Response)* | Hệ thống cho phép mở rộng bằng cách nâng cấp cấu hình máy chủ (RAM/CPU) hoặc tách CSDL ra một máy chủ riêng mà không cần thay đổi mã nguồn nghiệp vụ cốt lõi; các truy vấn tìm kiếm và báo cáo vẫn tận dụng chỉ mục (index) hợp lý để không bị chậm cục bộ. |
| **6. Thước đo phản hồi** *(Response Measure)* | - Thời gian tạo hóa đơn và cập nhật tồn kho ở mức tải gấp 3 lần vẫn duy trì **< 2 giây**.<br>- Thời gian xuất báo cáo doanh thu tháng trên 300.000 hóa đơn **<= 5 giây**.<br>- Chi phí công sức sửa đổi mã nguồn để mở rộng = **0 giờ** (chỉ cấu hình hạ tầng/tối ưu tham số). |

---

### QAS-05: Khả năng triển khai và Nâng cấp phiên bản ít gián đoạn (Deployability & Maintainability)
- **Liên kết NFR:** NFR-05 (Dễ triển khai), NFR-07 (Khả năng bảo trì)

| Thành phần QAS | Nội dung chi tiết |
| :--- | :--- |
| **1. Nguồn kích thích** *(Source of Stimulus)* | Chủ cửa hàng yêu cầu cập nhật phiên bản phần mềm mới (ví dụ: bổ sung mẫu báo cáo doanh thu mới và chỉnh sửa giao diện màn hình bán hàng). |
| **2. Kích thích** *(Stimulus)* | Người hỗ trợ kỹ thuật thực hiện đóng gói, sao lưu trước nâng cấp và triển khai bản cập nhật lên máy chủ đang vận hành (có thể kèm thay đổi cấu trúc bảng CSDL). |
| **3. Môi trường** *(Environment)* | Thực hiện vào khung giờ ít khách hoặc bảo trì định kỳ trên 1 máy chủ/VPS duy nhất của cửa hàng. |
| **4. Thành phần bị tác động** *(Artifact)* | Gói triển khai ứng dụng (Giao diện, Nghiệp vụ) và Cơ sở dữ liệu sản xuất (Migration scripts). |
| **5. Phản hồi** *(Response)* | Nhờ kiến trúc tách biệt Giao diện – Nghiệp vụ – Dữ liệu, thay đổi chỉ tập trung ở module Giao diện/Báo cáo mà không làm ảnh hưởng đến module đồng bộ tồn kho. Quá trình triển khai tự động chạy backup nhanh, áp dụng migration và khởi động lại dịch vụ; nếu có lỗi thì rollback về phiên bản cũ. |
| **6. Thước đo phản hồi** *(Response Measure)* | - Tổng thời gian tạm dừng bán hàng phục vụ nâng cấp **<= 30 phút**.<br>- **100%** dữ liệu giao dịch trước khi nâng cấp được bảo toàn nguyên vẹn.<br>- Thời gian rollback (nếu bản mới lỗi) **<= 10 phút**. |

---

### QAS-06: Kiểm soát phân quyền và Tương thích thiết bị tại quầy (Security & Compatibility)
- **Liên kết NFR:** NFR-08 (Bảo mật), NFR-09 (Khả năng sử dụng & Tương thích)

| Thành phần QAS | Nội dung chi tiết |
| :--- | :--- |
| **1. Nguồn kích thích** *(Source of Stimulus)* | Nhân viên bán hàng thực hiện thao tác tại quầy thu ngân (có ý định vô tình hoặc cố ý truy cập chức năng điều chỉnh tồn kho/hủy hóa đơn đã chốt). |
| **2. Kích thích** *(Stimulus)* | Tài khoản có vai trò "Nhân viên bán hàng" gửi yêu cầu hủy hóa đơn đã thanh toán trước đó hoặc chỉnh sửa giảm số lượng tồn kho trên giao diện/API. |
| **3. Môi trường** *(Environment)* | Hệ thống đang vận hành bán hàng trực tiếp tại quầy có kết nối máy quét mã vạch và máy in hóa đơn. |
| **4. Thành phần bị tác động** *(Artifact)* | Bộ lọc xác thực & phân quyền (Auth/RBAC Middleware), Tầng Nghiệp vụ và Nhật ký kiểm toán (Audit Log). |
| **5. Phản hồi** *(Response)* | Hệ thống kiểm tra vai trò của tài khoản từ phiên đăng nhập hợp lệ, từ chối thực thi nghiệp vụ không thuộc thẩm quyền, giữ nguyên dữ liệu hóa đơn/tồn kho và ghi lại sự kiện từ chối truy cập trái phép (hoặc ghi nhận lịch sử đầy đủ nếu Chủ cửa hàng thực hiện). |
| **6. Thước đo phản hồi** *(Response Measure)* | - **100%** yêu cầu trái thẩm quyền bị chặn trước khi chạm vào dữ liệu.<br>- **100%** thao tác hủy đơn/điều chỉnh kho hợp lệ đều lưu đủ thông tin: mã người thực hiện, thời gian, giá trị trước/sau, lý do. |

---

## PHẦN 6. XÁC ĐỊNH CÁC RÀNG BUỘC HỆ THỐNG (SYSTEM & ARCHITECTURAL CONSTRAINTS)

Các ràng buộc hệ thống giới hạn không gian thiết kế và công nghệ mà kiến trúc sư phần mềm phải tuân thủ trong các giai đoạn thiết kế kiến trúc (Bài kiểm tra số 2) và xây dựng phần mềm (Bài kiểm tra số 3):

| Nhóm ràng buộc | Mô tả chi tiết ràng buộc | Tác động đến quyết định thiết kế kiến trúc |
| :--- | :--- | :--- |
| **1. Ràng buộc Kiến trúc & Công nghệ** | - Phải tuân thủ định hướng **tách rõ Giao diện – Nghiệp vụ – Dữ liệu**.<br>- Công nghệ lựa chọn phải phổ biến, có cộng đồng hỗ trợ tốt, tài liệu rõ ràng để dễ bảo trì và bàn giao. | Ưu tiên các phong cách kiến trúc đơn giản, phân tầng rõ ràng (như Layered Architecture hoặc Modular Monolith) thay vì kiến trúc phân tán phức tạp (như Microservices). |
| **2. Ràng buộc Nền tảng & Triển khai** | - Chạy được trên **một máy tính đặt tại cửa hàng** (Windows/Linux) hoặc **một dịch vụ máy chủ thuê ngoài (VPS) phổ thông**.<br>- Đóng gói gọn nhẹ, không yêu cầu cụm máy chủ (cluster) hay hạ tầng đám mây đắt đỏ. | Loại bỏ các hạ tầng nặng như Kubernetes, message broker cồng kềnh; sử dụng web app hoặc desktop/client-server gọn nhẹ kết nối 1 CSDL quan hệ (RDBMS). |
| **3. Ràng buộc Ngân sách & Chi phí** | - Cửa hàng nhỏ có **ngân sách hạn chế**, yêu cầu chi phí đầu tư ban đầu và chi phí vận hành hằng tháng thấp. | Ưu tiên sử dụng ngôn ngữ lập trình, framework và hệ quản trị CSDL mã nguồn mở hoặc miễn phí bản quyền (ví dụ: PostgreSQL/MySQL/SQL Server Express, Docker/Runtime miễn phí); tận dụng phần cứng quầy sẵn có. |
| **4. Ràng buộc Thời gian & Vận hành** | - Thời gian ngừng bán hàng khi nâng cấp hệ thống **<= 30 phút**.<br>- Thời gian phục hồi sau sự cố **<= 4 giờ**.<br>- Thời gian phản hồi tạo đơn + trừ kho **< 2 giây**. | Cần quy trình cập nhật/migration tự động, kịch bản sao lưu định kỳ >= 1 lần/ngày và cơ chế tối ưu giao dịch ngắn trong CSDL. |
| **5. Ràng buộc Dữ liệu** | - Quy mô tối thiểu: **5.000 sản phẩm, 20.000 khách hàng, 100.000 hóa đơn/năm**.<br>- Tính nhất quán tồn kho bắt buộc phải đảm bảo xuyên suốt 4 nghiệp vụ: **tạo đơn, hủy đơn, nhập hàng, điều chỉnh số lượng**; không chấp nhận tồn kho âm. | Bắt buộc sử dụng CSDL quan hệ hỗ trợ chuẩn **ACID** và cơ chế khóa giao dịch (Locking / Transaction Isolation), không sử dụng CSDL NoSQL đánh đổi tính nhất quán mạnh (eventual consistency) cho nghiệp vụ kho. |
| **6. Ràng buộc Tích hợp Thiết bị** | - Hệ thống phải tương thích với **máy quét mã vạch** (hoạt động theo chuẩn bàn phím USB/HID) và **máy in hóa đơn** (máy in nhiệt 58mm/80mm) trong quy trình bán hàng tại quầy. | Giao diện bán hàng (UI) phải hỗ trợ focus tự động vào ô quét mã vạch (nhận chuỗi ký tự + phím Enter từ máy quét) và hỗ trợ mẫu in hóa đơn khổ nhiệt (qua trình duyệt Print CSS hoặc dịch vụ in cục bộ). |
| **7. Ràng buộc Nhân lực vận hành** | - Cửa hàng nhỏ **không có đội ngũ IT/vận hành chuyên trách**. Chủ cửa hàng hoặc nhân viên bình thường sẽ sử dụng hằng ngày. | Mọi tác vụ sao lưu dữ liệu phải được lập lịch **tự động hóa hoàn toàn**; giao diện quản trị và tài liệu cài đặt/khôi phục phải đơn giản, dễ thực hiện theo từng bước. |
| **8. Ràng buộc Bảo mật & Pháp lý** | - Bảo vệ dữ liệu thông tin khách hàng (số điện thoại, lịch sử mua) theo nguyên tắc hạn chế truy cập nội bộ.<br>- Lưu trữ lịch sử hóa đơn và biến động tồn kho phục vụ đối soát nội bộ và nhu cầu kê khai kế toán/thuế cơ bản của hộ kinh doanh/cửa hàng. | Không cho phép xóa cứng (hard delete) hóa đơn đã phát hành hoặc sản phẩm đã phát sinh giao dịch; chỉ cho phép hủy đơn (cập nhật trạng thái + lưu vết) và ngừng kinh doanh sản phẩm. |

---

## PHẦN 7. TÀI LIỆU THAM KHẢO

1. Len Bass, Paul Clements, Rick Kazman (2021), *Software Architecture in Practice (4th Edition)*, Addison-Wesley Professional. *(Tham khảo phương pháp đặc tả Thuộc tính Chất lượng và Kịch bản QAS 6 thành phần).*
2. ISO/IEC 25010:2011 / ISO/IEC 25010:2023, *Systems and software engineering — Systems and software Quality Requirements and Evaluation (SQuaRE) — Product quality model*. *(Tham khảo phân loại Yêu cầu phi chức năng).*
3. ISO/IEC/IEEE 29148:2018, *Systems and software engineering — Life cycle processes — Requirements engineering*. *(Tham khảo chuẩn viết đặc tả yêu cầu chức năng, phi chức năng và ràng buộc kiểm chứng được).*
4. Tài liệu mô tả đề tài học phần: `ktra và thi.docx` – Đề tài *Hệ thống quản lý bán hàng cho cửa hàng nhỏ*.
