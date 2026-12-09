import 'package:equatable/equatable.dart';

enum Side { red, black }

enum PieceType {
  general, // Tướng (K/k)
  advisor, // Sĩ (A/a)
  elephant, // Tượng (B/b)
  horse, // Mã (N/n)
  chariot, // Xe (R/r)
  cannon, // Pháo (C/c)
  soldier, // Tốt (P/p)
}

class Piece extends Equatable {
  final Side side;
  final PieceType type;
  final bool isFaceDown;
  final PieceType? disguiseType;

  const Piece({
    required this.side,
    required this.type,
    this.isFaceDown = false,
    this.disguiseType,
  });

  /// Loại quân quyết định luật di chuyển hiện tại (nếu đang úp thì đi theo vị trí ban đầu)
  PieceType get effectiveMovementType =>
      (isFaceDown && disguiseType != null) ? disguiseType! : type;

  Piece copyWith({
    Side? side,
    PieceType? type,
    bool? isFaceDown,
    PieceType? disguiseType,
  }) {
    return Piece(
      side: side ?? this.side,
      type: type ?? this.type,
      isFaceDown: isFaceDown ?? this.isFaceDown,
      disguiseType: disguiseType ?? this.disguiseType,
    );
  }

  /// Chuyển đổi sang ký tự chuẩn FEN (Đỏ viết hoa, Đen viết thường)
  String get fenChar {
    final char = switch (type) {
      PieceType.general => 'k',
      PieceType.advisor => 'a',
      PieceType.elephant => 'b',
      PieceType.horse => 'n',
      PieceType.chariot => 'r',
      PieceType.cannon => 'c',
      PieceType.soldier => 'p',
    };
    return side == Side.red ? char.toUpperCase() : char;
  }

  /// Khởi tạo quân cờ từ ký tự FEN
  factory Piece.fromFenChar(String char) {
    final isRed = char == char.toUpperCase();
    final side = isRed ? Side.red : Side.black;
    final type = switch (char.toLowerCase()) {
      'k' => PieceType.general,
      'a' => PieceType.advisor,
      'b' => PieceType.elephant,
      'n' => PieceType.horse,
      'r' => PieceType.chariot,
      'c' => PieceType.cannon,
      'p' => PieceType.soldier,
      _ => throw ArgumentError('Ký tự quân cờ không hợp lệ: $char'),
    };
    return Piece(side: side, type: type);
  }

  @override
  List<Object?> get props => [side, type, isFaceDown, disguiseType];
}
