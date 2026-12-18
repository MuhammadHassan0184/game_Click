import 'dart:math';

import 'package:get/get.dart';

import '../Model/game_2048_model.dart';

class _GameSnapshot {
  final List<Game2048TileModel> tiles;
  final int score;
  final int nextId;
  final bool hasWon;
  final bool gameOver;
  final bool wonAlready;

  const _GameSnapshot({
    required this.tiles,
    required this.score,
    required this.nextId,
    required this.hasWon,
    required this.gameOver,
    required this.wonAlready,
  });
}

class Game2048Controller extends GetxController {
  static const int boardSize = 4;

  final Random _random = Random();

  final RxList<Game2048TileModel> tiles =
      <Game2048TileModel>[].obs;

  final RxInt score = 0.obs;
  final RxInt bestScore = 0.obs;

  final RxBool hasWon = false.obs;
  final RxBool gameOver = false.obs;
  final RxBool canUndo = false.obs;

  int _nextId = 0;
  bool _wonAlready = false;

  _GameSnapshot? _previousState;

  @override
  void onInit() {
    super.onInit();
    newGame();
  }

  // ---------------------------------------
  // NEW GAME
  // ---------------------------------------

  void newGame() {
    _nextId = 0;
    score.value = 0;

    hasWon.value = false;
    gameOver.value = false;
    canUndo.value = false;

    _wonAlready = false;
    _previousState = null;

    tiles.clear();

    _spawnTile();
    _spawnTile();
  }

  // ---------------------------------------
  // MOVE
  // ---------------------------------------

  void move(MoveDirection direction) {
    if (gameOver.value || hasWon.value) return;

    final currentTiles = List<Game2048TileModel>.from(tiles);

    final Map<int, Game2048TileModel> board = {
      for (final tile in currentTiles)
        _positionKey(tile.row, tile.col): tile,
    };

    final List<Game2048TileModel> nextTiles = [];
    int gainedScore = 0;

    for (int line = 0; line < boardSize; line++) {
      final positions = _getLinePositions(direction, line);

      final lineTiles = positions
          .map((position) => board[
              _positionKey(position.$1, position.$2)])
          .whereType<Game2048TileModel>()
          .toList();

      int index = 0;
      int destination = 0;

      while (index < lineTiles.length) {
        final first = lineTiles[index];

        if (index + 1 < lineTiles.length &&
            first.value == lineTiles[index + 1].value) {
          final mergedValue = first.value * 2;

          final target = positions[destination];

          nextTiles.add(
            first.copyWith(
              value: mergedValue,
              row: target.$1,
              col: target.$2,
            ),
          );

          gainedScore += mergedValue;

          index += 2;
        } else {
          final target = positions[destination];

          nextTiles.add(
            first.copyWith(
              row: target.$1,
              col: target.$2,
            ),
          );

          index++;
        }

        destination++;
      }
    }

    final bool changed = !_sameBoard(
      currentTiles,
      nextTiles,
    );

    if (!changed) return;

    // Save state for one-step undo.
    _saveSnapshot();

    score.value += gainedScore;

    if (score.value > bestScore.value) {
      bestScore.value = score.value;
    }

    _spawnTileInto(nextTiles);

    tiles.assignAll(nextTiles);

    _checkGameStatus();
  }

  // ---------------------------------------
  // BOARD POSITIONS
  // ---------------------------------------

  int _positionKey(int row, int col) => row * 4 + col;

  List<(int, int)> _getLinePositions(
    MoveDirection direction,
    int line,
  ) {
    switch (direction) {
      case MoveDirection.left:
        return List.generate(
          4,
          (col) => (line, col),
        );

      case MoveDirection.right:
        return List.generate(
          4,
          (index) => (line, 3 - index),
        );

      case MoveDirection.up:
        return List.generate(
          4,
          (row) => (row, line),
        );

      case MoveDirection.down:
        return List.generate(
          4,
          (index) => (3 - index, line),
        );
    }
  }

  bool _sameBoard(
    List<Game2048TileModel> first,
    List<Game2048TileModel> second,
  ) {
    if (first.length != second.length) return false;

    final firstMap = {
      for (final tile in first)
        _positionKey(tile.row, tile.col): tile.value,
    };

    for (final tile in second) {
      final key = _positionKey(tile.row, tile.col);

      if (firstMap[key] != tile.value) {
        return false;
      }
    }

    return true;
  }

  // ---------------------------------------
  // RANDOM TILE
  // ---------------------------------------

  void _spawnTile() {
    final next = List<Game2048TileModel>.from(tiles);

    _spawnTileInto(next);

    tiles.assignAll(next);
  }

  void _spawnTileInto(
    List<Game2048TileModel> target,
  ) {
    final occupied = {
      for (final tile in target)
        _positionKey(tile.row, tile.col),
    };

    final emptyPositions = <(int, int)>[];

    for (int row = 0; row < 4; row++) {
      for (int col = 0; col < 4; col++) {
        if (!occupied.contains(_positionKey(row, col))) {
          emptyPositions.add((row, col));
        }
      }
    }

    if (emptyPositions.isEmpty) return;

    final position = emptyPositions[
        _random.nextInt(emptyPositions.length)];

    final value = _random.nextInt(10) == 0 ? 4 : 2;

    target.add(
      Game2048TileModel(
        id: _nextId++,
        value: value,
        row: position.$1,
        col: position.$2,
      ),
    );
  }

  // ---------------------------------------
  // UNDO
  // ---------------------------------------

  void _saveSnapshot() {
    _previousState = _GameSnapshot(
      tiles: List<Game2048TileModel>.from(tiles),
      score: score.value,
      nextId: _nextId,
      hasWon: hasWon.value,
      gameOver: gameOver.value,
      wonAlready: _wonAlready,
    );

    canUndo.value = true;
  }

  void undoMove() {
    final previous = _previousState;

    if (previous == null || !canUndo.value) return;

    tiles.assignAll(previous.tiles);

    score.value = previous.score;
    _nextId = previous.nextId;

    hasWon.value = previous.hasWon;
    gameOver.value = previous.gameOver;
    _wonAlready = previous.wonAlready;

    _previousState = null;
    canUndo.value = false;
  }

  // ---------------------------------------
  // WIN / GAME OVER
  // ---------------------------------------

  void _checkGameStatus() {
    if (!_wonAlready &&
        tiles.any((tile) => tile.value >= 2048)) {
      _wonAlready = true;
      hasWon.value = true;
    }

    if (!_hasAvailableMoves()) {
      gameOver.value = true;
    }
  }

  bool _hasAvailableMoves() {
    if (tiles.length < 16) return true;

    final board = List.generate(
      4,
      (_) => List.filled(4, 0),
    );

    for (final tile in tiles) {
      board[tile.row][tile.col] = tile.value;
    }

    for (int row = 0; row < 4; row++) {
      for (int col = 0; col < 4; col++) {
        final value = board[row][col];

        if (row < 3 && value == board[row + 1][col]) {
          return true;
        }

        if (col < 3 && value == board[row][col + 1]) {
          return true;
        }
      }
    }

    return false;
  }

  void continueAfterWin() {
    hasWon.value = false;
  }
}