# BỐI CẢNH & TIẾN ĐỘ DỰ ÁN XIANGQI FLUTTER

## 1. Đang làm đến đâu
- Xác nhận Engine C++ Cờ Úp (`JieqiCppEngine`, `libjieqi_engine.so`) hoạt động thực chiến chuẩn xác trên Android và không còn code AI Dart thừa.
- Sửa lỗi ngược phe thắng khi đổi quân đã lật tạo thế chiếu bí trong `_onRevealedPieceChanged` (`lib/presentation/bloc/game_bloc.dart`) trên nhánh `fix/revealed-piece-checkmate-winner`.

## 2. Định làm gì tiếp
- Rà soát và tách nhỏ các file còn vượt quá 200–250 dòng theo chuẩn Single Responsibility Principle (SRP).
- Phát triển các tính năng mở rộng tiếp theo cho Cờ Tướng & Cờ Úp.

## 3. Nhật ký các tính năng đã hoàn thành
- Xây dựng trò chơi Cờ Tướng (tích hợp engine Pikafish 5 cấp độ) và chế độ Cờ Úp (xáo trộn 15 quân úp, luật Sĩ/Tượng đã lật đi toàn bàn cờ).
- Hỗ trợ luồng thực chiến & phân tích thế cờ: Ép nước (`isForcingAiMove`), Đổi quân đã lật (`RevealedPieceChanged`), Đi lại (`UndoRequested`), Đảo bàn cờ (`BoardFlipped`), Gợi ý (`HintRequested`).
- Sửa lỗi giữ nguyên cấp độ khó khi chuyển ván và khóa chặt luật Sĩ/Tượng chỉ xuất cung sau khi lật trong chế độ Cờ Úp (`fix/standard-advisor-movement`).
- Tích hợp Engine C++ Cờ Úp (`native/jieqi/`, `JieqiCppEngine`) hỗ trợ 5 cấp độ khó, loại bỏ hoàn toàn code AI Dart thừa và nâng cấp Check Extension + PST + King Safety (`refactor/clean-mystery-ai`).
- Sửa lỗi ngược phe thắng khi đổi quân đã lật tạo thế chiếu bí trong `_onRevealedPieceChanged` (`fix/revealed-piece-checkmate-winner`).

### Cập nhật gần nhất (`fix/revealed-piece-checkmate-winner`)
- **Luồng Ép nước -> Đổi quân -> Hủy ép (`lib/presentation/bloc/game_bloc.dart`, `game_action_bar.dart`):** Giữ trạng thái `isForcingAiMove` sau khi đi thay AI để người dùng đổi quân; mở khóa nút Hủy ép (`state.isForcingAiMove || state.fenHistory.length >= 2`); cập nhật trạng thái chiếu/chiếu bí ngay khi đổi quân; reset `fenHistory` về thế cờ mới và gọi `JieqiCppEngine.clearCache()`.
- **Nâng cấp Engine C++ Cờ Úp (`native/jieqi/`):** Tối ưu bản đồ khống chế 1 lượt (nhận diện Sĩ/Tượng xuất cung toàn bàn cờ), bảo vệ Xe/Pháo/Mã úp ở khai cuộc, tăng phòng thủ Tướng tàn cuộc, chống lệch túi quân úp (`>= 285` điểm), tìm kiếm nước đỡ chiếu trong `quiescence` và hỗ trợ di chuyển quân vừa mở trong cây tìm kiếm.
- **Kiểm thử tự động:** Bổ sung `test/mystery_force_swap_flow_test.dart` (`flutter test` & `flutter analyze` đạt 100%).
