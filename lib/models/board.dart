// lib/models/board.dart

import 'game_constants.dart';
import 'position.dart';

class Board {
  // null = empty, Player = occupied
  final List<List<Player?>> _cells;

  Board._internal(this._cells);

  // Create the standard Fanorona starting position
  factory Board.initial() {
    final cells = List.generate(kRows, (_) => List<Player?>.filled(kCols, null));

    // Ligne 0 : NOIRS (9 pièces)
    for (int col = 0; col < kCols; col++) {
      cells[0][col] = Player.black;
    }

    // Ligne 1 : NOIRS (9 pièces)
    for (int col = 0; col < kCols; col++) {
      cells[1][col] = Player.black;
    }

    // Ligne 2 (centrale) : Noir, Blanc, Noir, Blanc, VIDE, Noir, Blanc, Noir, Blanc
    cells[2][0] = Player.black;   // Noir
    cells[2][1] = Player.white;   // Blanc
    cells[2][2] = Player.black;   // Noir
    cells[2][3] = Player.white;   // Blanc
    cells[2][4] = null;           // VIDE
    cells[2][5] = Player.black;   // Noir
    cells[2][6] = Player.white;   // Blanc
    cells[2][7] = Player.black;   // Noir
    cells[2][8] = Player.white;   // Blanc

    // Ligne 3 : BLANCS (9 pièces)
    for (int col = 0; col < kCols; col++) {
      cells[3][col] = Player.white;
    }

    // Ligne 4 : BLANCS (9 pièces)
    for (int col = 0; col < kCols; col++) {
      cells[4][col] = Player.white;
    }

    return Board._internal(cells);
  }

  // Deep copy
  Board copy() {
    return Board._internal(
      List.generate(kRows, (r) => List<Player?>.from(_cells[r])),
    );
  }

  Player? at(Position pos) => _cells[pos.row][pos.col];
  Player? atRC(int row, int col) => _cells[row][col];

  void set(Position pos, Player? value) => _cells[pos.row][pos.col] = value;
  void setRC(int row, int col, Player? value) => _cells[row][col] = value;

  bool isEmpty(Position pos) => at(pos) == null;
  bool isOccupied(Position pos) => at(pos) != null;
  bool hasPlayer(Position pos, Player p) => at(pos) == p;
  bool hasOpponent(Position pos, Player p) => at(pos) == p.opponent;

  int countPieces(Player p) {
    int count = 0;
    for (int r = 0; r < kRows; r++) {
      for (int c = 0; c < kCols; c++) {
        if (_cells[r][c] == p) count++;
      }
    }
    return count;
  }

  List<Position> allPiecesOf(Player p) {
    final result = <Position>[];
    for (int r = 0; r < kRows; r++) {
      for (int c = 0; c < kCols; c++) {
        if (_cells[r][c] == p) result.add(Position(r, c));
      }
    }
    return result;
  }

  // Apply a move to this board (mutates in place)
  void applyMove(Position from, Position to, List<Position> captures) {
    final piece = at(from);
    set(from, null);
    set(to, piece);
    for (final cap in captures) {
      set(cap, null);
    }
  }
}