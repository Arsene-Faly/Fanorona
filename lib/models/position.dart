// lib/models/position.dart

import 'package:flutter/foundation.dart';

@immutable
class Position {
  final int row;
  final int col;

  const Position(this.row, this.col);

  bool get isValid => row >= 0 && row < 5 && col >= 0 && col < 9;

  Position operator +(Position other) => Position(row + other.row, col + other.col);
  Position operator -(Position other) => Position(row - other.row, col - other.col);

  Position get normalized => Position(
    row == 0 ? 0 : row ~/ row.abs(),
    col == 0 ? 0 : col ~/ col.abs(),
  );

  Position directionTo(Position other) {
    final dr = other.row - row;
    final dc = other.col - col;
    return Position(
      dr == 0 ? 0 : dr ~/ dr.abs(),
      dc == 0 ? 0 : dc ~/ dc.abs(),
    );
  }

  bool isAdjacentTo(Position other) {
    return (row - other.row).abs() <= 1 &&
           (col - other.col).abs() <= 1 &&
           this != other;
  }

  bool isSameAxis(Position other) {
    return row * other.col == col * other.row;
  }

  bool isOpposite(Position other) {
    return row == -other.row && col == -other.col;
  }
  
  // Vérifie si deux positions sont connectées par une ligne sur le plateau Fanorona
  bool isConnectedTo(Position other) {
    if (!isAdjacentTo(other)) return false;
    
    final dr = (other.row - row).abs();
    final dc = (other.col - col).abs();
    
    // Mouvement horizontal ou vertical : toujours connecté
    if (dr == 0 || dc == 0) return true;
    
    // Mouvement diagonal : vérifier selon le motif en damier
    // Dans Fanorona, les diagonales existent en alternance
    // Comme un damier : (row + col) % 2 détermine la diagonale disponible
    
    // Diagonale descendante (bas-droite ou bas-gauche)
    if (dr == 1 && dc == 1) {
      // Diagonale \ de (r,c) vers (r+1,c+1)
      return (row + col) % 2 == 0;
    }
    if (dr == 1 && dc == 1) {
      // Cas déjà traité
    }
    if (dr == 1 && dc == 1) {
      return (row + col) % 2 == 0;
    }
    if (dr == 1 && dc == 1) {
      return (row + col) % 2 == 0;
    }
    
    // Simplifions : pour une diagonale, la somme row+col détermine
    // la direction autorisée
    if (dr == 1 && dc == 1) {
      // Diagonale ↘
      return (row + col) % 2 == 0;
    }
    if (dr == 1 && dc == -1) {
      // Diagonale ↙
      return (row + col) % 2 == 1;
    }
    if (dr == -1 && dc == 1) {
      // Diagonale ↗
      return (row + col) % 2 == 1;
    }
    if (dr == -1 && dc == -1) {
      // Diagonale ↖
      return (row + col) % 2 == 0;
    }
    
    return false;
  }

  @override
  bool operator ==(Object other) =>
      other is Position && row == other.row && col == other.col;

  @override
  int get hashCode => Object.hash(row, col);

  @override
  String toString() => '($row,$col)';

  static const List<Position> allDirections = [
    Position(-1, 0),
    Position(1, 0),
    Position(0, -1),
    Position(0, 1),
    Position(-1, -1),
    Position(-1, 1),
    Position(1, -1),
    Position(1, 1),
  ];
}