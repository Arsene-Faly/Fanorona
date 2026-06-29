// lib/models/move.dart

import 'position.dart';
import 'game_constants.dart';

class Move {
  final Position from;
  final Position to;
  final List<Position> captures;
  final CaptureType captureType;
  final Position direction;

  const Move({
    required this.from,
    required this.to,
    required this.captures,
    required this.captureType,
    required this.direction,
  });

  bool get isCapture => captures.isNotEmpty;
  int get captureCount => captures.length;

  @override
  String toString() {
    if (isCapture) {
      return '${from} → ${to} (cap: ${captures.length})';
    }
    return '${from} → ${to}';
  }
}