// lib/ui/painters/board_painter.dart

import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../models/board.dart';
import '../../models/game_constants.dart';
import '../../models/position.dart';
import '../../game/game_state.dart';

class BoardPainter extends CustomPainter {
  final GameState state;
  final double animProgress;

  BoardPainter({required this.state, required this.animProgress});

  static const int rows = kRows;
  static const int cols = kCols;

  static const Color boardBg     = Color(0xFFC8A97E);
  static const Color boardLine   = Color(0xFF7A5230);
  static const Color boardDark   = Color(0xFF5C3A1E);
  static const Color whiteBase   = Color(0xFFF5F0E8);
  static const Color whiteEdge   = Color(0xFFBDB5A8);
  static const Color blackBase   = Color(0xFF2A1F14);
  static const Color blackEdge   = Color(0xFF4A3020);
  static const Color selectedRing = Color(0xFFFFD93D);
  static const Color hintFill    = Color(0x55FFD93D);
  static const Color hintStroke  = Color(0xAAFFD93D);
  static const Color captureRing = Color(0xFFE74C3C);
  static const Color chainHighlight = Color(0xFFC77DFF);

  Offset _cellOffset(Size size, int row, int col) {
    final marginX = size.width * 0.06;
    final marginY = size.height * 0.10;
    final stepX = (size.width - 2 * marginX) / (cols - 1);
    final stepY = (size.height - 2 * marginY) / (rows - 1);
    return Offset(marginX + col * stepX, marginY + row * stepY);
  }

  double _pieceRadius(Size size) => math.min(
    (size.width - size.width * 0.12) / (cols - 1),
    (size.height - size.height * 0.20) / (rows - 1),
  ) * 0.40;

  @override
  void paint(Canvas canvas, Size size) {
    _drawBackground(canvas, size);
    _drawLines(canvas, size);
    _drawHints(canvas, size);
    _drawPieces(canvas, size);
  }

