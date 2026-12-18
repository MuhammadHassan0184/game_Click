import 'package:flutter/material.dart';

enum MoveDirection { up, down, left, right }

class Game2048TileModel {
  final int id;
  final int value;
  final int row;
  final int col;

  const Game2048TileModel({
    required this.id,
    required this.value,
    required this.row,
    required this.col,
  });

  Game2048TileModel copyWith({
    int? id,
    int? value,
    int? row,
    int? col,
  }) {
    return Game2048TileModel(
      id: id ?? this.id,
      value: value ?? this.value,
      row: row ?? this.row,
      col: col ?? this.col,
    );
  }
}

class Game2048Colors {
  static const background = Color(0xFF100D2A);
  static const surface = Color(0xFF211B4B);
  static const board = Color(0xFF19153A);
  static const emptyCell = Color(0xFF30295A);

  static const primary = Color(0xFF8B78FF);
  static const accent = Color(0xFF65E9BD);

  static const white = Color(0xFFFFFFFF);
  static const muted = Color(0xFFA9A3CB);

  static Color tileColor(int value) {
    switch (value) {
      case 2:
        return const Color(0xFFE8E3FF);
      case 4:
        return const Color(0xFFD2C8FF);
      case 8:
        return const Color(0xFFAD98FF);
      case 16:
        return const Color(0xFF9578FF);
      case 32:
        return const Color(0xFF7959F5);
      case 64:
        return const Color(0xFF6544DB);
      case 128:
        return const Color(0xFF4E91E8);
      case 256:
        return const Color(0xFF3984D9);
      case 512:
        return const Color(0xFF29B7B1);
      case 1024:
        return const Color(0xFFE7AC48);
      case 2048:
        return const Color(0xFFFFC857);
      default:
        return const Color(0xFFFF9D52);
    }
  }

  static Color tileTextColor(int value) {
    return value <= 4
        ? const Color(0xFF30245E)
        : Colors.white;
  }
}