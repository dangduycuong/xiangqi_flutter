# BỐI CẢNH & TIẾN ĐỘ DỰ ÁN XIANGQI FLUTTER

## 1. Đang làm đến đâu
- Đang ở nhánh `feat/project-docs`: chuẩn hóa hệ thống tài liệu quy tắc làm việc (`docs/workflow_rules.md`) và theo dõi tiến độ dự án (`docs/ai_context.md`).

## 2. Định làm gì tiếp
- Hoàn tất kiểm tra `flutter analyze`, commit và push nhánh `feat/project-docs`.
- Tiếp nhận kỳ phổ và tinh chỉnh độ chính xác cho AI Cờ Úp & Cờ Tướng cấp độ Kỳ vương, đồng thời rà soát tách nhỏ các file vượt quá 250 dòng theo chuẩn SRP.

## 3. Nhật ký các tính năng đã hoàn thành
- Xây dựng trò chơi Cờ Tướng (tích hợp engine Pikafish 5 cấp độ) và chế độ Cờ Úp (xáo trộn 15 quân úp, engine Isolate độc lập).
- Hỗ trợ luồng thực chiến & phân tích thế cờ: Ép nước (`isForcingAiMove`), Đổi quân đã lật (`RevealedPieceChanged`), Đi lại (`UndoRequested`), Đảo bàn cờ (`BoardFlipped`), Gợi ý (`HintRequested`).
- Sửa lỗi giữ nguyên cấp độ khó khi chuyển ván và khóa chặt luật Sĩ/Tượng chỉ xuất cung trong chế độ Cờ Úp (`fix/standard-advisor-movement`).
