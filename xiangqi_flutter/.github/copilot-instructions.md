# Quy chuẩn Kỹ thuật & Clean Code – Dự án Cờ Tướng Flutter (`xiangqi_flutter`)

Tài liệu này định nghĩa các nguyên tắc bắt buộc khi viết mới, sửa đổi hoặc tái cấu trúc (refactor) mã nguồn trong dự án.

---

## 1. Quy tắc Tách file & Ngưỡng độ dài (Single Responsibility)
* **Ngưỡng độ dài file:** Không viết hoặc giữ nguyên các file vượt quá **250–300 dòng code**. Khi gặp file lớn, chủ động đề xuất sơ đồ tách file trước khi xuất code.
* **Đơn trách nhiệm:** Mỗi file chỉ chứa **một class Widget chính** hoặc **một nhóm logic độc lập** (tách riêng các thành phần UI con, hộp thoại `Dialog`, bộ kiểm tra dữ liệu `Validator` hoặc `Helper` ra khỏi file màn hình chính).
* **Tổ chức thư mục theo tính năng (Feature-first):**
  * Đặt các file widget con vừa tách vào thư mục `widgets/` nằm ngay bên trong thư mục của màn hình đó.
  * Ví dụ chuẩn trong dự án:
    * `lib/presentation/screens/home/widgets/`
    * `lib/presentation/screens/game/widgets/`
    * `lib/presentation/screens/board_editor/widgets/`

---

## 2. Quy chuẩn Đặt tên & Xuất mã nguồn
* **Chuyển từ Private sang Public:** Khi tách widget con sang file mới, đổi tên class từ private (`_TenWidget`) sang public (`TenWidget`) và đặt tên file theo quy tắc `snake_case.dart` khớp với tên class.
* **Ghi rõ đường dẫn đầy đủ:** Luôn ghi rõ đường dẫn tính từ gốc dự án (ví dụ: `lib/presentation/screens/...`) ngay phía trên mỗi khối code để thuận tiện tạo file và copy-paste.
* **Xuất code đầy đủ:** Tuyệt đối không rút gọn code bằng dấu `...` hoặc bình luận bỏ qua; luôn xuất đầy đủ phần `import` và toàn bộ nội dung từng file.

---

## 3. Quy tắc An toàn Cú pháp, Hiển thị & Bảo mật
* **Ưu tiên Dart Record thay cho mảng số nguyên dương:** Khi khai báo cặp tọa độ hoặc vector hướng đi (như `(1, 0)`, `(1, 1)`), luôn dùng cú pháp **Dart Record `(int, int)`** với ngoặc tròn thay vì `List<int>` ngoặc vuông chứa toàn số dương cách nhau bởi dấu phẩy, nhằm tránh bị bộ lọc trình duyệt nhận diện nhầm là thẻ trích dẫn và tự động xóa mất ký tự.
* **Tách nhỏ chuỗi chứa URL hoặc tên miền:** Khi viết code có chứa URL hoặc tên miền (domain), luôn tách nhỏ chuỗi bằng phép nối chuỗi (ví dụ: `'https://' + 'generativelanguage' + '.googleapis.com'`) để tránh bị trình duyệt hoặc trình soạn thảo tự động biến thành thẻ liên kết hoặc rút gọn link khi sao chép.
* **Quản lý API Key & Môi trường:**
  * Không hardcode API Key trong mã nguồn. Luôn đọc qua `String.fromEnvironment('GEMINI_API_KEY')`.
  * Lưu biến môi trường cục bộ trong file `.env.json` (đã chặn trong `.gitignore`) và chạy ứng dụng với cờ `--dart-define-from-file=.env.json`.
