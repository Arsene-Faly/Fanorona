// lib/models/game_constants.dart

const int kRows = 5;
const int kCols = 9;
const int kTotalPieces = 22;

enum Player { white, black }

enum CaptureType { none, push, pull }

enum GamePhase { playing, chainCapture, gameOver }

extension PlayerExt on Player {
  Player get opponent => this == Player.white ? Player.black : Player.white;
  String get label => this == Player.white ? 'Blancs' : 'Noirs';
  String get emoji => this == Player.white ? '⚪' : '⚫';
}