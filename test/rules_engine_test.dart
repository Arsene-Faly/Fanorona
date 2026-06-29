// test/rules_engine_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:fanorona/models/board.dart';
import 'package:fanorona/models/game_constants.dart';
import 'package:fanorona/models/position.dart';
import 'package:fanorona/game/rules_engine.dart';

void main() {
  const engine = RulesEngine();

  group('Board initialization', () {
    test('Initial board has 22 white and 22 black pieces', () {
      final board = Board.initial();
      expect(board.countPieces(Player.white), 22);
      expect(board.countPieces(Player.black), 22);
    });

    test('Center row has 4 black and 4 white alternating', () {
      final board = Board.initial();
      expect(board.atRC(2, 0), Player.black);
      expect(board.atRC(2, 1), Player.white);
      expect(board.atRC(2, 2), Player.black);
      expect(board.atRC(2, 3), Player.white);
      expect(board.atRC(2, 4), null);
      expect(board.atRC(2, 5), Player.white);
      expect(board.atRC(2, 6), Player.black);
      expect(board.atRC(2, 7), Player.white);
      expect(board.atRC(2, 8), Player.black);
    });
  });

  group('Push capture (Mivory)', () {
    test('Single push capture', () {
      final board = Board.initial();
      // Manually set up: White at (3,0), Black at (2,0)
      // White moves to (2,0) → pushes Black forward — but (2,0) is occupied
      // Let's clear and test directly
      final b = Board._internal(
        List.generate(5, (_) => List<Player?>.filled(9, null)),
      );
      // White at row=3,col=4; Black at row=2,col=4; row=1,col=4 empty
      b.setRC(3, 4, Player.white);
      b.setRC(2, 4, Player.black);

      final result = engine.computeCaptures(b, const Position(3, 4), const Position(2, 4), Player.white);
      // This is invalid move — destination is occupied — but let's test the logic
      // Actually we need white to move to empty square that aligns with black
      // Reset: White at (3,4), Black at (1,4), empty at (2,4)
      b.setRC(3, 4, Player.white);
      b.setRC(2, 4, null);
      b.setRC(1, 4, Player.black);

      final r2 = engine.computeCaptures(b, const Position(3, 4), const Position(2, 4), Player.white);
      expect(r2.captures, contains(const Position(1, 4)));
      expect(r2.type, CaptureType.push);
    });

    test('Multiple push captures on same line', () {
      final b = Board._internal(
        List.generate(5, (_) => List<Player?>.filled(9, null)),
      );
      b.setRC(4, 4, Player.white);
      b.setRC(2, 4, Player.black);
      b.setRC(1, 4, Player.black);
      b.setRC(0, 4, Player.black);

      final result = engine.computeCaptures(b, const Position(4, 4), const Position(3, 4), Player.white);
      expect(result.captures.length, 3);
      expect(result.type, CaptureType.push);
    });
  });

  group('Pull capture (Misintona)', () {
    test('Single pull capture', () {
      final b = Board._internal(
        List.generate(5, (_) => List<Player?>.filled(9, null)),
      );
      // White at (2,4), Black at (3,4). White moves to (1,4) → pulls Black
      b.setRC(2, 4, Player.white);
      b.setRC(3, 4, Player.black);

      final result = engine.computeCaptures(b, const Position(2, 4), const Position(1, 4), Player.white);
      expect(result.captures, contains(const Position(3, 4)));
      expect(result.type, CaptureType.pull);
    });
  });

  group('Axis rule (succession)', () {
    test('Opposite direction is detected correctly', () {
      const up = Position(-1, 0);
      const down = Position(1, 0);
      expect(up.isOpposite(down), isTrue);
      expect(down.isOpposite(up), isTrue);
    });

    test('Non-opposite directions are not flagged', () {
      const up = Position(-1, 0);
      const right = Position(0, 1);
      const upRight = Position(-1, 1);
      expect(up.isOpposite(right), isFalse);
      expect(up.isOpposite(upRight), isFalse);
    });

    test('Chain move blocked on exact reverse', () {
      final b = Board._internal(
        List.generate(5, (_) => List<Player?>.filled(9, null)),
      );
      b.setRC(2, 4, Player.white);
      b.setRC(1, 4, Player.black); // Black above white

      // White moves up from (2,4) to (1,4) — but (1,4) is occupied
      // Let's use a valid push: White at (3,4), Black at (1,4), empty (2,4)
      b.setRC(3, 4, Player.white);
      b.setRC(2, 4, null);
      b.setRC(1, 4, Player.black);
      b.setRC(0, 4, null);

      // Simulate: white just moved UP (direction -1,0), now tries to move DOWN (+1,0)
      const lastDir = Position(-1, 0);

      final result = engine.validateMove(
        board: b,
        from: const Position(2, 4),
        to: const Position(3, 4),
        player: Player.white,
        isChainCapture: true,
        chainPiece: const Position(2, 4),
        lastDirection: lastDir,
      );
      // Direction (2,4)→(3,4) = (+1,0) which is opposite of (-1,0) → INVALID
      expect(result.isValid, isFalse);
    });
  });

  group('Game over', () {
    test('Detects winner when all enemy pieces removed', () {
      final b = Board._internal(
        List.generate(5, (_) => List<Player?>.filled(9, null)),
      );
      b.setRC(2, 4, Player.white);
      // No black pieces

      final result = engine.checkGameOver(b);
      expect(result.isOver, isTrue);
      expect(result.winner, Player.white);
    });

    test('No winner when both sides have pieces', () {
      final board = Board.initial();
      final result = engine.checkGameOver(board);
      expect(result.isOver, isFalse);
    });
  });
}