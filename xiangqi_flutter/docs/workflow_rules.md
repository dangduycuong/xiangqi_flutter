# QUY TẮC LÀM VIỆC & GIT BẮT BUỘC (KHÔNG ĐƯỢC XÓA HAY CẮT BỚT)

1. **Một việc duy nhất mỗi lượt (One-Step-At-A-Time):** Mỗi câu trả lời chỉ giao đúng 1 file hoặc 1 lệnh Terminal duy nhất, sau đó DỪNG LẠI đợi xác nhận xong mới chuyển sang bước tiếp theo.
2. **Chống tràn khung copy & lỗi ngắt dòng:** Mỗi lệnh Terminal tối đa 25–30 dòng, viết ngắn gọn, an toàn với zsh/bash, không dùng ký tự lạ gây gãy dòng khi copy. Nếu file dài, chia thành từng phần nhỏ rõ ràng (`cat << 'EOF' >` cho phần 1 và `cat << 'EOF' >>` cho phần tiếp theo).
3. **Không được cắt ngắn hoặc lược bỏ code (`// ... existing code`):** Khi tạo hoặc sửa file, xuất 100% nội dung đầy đủ của phần/file cần ghi, tuyệt đối không viết tắt đoạn giữa.
4. **Dừng ngay khi có lỗi & không mặc định đã copy xong:** Nếu phát sinh lỗi ở bước nào, dừng toàn bộ lộ trình để sửa dứt điểm lỗi đó trước khi đi tiếp.
5. **Luôn neo trạng thái tiến độ (Progress Anchor):** Đầu mỗi câu trả lời luôn có 1 dòng tóm tắt: `[Đang ở bước X/Y - Nhánh Git - File vừa xong -> File sắp làm]`.
6. **Quy tắc Git & Kiểm thử Local:** Luôn cập nhật `main` trước khi tách nhánh mới `feat/<tên-ngắn>`. Sau khi hoàn tất code, chỉ giao lệnh `flutter analyze` để kiểm tra tĩnh trước; **tuyệt đối không tự ý gửi lệnh `git commit` và `git push` cho đến khi người dùng test local ổn định và chủ động yêu cầu commit/push**.
7. **Clean Code, giới hạn độ dài file & tách biệt nhiệm vụ (SRP):** Mỗi file chỉ đảm nhiệm đúng 1 chức năng cụ thể và **không dài quá 200–250 dòng**; nếu vượt quá hoặc có nhiều trách nhiệm phải chủ động tách nhỏ thành helper/widget con ngay; lớp UI chỉ hiển thị giao diện và gửi Event sang BLoC, tuyệt đối không xử lý logic nghiệp vụ trong UI.
8. **Ghi file trực tiếp qua Terminal:** Mọi thao tác tạo hoặc cập nhật file code/tài liệu đều cung cấp kèm lệnh Terminal (`cat << 'EOF' > <đường_dẫn>`) để chỉ cần copy-paste một lần là xong.
9. **Quy chuẩn file `docs/ai_context.md` (Chỉ theo dõi tiến độ dự án — không nhồi quy tắc vào đây):**
   - Gồm 3 mục cố định: **Đang làm đến đâu**, **Định làm gì tiếp**, và **Nhật ký các tính năng đã hoàn thành**.
   - Sau khi hoàn thành mỗi tính năng, tự động cập nhật file này trước khi commit.
