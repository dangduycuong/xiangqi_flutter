class BoardConstants {
  static const int cols = 9;
  static const int rows = 10;
  static const int totalSquares = 90;

  /// Chuỗi FEN trạng thái khai cuộc chuẩn của Cờ Tướng
  /// (Đen ở trên từ hàng 0-4, Đỏ ở dưới từ hàng 5-9, 'w' là lượt Đỏ đi trước)
  static const String initialFen =
      'rnbakabnr/9/1c5c1/p1p1p1p1p/9/9/P1P1P1P1P/1C5C1/9/RNBAKABNR w - - 0 1';
}
