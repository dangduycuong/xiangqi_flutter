# BỐI CẢNH & TIẾN ĐỘ DỰ ÁN XIANGQI FLUTTER

## 1. Đang làm đến đâu
- Hoàn tất dọn sạch code AI Dart thừa (`MysteryBoardHelper`, `MysteryAiEngine`) và nâng cấp thuật toán C++ Cờ Úp (`jieqi_eval.h`, Check Extension, Null-Move Pruning, LMR, tăng depth tối đa lên 14 cho Đại sư) trên nhánh `refactor/clean-mystery-ai`.

## 2. Định làm gì tiếp
- Kiểm thử thực chiến Cờ Úp trên thiết bị Android để đánh giá sức cờ sau nâng cấp C++ Engine.
- Rà soát và tách nhỏ các file còn vượt quá 200–250 dòng theo chuẩn Single Responsibility Principle (SRP).

## 3. Nhật ký các tính năng đã hoàn thành
- Xây dựng trò chơi Cờ Tướng (tích hợp engine Pikafish 5 cấp độ) và chế độ Cờ Úp (xáo trộn 15 quân úp, luật Sĩ/Tượng đã lật đi toàn bàn cờ).
- Hỗ trợ luồng thực chiến & phân tích thế cờ: Ép nước (`isForcingAiMove`), Đổi quân đã lật (`RevealedPieceChanged`), Đi lại (`UndoRequested`), Đảo bàn cờ (`BoardFlipped`), Gợi ý (`HintRequested`).
- Sửa lỗi giữ nguyên cấp độ khó khi chuyển ván và khóa chặt luật Sĩ/Tượng chỉ xuất cung sau khi lật trong chế độ Cờ Úp (`fix/standard-advisor-movement`).
- Tích hợp Engine C++ Cờ Úp (`native/jieqi/`, `JieqiCppEngine`) hỗ trợ 5 cấp độ khó, loại bỏ hoàn toàn code AI Dart thừa và nâng cấp Check Extension + PST + King Safety (`refactor/clean-mystery-ai`).
