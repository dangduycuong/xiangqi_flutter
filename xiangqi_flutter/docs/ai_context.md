# BỐI CẢNH & TIẾN ĐỘ DỰ ÁN XIANGQI FLUTTER

## 1. Đang làm đến đâu
- Đã khôi phục đầy đủ mã nguồn C++ Pikafish (`native/pikafish/src`, commit `9a3bab4f`) thành thư mục thường trong repo và xác minh thành công cả `libpikafish.so` lẫn `libjieqi_engine.so` hoạt động 100% trên thiết bị Android thực tế (`fix/android-pikafish-build`).
- Hoàn tất nâng cấp UI dialog Đổi Quân Đã Lật (quân cờ nằm chính giữa tâm, badge số lượng còn lại góc trên bên phải) trên nhánh `feat/swap-piece-ui` (`flutter analyze` đạt 100%).
- Hoàn tất nâng cấp sức mạnh AI Cờ Úp & chuẩn hóa tọa độ Fairy-Stockfish `1..10` trên nhánh `feat/stronger-ai` (`flutter test` & `flutter analyze` đạt 100%).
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

## Cập nhật Engine Cờ Úp (Fairy-Stockfish `jieqi`)
- **Engine C++:** Thay thế lõi Cờ Úp tự viết bằng **Fairy-Stockfish** (`native/fairy_stockfish`, variant `jieqi`) qua cầu nối `native/jieqi_bridge.cpp`.
- **iOS (`arm64`):** Đóng gói độc lập thành `ios/Runner/Frameworks/jieqi_engine.framework` (tách biệt namespace với Pikafish, cấp `8MB` stack cho thread engine, nhúng và codesign tự động trong Xcode Build Phases).
- **Android:** Biên dịch thư viện động độc lập `libjieqi_engine.so` qua `native/CMakeLists.txt`.
- **Tọa độ UCI:** Chuẩn hóa bộ giải mã nước đi hàng `1..10` (`10 - rank`) trong `lib/engine/jieqi_cpp_engine.dart` khớp 100% với bàn cờ 9×10 của Fairy-Stockfish.

## Tối ưu Android Release cho Cờ Úp (`fix/android-release-jieqi`)
- **Khởi tạo tức thì:** Thêm cờ `-DPRECOMPUTED_MAGICS` trong `native/CMakeLists.txt` để sử dụng bảng Magic Bitboard tính sẵn, loại bỏ độ trễ khởi tạo vượt quá 15s trên thiết bị Android.
- **Ổn định luồng C++:** Loại bỏ `CommandLine::init` và truyền trực tiếp `variants.find("jieqi")` vào `PSQT::init` trong `native/jieqi_bridge.cpp` để tránh lỗi trên bản build Android Release (`-O3`).

## Tối ưu AI Cờ Úp (Jieqi) & UI Thanh Quân Bị Ăn (Nhánh `feat/optimize-jieqi-ai`)
- **Tối ưu đánh giá C++ Fairy-Stockfish (`native/fairy_stockfish/src/variant.cpp`, `evaluate.cpp`):** Cho phép Sĩ/Tượng lật qua sông (`AllSquares`), tinh chỉnh giá trị từng quân úp theo chất liệu gốc (`CUSTOM_PIECE_1..6`), cộng điểm thưởng chủ động lật quân úp (`flipDiff`), thưởng Sĩ/Tượng qua sông (`crossDiff`) và phạt nặng treo quân nặng (`wHangingHeavy`/`bHangingHeavy`).
- **Sửa lỗi biên dịch & iOS Framework (`jieqi_engine.framework`):** Đồng bộ tọa độ UCCI `0..9` trong `JieqiCppEngine`, thêm fallback an toàn trong `MysteryAiEngine`, tối ưu cấu hình `Hash = 32`, `Threads = 1`, và biên dịch lại `ios/Runner/Frameworks/jieqi_engine.framework/jieqi_engine` với đầy đủ cờ tối ưu `-O3 -DNDEBUG -DPRECOMPUTED_MAGICS`.
- **Nâng cấp UI Thanh Quân Bị Ăn (`CapturedPiecesBar`):** Tăng kích thước quân cờ bị ăn lên `30px` (khung `38px`), sắp xếp theo giá trị quân và căn đối xứng 2 bên trái/phải.

## Nâng cấp Sức mạnh AI Cờ Úp & Chuẩn hóa Tọa độ Fairy-Stockfish (`feat/stronger-ai`)
- **Mở khóa đa luồng & tìm kiếm sâu (`lib/engine/jieqi_cpp_engine.dart`):** Tăng `Threads = 4`, `Hash = 128` MB, đồng bộ `Skill Level` (`1` -> `20`), tăng quỹ thời gian mức Cao thủ (`1800ms`) và Kỳ vương (`3000ms`), gỡ bỏ trần `depth` ở 2 cấp cao nhất.
- **Sửa lỗi lệch tọa độ hàng `1..10` (`lib/core/utils/ucci_converter.dart`):** Bổ sung `fairyUciToMove` (`10 - rank`, hỗ trợ đầy đủ `a1..i10`), khắc phục triệt để lỗi rơi sang random fallback của Dart.
- **Tối ưu đánh giá C++ Cờ Úp (`native/fairy_stockfish/src/variant.cpp`, `evaluate.cpp`):** Nâng giá trị kỳ vọng quân úp (`415`–`520`) và Sĩ/Tượng qua sông (`440`/`490` và `360`/`400`), bổ sung phạt treo toàn bộ quân úp (`-120`/`-80`) và biên dịch lại `ios/Runner/Frameworks/jieqi_engine.framework/jieqi_engine`.
- **Kiểm thử & Quy trình (`test/fairy_uci_converter_test.dart`, `docs/working_rules.md`):** Thêm unit test tọa độ Fairy-Stockfish (`All tests passed!`, `No issues found!`) và lưu bộ 12 quy tắc làm việc chuẩn.

## Thiết kế lại UI Dialog Đổi Quân Đã Lật (`feat/swap-piece-ui`)
- **Bố cục trung tâm tối giản (`lib/presentation/screens/game/widgets/customize_revealed_piece_dialog.dart`):** Loại bỏ dòng chữ tên quân bên dưới, phóng to quân cờ (`52px`) đặt chính giữa tâm (`Center`) từng ô vuông `82×82`.
- **Badge số lượng quân còn lại:** Hiển thị trực tiếp số quân còn lại (`2`, `5`, `0`...) dạng badge tròn/bo góc ở góc trên bên phải (`top: 5, right: 5`), tự động làm mờ khi hết quân (`0`).

## Khôi phục mã nguồn Pikafish cho Android (`fix/android-pikafish-build`)
- **Nguyên nhân:** `native/pikafish` từng được lưu dưới dạng gitlink (`mode 160000` commit `9a3bab4f`) không kèm `.gitmodules`, khiến máy clone mới bị rỗng thư mục `native/pikafish/src` và lỗi `misc.h file not found` khi CMake build Android.
- **Giải pháp:** Gỡ gitlink, tải đúng commit `9a3bab4f8a8a26b9ed6975ac9b8a563156059e1c` của `official-pikafish/Pikafish`, xóa `.git` bên trong để lưu trực tiếp toàn bộ source C++ vào repo, dọn cache `.cxx` và xác minh chạy thành công trên Android.
