class BoardConstants {
  static const int cols = 9;
  static const int rows = 10;
  static const int totalSquares = 90;

  /// Chuỗi FEN khai cuộc chuẩn khi quân Đỏ đi trước ('w')
  static const String initialFenRedFirst =
      'rnbakabnr/9/1c5c1/p1p1p1p1p/9/9/P1P1P1P1P/1C5C1/9/RNBAKABNR w - - 0 1';

  /// Chuỗi FEN khai cuộc khi quân Đen đi trước ('b')
  static const String initialFenBlackFirst =
      'rnbakabnr/9/1c5c1/p1p1p1p1p/9/9/P1P1P1P1P/1C5C1/9/RNBAKABNR b - - 0 1';
}