  void _drawBackground(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = boardBg
      ..style = PaintingStyle.fill;

    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(10)),
      paint,
    );

    final grainPaint = Paint()
      ..color = boardLine.withOpacity(0.08)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    for (double y = 0; y < size.height; y += 12) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y + math.sin(y * 0.1) * 3), grainPaint);
    }

    final borderPaint = Paint()
      ..color = boardDark
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(1.5, 1.5, size.width - 3, size.height - 3),
        const Radius.circular(9),
      ),
      borderPaint,
    );
  }

  void _drawLines(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = boardLine
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // ────────── Lignes horizontales ──────────
    for (int r = 0; r < rows; r++) {
      canvas.drawLine(
        _cellOffset(size, r, 0),
        _cellOffset(size, r, cols - 1),
        linePaint,
      );
    }

    // ────────── Lignes verticales ──────────
    for (int c = 0; c < cols; c++) {
      canvas.drawLine(
        _cellOffset(size, 0, c),
        _cellOffset(size, rows - 1, c),
        linePaint,
      );
    }

    // ────────── DIAGONALES FANORONA ──────────
    // Chaque case du quadrillage a UNE et UNE SEULE diagonale
    // Le motif alterne : \ puis / puis \ puis / ...
    // Comme un damier : (r + c) pair = \ , impair = /
    //
    // Pour Fanorona, les diagonales sont TOUJOURS dans le même sens
    // sur toute la ligne, mais alternent entre les lignes.
    // C'est plus simple : on alterne juste par la somme r + c
    
    for (int r = 0; r < rows - 1; r++) {
      for (int c = 0; c < cols - 1; c++) {
        // Alternance en damier
        final bool drawBackslash = (r + c) % 2 == 0;
        
        if (drawBackslash) {
          // Diagonale \ (haut-gauche → bas-droite)
          canvas.drawLine(
            _cellOffset(size, r, c),
            _cellOffset(size, r + 1, c + 1),
            linePaint,
          );
        } else {
          // Diagonale / (haut-droite → bas-gauche)
          canvas.drawLine(
            _cellOffset(size, r, c + 1),
            _cellOffset(size, r + 1, c),
            linePaint,
          );
        }
      }
    }

    // ────────── Points d'intersection ──────────
    final dotPaint = Paint()
      ..color = boardDark
      ..style = PaintingStyle.fill;
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        canvas.drawCircle(_cellOffset(size, r, c), 2.5, dotPaint);
      }
    }
  }

  void _drawHints(Canvas canvas, Size size) {
    final pos = state.selectedPiece;
    if (pos == null) return;

    final radius = _pieceRadius(size);
    final validDests = state.validDestinations;

    final hintCapturePaint = Paint()
      ..color = captureRing.withOpacity(0.4)
      ..style = PaintingStyle.fill;

    for (final dest in validDests) {
      final caps = state.capturesFor(dest);
      for (final cap in caps) {
        final o = _cellOffset(size, cap.row, cap.col);
        canvas.drawCircle(o, radius * 1.2, hintCapturePaint);
      }
    }

    final hintFillPaint = Paint()
      ..color = hintFill
      ..style = PaintingStyle.fill;
    final hintStrokePaint = Paint()
      ..color = hintStroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (final dest in validDests) {
      final o = _cellOffset(size, dest.row, dest.col);
      canvas.drawCircle(o, radius * 0.7, hintFillPaint);
      canvas.drawCircle(o, radius * 0.7, hintStrokePaint);
    }
  }

  void _drawPieces(Canvas canvas, Size size) {
    final radius = _pieceRadius(size);

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final cell = state.board.atRC(r, c);
        if (cell == null) continue;

        final pos = Position(r, c);
        final o = _cellOffset(size, r, c);
        final isSelected = state.selectedPiece == pos;
        final isChainPiece = state.chainPiece == pos;

        if (isChainPiece) {
          final glowPaint = Paint()
            ..color = chainHighlight.withOpacity(0.5 * animProgress)
            ..style = PaintingStyle.fill;
          canvas.drawCircle(o, radius * 1.6, glowPaint);
        }

        if (isSelected) {
          final ringPaint = Paint()
            ..color = selectedRing
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3;
          canvas.drawCircle(o, radius + 5, ringPaint);
        }

        final shadowPaint = Paint()
          ..color = Colors.black.withOpacity(0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
        canvas.drawCircle(o + const Offset(2, 2), radius, shadowPaint);

        if (cell == Player.white) {
          _drawWhitePiece(canvas, o, radius, isSelected);
        } else {
          _drawBlackPiece(canvas, o, radius, isSelected);
        }
      }
    }
  }

  void _drawWhitePiece(Canvas canvas, Offset center, double radius, bool selected) {
    final basePaint = Paint()
      ..color = selected ? const Color(0xFFFFFFFF) : whiteBase
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, basePaint);

    final shinePaint = Paint()
      ..color = Colors.white.withOpacity(0.7)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center + Offset(-radius * 0.25, -radius * 0.25), radius * 0.45, shinePaint);

    final edgePaint = Paint()
      ..color = whiteEdge
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(center, radius, edgePaint);
  }

  void _drawBlackPiece(Canvas canvas, Offset center, double radius, bool selected) {
    final basePaint = Paint()
      ..color = selected ? const Color(0xFF444444) : blackBase
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, basePaint);

    final shinePaint = Paint()
      ..color = Colors.white.withOpacity(0.12)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center + Offset(-radius * 0.2, -radius * 0.2), radius * 0.35, shinePaint);

    final edgePaint = Paint()
      ..color = blackEdge
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(center, radius, edgePaint);
  }

  @override
  bool shouldRepaint(BoardPainter old) {
    return old.state != state || old.animProgress != animProgress;
  }
}

class BoardHitTester {
  final Size size;
  static const int rows = kRows;
  static const int cols = kCols;

  const BoardHitTester(this.size);

  Offset _cellOffset(int row, int col) {
    final marginX = size.width * 0.06;
    final marginY = size.height * 0.10;
    final stepX = (size.width - 2 * marginX) / (cols - 1);
    final stepY = (size.height - 2 * marginY) / (rows - 1);
    return Offset(marginX + col * stepX, marginY + row * stepY);
  }

  Position? hitTest(Offset tap) {
    double minDist = double.infinity;
    Position? best;

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final o = _cellOffset(r, c);
        final d = (tap - o).distance;
        if (d < minDist) {
          minDist = d;
          best = Position(r, c);
        }
      }
    }

    final threshold = math.min(size.width, size.height) * 0.08;
    return (minDist < threshold) ? best : null;
  }
}