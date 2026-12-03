import 'package:equatable/equatable.dart';

class Move extends Equatable {
  final int from; // Chỉ số ô xuất phát (0 -> 89)
  final int to; // Chỉ số ô đích đến (0 -> 89)

  const Move({required this.from, required this.to});

  @override
  List<Object?> get props => [from, to];
}
