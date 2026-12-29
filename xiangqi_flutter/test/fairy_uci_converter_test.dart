import 'package:flutter_test/flutter_test.dart';
import 'package:xiangqi_flutter/core/utils/ucci_converter.dart';

void main() {
  test('fairyUciToMove parses 1..10 rank coordinates accurately', () {
    final topEdgeMove = UcciConverter.fairyUciToMove('a10b9');
    expect(topEdgeMove, isNotNull);
    expect(topEdgeMove!.from, 0);
    expect(topEdgeMove.to, 10);

    final bottomMove = UcciConverter.fairyUciToMove('e2f1');
    expect(bottomMove, isNotNull);
    expect(bottomMove!.from, 76);
    expect(bottomMove.to, 86);
  });
}
