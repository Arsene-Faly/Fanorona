// lib/game/rules_engine.dart

import '../models/board.dart';
import '../models/game_constants.dart';
import '../models/move.dart';
import '../models/position.dart';

class RulesEngine {
  const RulesEngine();

  // Vérifie si le mouvement est sur une ligne existante
  bool _isValidConnection(Position from, Position to) {
    return from.isConnectedTo(to);
  }

  List<Position> _pushCaptures(Board board, Position from, Position to, Player player) {
    final dir = from.directionTo(to);
    final captures = <Position>[];
    var cursor = to + dir;
    while (cursor.isValid && board.hasOpponent(cursor, player)) {
      // Vérifier que chaque étape de capture est sur une ligne continue
      if (!_isValidConnection(cursor - dir, cursor)) break;
      captures.add(cursor);
      cursor = cursor + dir;
    }
    return captures;
  }

  List<Position> _pullCaptures(Board board, Position from, Position to, Player player) {
    final dir = to.directionTo(from);
    final captures = <Position>[];
    var cursor = from + dir;
    while (cursor.isValid && board.hasOpponent(cursor, player)) {
      if (!_isValidConnection(cursor - dir, cursor)) break;
      captures.add(cursor);
      cursor = cursor + dir;
    }
    return captures;
  }

  ({List<Position> captures, CaptureType type}) computeCaptures(
    Board board,
    Position from,
    Position to,
    Player player,
  ) {
    final push = _pushCaptures(board, from, to, player);
    final pull = _pullCaptures(board, from, to, player);

    if (push.isEmpty && pull.isEmpty) {
      return (captures: [], type: CaptureType.none);
    }
    if (push.length >= pull.length && push.isNotEmpty) {
      return (captures: push, type: CaptureType.push);
    }
    return (captures: pull, type: CaptureType.pull);
  }

  bool _isBasicMoveValid(Board board, Position from, Position to) {
    if (!to.isValid) return false;
    if (!from.isAdjacentTo(to)) return false;
    if (!board.isEmpty(to)) return false;
    // CRITIQUE : vérifier que les deux positions sont connectées par une ligne
    if (!_isValidConnection(from, to)) return false;
    return true;
  }

  MoveValidationResult validateMove({
    required Board board,
    required Position from,
    required Position to,
    required Player player,
    required bool isChainCapture,
    required Position? chainPiece,
    required Position? lastDirection,
  }) {
    if (!_isBasicMoveValid(board, from, to)) {
      return MoveValidationResult.invalid('Destination invalide ou non connectée');
    }

    if (isChainCapture && chainPiece != null && from != chainPiece) {
      return MoveValidationResult.invalid('Doit continuer avec le même pion');
    }

    final dir = from.directionTo(to);
    final captureResult = computeCaptures(board, from, to, player);

    if (isChainCapture && lastDirection != null) {
      if (dir.isOpposite(lastDirection)) {
        return MoveValidationResult.invalid('Interdit : va-et-vient sur le même axe');
      }
    }

    final anyCapturePossible = isChainCapture
        ? _hasAnyValidChainCapture(board, from, player, lastDirection)
        : _hasAnyCapture(board, player);

    if (anyCapturePossible && captureResult.captures.isEmpty) {
      return MoveValidationResult.invalid('Une capture est disponible — elle est obligatoire');
    }

    return MoveValidationResult.valid(Move(
      from: from,
      to: to,
      captures: captureResult.captures,
      captureType: captureResult.type,
      direction: dir,
    ));
  }

  bool _hasAnyCapture(Board board, Player player) {
    for (final pos in board.allPiecesOf(player)) {
      if (_pieceHasCapture(board, pos, player)) return true;
    }
    return false;
  }

  bool _pieceHasCapture(Board board, Position pos, Player player) {
    for (final dir in Position.allDirections) {
      final to = pos + dir;
      if (!to.isValid) continue;
      if (!_isValidConnection(pos, to)) continue;
      if (!board.isEmpty(to)) continue;
      final result = computeCaptures(board, pos, to, player);
      if (result.captures.isNotEmpty) return true;
    }
    return false;
  }

  bool _hasAnyValidChainCapture(
    Board board,
    Position pos,
    Player player,
    Position? lastDir,
  ) {
    for (final dir in Position.allDirections) {
      final to = pos + dir;
      if (!to.isValid) continue;
      if (!_isValidConnection(pos, to)) continue;
      if (!board.isEmpty(to)) continue;
      if (lastDir != null && dir.isOpposite(lastDir)) continue;
      final result = computeCaptures(board, pos, to, player);
      if (result.captures.isNotEmpty) return true;
    }
    return false;
  }

  bool canContinueChain(Board board, Position pos, Player player, Position lastDir) {
    return _hasAnyValidChainCapture(board, pos, player, lastDir);
  }

  bool mustCapture(Board board, Player player) {
    return _hasAnyCapture(board, player);
  }

  List<Move> allLegalMoves({
    required Board board,
    required Player player,
    required bool isChainCapture,
    required Position? chainPiece,
    required Position? lastDirection,
  }) {
    final moves = <Move>[];
    final pieces = isChainCapture && chainPiece != null
        ? [chainPiece]
        : board.allPiecesOf(player);

    for (final from in pieces) {
      for (final dir in Position.allDirections) {
        final to = from + dir;
        if (!to.isValid) continue;
        if (!_isValidConnection(from, to)) continue;
        if (!board.isEmpty(to)) continue;
        final result = validateMove(
          board: board,
          from: from,
          to: to,
          player: player,
          isChainCapture: isChainCapture,
          chainPiece: chainPiece,
          lastDirection: lastDirection,
        );
        if (result.isValid) moves.add(result.move!);
      }
    }
    return moves;
  }

  GameOverResult checkGameOver(Board board) {
    final whiteCount = board.countPieces(Player.white);
    final blackCount = board.countPieces(Player.black);

    if (whiteCount == 0) return GameOverResult(winner: Player.black);
    if (blackCount == 0) return GameOverResult(winner: Player.white);
    return GameOverResult(winner: null);
  }
}

class MoveValidationResult {
  final bool isValid;
  final Move? move;
  final String? errorMessage;

  const MoveValidationResult._({
    required this.isValid,
    this.move,
    this.errorMessage,
  });

  factory MoveValidationResult.valid(Move move) =>
      MoveValidationResult._(isValid: true, move: move);

  factory MoveValidationResult.invalid(String message) =>
      MoveValidationResult._(isValid: false, errorMessage: message);
}

class GameOverResult {
  final Player? winner;
  bool get isOver => winner != null;
  const GameOverResult({required this.winner});
}

extension PositionExtension on Position {
  bool isOpposite(Position other) {
    return row == -other.row && col == -other.col;
  }
}