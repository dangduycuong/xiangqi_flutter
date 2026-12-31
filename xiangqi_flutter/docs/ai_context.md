# BỐI CẢNH & TIẾN ĐỘ DỰ ÁN XIANGQI FLUTTER

## 1. Đang làm đến đâu
- Hoàn tất hiển thị động phiên bản ứng dụng (`package_info_plus`) trong `AboutGameDialog` (`lib/presentation/widgets/about_game_dialog.dart`) và bổ sung bộ lọc chống lặp thế cờ / chiếu dai cho AI Cờ Úp (`lib/engine/jieqi_repetition_helper.dart`, `jieqi_cpp_engine.dart`, `mystery_ai_engine.dart`, `ucci_converter.dart`) trên nhánh `fix/dynamic-app-version` (`flutter analyze` đạt `No issues found!`, đã xác nhận ổn định trên thiết bị thực tế).
- Bản phát hành `1.0.3+11` (sửa lỗi overflow thẻ bài Kho Cờ Thế `fix/puzzle-card-overflow`) đã được merge vào `main` (tag `v1.0.3`) và gửi xét duyệt trên Google Play Console.

## 2. Định làm gì tiếp
- Merge nhánh `fix/dynamic-app-version` vào `main` và phát hành bản cập nhật tiếp theo khi phù hợp.
- Rà soát và tách nhỏ các file còn vượt quá 200–250 dòng theo chuẩn Single Responsibility Principle (SRP).
- Phát triển các tính năng mở rộng tiếp theo cho Cờ Tướng & Cờ Úp.

## 3. Nhật ký các tính năng đã hoàn thành
- Xây dựng trò chơi Cờ Tướng (engine Pikafish 5 cấp độ), chế độ Cờ Úp (Fairy-Stockfish `jieqi` 5 cấp độ), Kho Cờ Thế (3 cấp độ + tự xếp bàn cờ), và hỗ trợ 6 ngôn ngữ.
- Hỗ trợ luồng thực chiến & phân tích thế cờ: Ép nước (`isForcingAiMove`), Đổi quân đã lật (`RevealedPieceChanged`), Đi lại (`UndoRequested`), Đảo bàn cờ (`BoardFlipped`), Gợi ý (`HintRequested`).
- Sửa lỗi overflow thẻ bài Kho Cờ Thế (`fix/puzzle-card-overflow`): Thu gọn kích thước huy hiệu ngôi sao (`38x38`), bọc tiêu đề thế cờ bằng `Flexible`, hiển thị trọn vẹn badge số nước tối đa (`maxMoves`).
- Sửa phiên bản động & chống chiếu dai Cờ Úp (`fix/dynamic-app-version`): Dùng `PackageInfo` tự động đồng bộ version hiển thị trong dialog Giới thiệu; lọc các nước lặp hình cờ cũ bằng `JieqiRepetitionHelper` và truyền `searchmoves` vào Fairy-Stockfish.
