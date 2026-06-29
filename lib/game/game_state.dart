// lib/game/game_state.dart

import 'package:flutter/foundation.dart';
import '../models/board.dart';
import '../models/game_constants.dart';
import '../models/move.dart';
import '../models/position.dart';
import 'rules_engine.dart';
import '../services/sound_service.dart';

class GameState extends ChangeNotifier {
  final RulesEngine _rules = const RulesEngine();
  final SoundService _sound = SoundService();

  Board _board = Board.initial();
  Player _currentPlayer = Player.white;
  GamePhase _phase = GamePhase.playing;
  Player? _winner;

  // Selection state
  Position? _selectedPiece;
  List<Move> _legalMovesForSelected = [];
  List<Move> _allLegalMoves = [];

  // Chain capture state
  bool _isChainCapture = false;
  Position? _chainPiece;
  Position? _lastMoveDirection;

  // History & log
  final List<String> _moveLog = [];
  int _whiteCaptures = 0;
  int _blackCaptures = 0;

  // Status messaging
  String _statusMessage = "Tour des Blancs — sélectionnez un pion";
  bool _isErrorMessage = false;
  bool _isChainMessage = false;
  bool _isCaptureMessage = false;

  // ── Getters ──────────────────────────────────────────────────────

  Board get board => _board;
  Player get currentPlayer => _currentPlayer;
  GamePhase get phase => _phase;
  Player? get winner => _winner;
  Position? get selectedPiece => _selectedPiece;
  List<Move> get legalMovesForSelected => _legalMovesForSelected;
  List<Move> get allLegalMoves => _allLegalMoves;
  bool get isChainCapture => _isChainCapture;
  Position? get chainPiece => _chainPiece;
  List<String> get moveLog => _moveLog;
  int get whiteCount => _board.countPieces(Player.white);
  int get blackCount => _board.countPieces(Player.black);
  int get whiteCaptures => _whiteCaptures;
  int get blackCaptures => _blackCaptures;
  String get statusMessage => _statusMessage;
  bool get isErrorMessage => _isErrorMessage;
  bool get isChainMessage => _isChainMessage;
  bool get isCaptureMessage => _isCaptureMessage;
  bool get isGameOver => _phase == GamePhase.gameOver;

  // Valid destination positions for the selected piece
  Set<Position> get validDestinations =>
      _legalMovesForSelected.map((m) => m.to).toSet();

  // Positions that will be captured if the selected piece moves to a given destination
  List<Position> capturesFor(Position destination) {
    for (final m in _legalMovesForSelected) {
      if (m.to == destination) return m.captures;
    }
    return [];
  }

  // ── Public Actions ───────────────────────────────────────────────

  void newGame() {
    _board = Board.initial();
    _currentPlayer = Player.white;
    _phase = GamePhase.playing;
    _winner = null;
    _selectedPiece = null;
    _legalMovesForSelected = [];
    _isChainCapture = false;
    _chainPiece = null;
    _lastMoveDirection = null;
    _moveLog.clear();
    _whiteCaptures = 0;
    _blackCaptures = 0;
    _setStatus("Tour des ${_currentPlayer.label} — sélectionnez un pion");
    _refreshAllLegalMoves();
    notifyListeners();
  }

  /// Called when the player taps a board intersection
  void handleTap(Position pos) {
    if (_phase == GamePhase.gameOver) return;

    // If tapping the selected piece → deselect
    if (_selectedPiece == pos && !_isChainCapture) {
      _selectedPiece = null;
      _legalMovesForSelected = [];
      _setStatus("Tour des ${_currentPlayer.label} — sélectionnez un pion");
      notifyListeners();
      return;
    }

    // If a piece is selected, try to move there
    if (_selectedPiece != null) {
      final moved = _tryMove(_selectedPiece!, pos);
      if (moved) return;
    }

    // Try to select a piece
    _trySelect(pos);
  }

  /// End chain voluntarily (not possible if chain has remaining captures — per rules)
  void endChainCapture() {
    if (!_isChainCapture) return;
    _endTurn();
  }

  // ── Internal Move Logic ──────────────────────────────────────────

  void _trySelect(Position pos) {
    if (_isChainCapture) {
      // During chain, can only use the chained piece
      _setError("Vous devez continuer avec le pion en surbrillance");
      notifyListeners();
      return;
    }

    if (_board.at(pos) != _currentPlayer) {
      _setStatus("Tour des ${_currentPlayer.label} — sélectionnez un pion");
      notifyListeners();
      return;
    }

    final moves = _legalMovesFor(pos);
    _selectedPiece = pos;
    _legalMovesForSelected = moves;

    if (moves.isEmpty) {
      _setError("Ce pion n'a aucun coup légal");
    } else {
      final hasCapture = moves.any((m) => m.isCapture);
      _setStatus(hasCapture
          ? "Pion sélectionné — capture disponible !"
          : "Pion sélectionné — choisissez une destination");
    }
    notifyListeners();
  }

