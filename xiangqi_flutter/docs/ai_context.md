# BỐI CẢNH & TIẾN ĐỘ DỰ ÁN XIANGQI FLUTTER

## 1. Đang làm đến đâu
- Hoàn tất sửa lỗi `BOTTOM OVERFLOWED BY 0.814 PIXELS` trên thẻ bài dialog Kho Cờ Thế (`lib/presentation/widgets/puzzle/puzzle_grid_item.dart`) trên nhánh `fix/puzzle-card-overflow` (`flutter analyze` đạt `No issues found!`, đã xác nhận hiển thị đẹp trên thiết bị thực tế).
- Hoàn tất khôi phục mã nguồn C++ Pikafish (`native/pikafish/src`, commit `9a3bab4f`), nâng cấp UI dialog Đổi Quân Đã Lật (`feat/swap-piece-ui`), và tối ưu sức mạnh AI Cờ Úp Fairy-Stockfish (`feat/stronger-ai`).

## 2. Định làm gì tiếp
- Rà soát và tách nhỏ các file còn vượt quá 200–250 dòng theo chuẩn Single Responsibility Principle (SRP).
- Phát triển các tính năng mở rộng tiếp theo cho Cờ Tướng & Cờ Úp.

## 3. Nhật ký các tính năng đã hoàn thành
- Xây dựng trò chơi Cờ Tướng (engine Pikafish 5 cấp độ), chế độ Cờ Úp (Fairy-Stockfish `jieqi` 5 cấp độ), Kho Cờ Thế (3 cấp độ + tự xếp bàn cờ), và hỗ trợ 6 ngôn ngữ.
- Hỗ trợ luồng thực chiến & phân tích thế cờ: Ép nước (`isForcingAiMove`), Đổi quân đã lật (`RevealedPieceChanged`), Đi lại (`UndoRequested`), Đảo bàn cờ (`BoardFlipped`), Gợi ý (`HintRequested`).
- Sửa lỗi overflow thẻ bài Kho Cờ Thế (`fix/puzzle-card-overflow`): Thu gọn kích thước huy hiệu ngôi sao (`38x38`), bọc tiêu đề thế cờ bằng `Flexible`, và đảm bảo hiển thị trọn vẹn badge số nước tối đa (`maxMoves`) trên mọi cỡ chữ thiết bị.