  bool _tryMove(Position from, Position to) {
    // Find matching legal move
    Move? move;
    for (final m in _legalMovesForSelected) {
      if (m.to == to) { move = m; break; }
    }

    if (move == null) {
      // Tapped somewhere invalid — try to re-select if it's a friendly piece
      if (!_isChainCapture && _board.hasPlayer(to, _currentPlayer)) {
        _trySelect(to);
        return true;
      }
      return false;
    }

    // JOUER LE SON SELON LE TYPE DE MOUVEMENT
    if (move.isCapture) {
      _sound.playCaptureSound();
    } else {
      _sound.playMoveSound();
    }

    // Apply move
    _board.applyMove(from, to, move.captures);
    _lastMoveDirection = move.direction;

    // Log the move
    _logMove(move);

    // Count captures
    if (move.isCapture) {
      if (_currentPlayer == Player.white) {
        _whiteCaptures += move.captureCount;
      } else {
        _blackCaptures += move.captureCount;
      }
    }

    // Check game over
    final gameOver = _rules.checkGameOver(_board);
    if (gameOver.isOver) {
      _winner = gameOver.winner;
      _phase = GamePhase.gameOver;
      _selectedPiece = null;
      _legalMovesForSelected = [];
      _isChainCapture = false;
      _setStatus("🏆 ${_winner!.label} ont gagné !");
      _sound.playGameOverSound();
      notifyListeners();
      return true;
    }

    // Check for chain capture continuation
    if (move.isCapture) {
      final canContinue = _rules.canContinueChain(
        _board, to, _currentPlayer, move.direction,
      );
      if (canContinue) {
        _isChainCapture = true;
        _chainPiece = to;
        _phase = GamePhase.chainCapture;
        _selectedPiece = to;
        _legalMovesForSelected = _legalMovesFor(to);
        _setChainMessage(
          "✨ Continuation ! Changez d'axe pour capturer encore — ${move.captureCount} pion(s) capturé(s)",
        );
        _sound.playChainSound();
        _refreshAllLegalMoves();
        notifyListeners();
        return true;
      }
    }

    // End turn
    _endTurn();
    return true;
  }

  void _endTurn() {
    _isChainCapture = false;
    _chainPiece = null;
    _lastMoveDirection = null;
    _selectedPiece = null;
    _legalMovesForSelected = [];
    _phase = GamePhase.playing;
    _currentPlayer = _currentPlayer.opponent;
    _refreshAllLegalMoves();

    final mustCap = _rules.mustCapture(_board, _currentPlayer);
    _setStatus(mustCap
        ? "Tour des ${_currentPlayer.label} — capture obligatoire !"
        : "Tour des ${_currentPlayer.label} — sélectionnez un pion");
    notifyListeners();
  }

  // ── Helpers ──────────────────────────────────────────────────────

  List<Move> _legalMovesFor(Position pos) {
    return _rules.allLegalMoves(
      board: _board,
      player: _currentPlayer,
      isChainCapture: _isChainCapture,
      chainPiece: _isChainCapture ? _chainPiece : null,
      lastDirection: _isChainCapture ? _lastMoveDirection : null,
    ).where((m) => m.from == pos).toList();
  }

  void _refreshAllLegalMoves() {
    _allLegalMoves = _rules.allLegalMoves(
      board: _board,
      player: _currentPlayer,
      isChainCapture: _isChainCapture,
      chainPiece: _chainPiece,
      lastDirection: _lastMoveDirection,
    );
  }

  void _logMove(Move move) {
    final player = _currentPlayer.label;
    if (move.isCapture) {
      _moveLog.add("$player: ${move.from}→${move.to} (×${move.captureCount})");
    } else {
      _moveLog.add("$player: ${move.from}→${move.to}");
    }
  }

  void _setStatus(String msg) {
    _statusMessage = msg;
    _isErrorMessage = false;
    _isChainMessage = false;
    _isCaptureMessage = false;
  }

  void _setError(String msg) {
    _statusMessage = msg;
    _isErrorMessage = true;
    _isChainMessage = false;
    _isCaptureMessage = false;
  }

  void _setChainMessage(String msg) {
    _statusMessage = msg;
    _isErrorMessage = false;
    _isChainMessage = true;
    _isCaptureMessage = true;
  }

  // Gestion du son
  void setSoundEnabled(bool enabled) {
    _sound.setEnabled(enabled);
  }

  bool get isSoundEnabled => _sound.isEnabled;
}