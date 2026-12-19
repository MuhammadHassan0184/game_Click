import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  Map<String, Object> toJson() => {
    'tiles': tiles.map(_tileToJson).toList(),
    'score': score,
    'nextId': nextId,
    'hasWon': hasWon,
    'gameOver': gameOver,
    'wonAlready': wonAlready,
  };
}

class Game2048Controller extends GetxController {
  static const int boardSize = 4;
  static const String _progressKey = 'game_2048_progress_v1';

  final Random _random = Random();

  final RxList<Game2048TileModel> tiles = <Game2048TileModel>[].obs;

  final RxInt score = 0.obs;
  final RxInt bestScore = 0.obs;

  final RxBool hasWon = false.obs;
  final RxBool gameOver = false.obs;
  final RxBool canUndo = false.obs;

  int _nextId = 0;
  bool _wonAlready = false;

  _GameSnapshot? _previousState;
  final RxBool isLoading = true.obs;
  late final Future<void> _initialization;
  Future<void> _saveQueue = Future<void>.value();

  Future<void> get ready async {
    await _initialization;
    await _saveQueue;
  }

  @override
  void onInit() {
    super.onInit();
    _initialization = _loadProgress();
  }

  // ---------------------------------------
  // NEW GAME
  // ---------------------------------------

  void newGame() {
    if (isLoading.value) return;

    _resetGame();
    _queueProgressSave();
  }

  void _resetGame() {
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
    if (isLoading.value || gameOver.value || hasWon.value) return;

    final currentTiles = List<Game2048TileModel>.from(tiles);

    final Map<int, Game2048TileModel> board = {
      for (final tile in currentTiles) _positionKey(tile.row, tile.col): tile,
    };

    final List<Game2048TileModel> nextTiles = [];
    int gainedScore = 0;

    for (int line = 0; line < boardSize; line++) {
      final positions = _getLinePositions(direction, line);

      final lineTiles = positions
          .map((position) => board[_positionKey(position.$1, position.$2)])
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
            first.copyWith(value: mergedValue, row: target.$1, col: target.$2),
          );

          gainedScore += mergedValue;

          index += 2;
        } else {
          final target = positions[destination];

          nextTiles.add(first.copyWith(row: target.$1, col: target.$2));

          index++;
        }

        destination++;
      }
    }

    final bool changed = !_sameBoard(currentTiles, nextTiles);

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
    _queueProgressSave();
  }

  // ---------------------------------------
  // BOARD POSITIONS
  // ---------------------------------------

  int _positionKey(int row, int col) => row * 4 + col;

  List<(int, int)> _getLinePositions(MoveDirection direction, int line) {
    switch (direction) {
      case MoveDirection.left:
        return List.generate(4, (col) => (line, col));

      case MoveDirection.right:
        return List.generate(4, (index) => (line, 3 - index));

      case MoveDirection.up:
        return List.generate(4, (row) => (row, line));

      case MoveDirection.down:
        return List.generate(4, (index) => (3 - index, line));
    }
  }

  bool _sameBoard(
    List<Game2048TileModel> first,
    List<Game2048TileModel> second,
  ) {
    if (first.length != second.length) return false;

    final firstMap = {
      for (final tile in first) _positionKey(tile.row, tile.col): tile.value,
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

  void _spawnTileInto(List<Game2048TileModel> target) {
    final occupied = {
      for (final tile in target) _positionKey(tile.row, tile.col),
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

    final position = emptyPositions[_random.nextInt(emptyPositions.length)];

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
    if (isLoading.value) return;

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
    _queueProgressSave();
  }

  // ---------------------------------------
  // WIN / GAME OVER
  // ---------------------------------------

  void _checkGameStatus() {
    if (!_wonAlready && tiles.any((tile) => tile.value >= 2048)) {
      _wonAlready = true;
      hasWon.value = true;
    }

    if (!_hasAvailableMoves()) {
      gameOver.value = true;
    }
  }

  bool _hasAvailableMoves() {
    if (tiles.length < 16) return true;

    final board = List.generate(4, (_) => List.filled(4, 0));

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
    if (isLoading.value) return;
    hasWon.value = false;
    _queueProgressSave();
  }

  Future<void> _loadProgress() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final savedProgress = preferences.getString(_progressKey);

      if (savedProgress == null) {
        _resetGame();
        isLoading.value = false;
        _queueProgressSave();
        return;
      }

      _restoreProgress(jsonDecode(savedProgress));
    } catch (error, stackTrace) {
      _reportStorageError('load', error, stackTrace);
      _resetGame();
      _queueProgressSave();
    } finally {
      isLoading.value = false;
    }
  }

  void _restoreProgress(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Saved 2048 progress is not an object.');
    }

    final restoredTiles = _parseTiles(value['tiles']);
    final restoredScore = _readInt(value, 'score');
    final restoredBestScore = _readInt(value, 'bestScore');
    final restoredNextId = _readInt(value, 'nextId');
    final restoredHasWon = _readBool(value, 'hasWon');
    final restoredGameOver = _readBool(value, 'gameOver');
    final restoredWonAlready = _readBool(value, 'wonAlready');

    if (restoredScore < 0 ||
        restoredBestScore < restoredScore ||
        restoredNextId <=
            restoredTiles.fold<int>(
              -1,
              (highestId, tile) => max(highestId, tile.id),
            )) {
      throw const FormatException(
        'Saved 2048 progress has invalid scores or IDs.',
      );
    }

    final previous = value['previousState'];
    final restoredPreviousState = previous == null
        ? null
        : _parseSnapshot(previous);

    tiles.assignAll(restoredTiles);
    score.value = restoredScore;
    bestScore.value = restoredBestScore;
    _nextId = restoredNextId;
    hasWon.value = restoredHasWon;
    gameOver.value = restoredGameOver;
    _wonAlready = restoredWonAlready;
    _previousState = restoredPreviousState;
    canUndo.value = restoredPreviousState != null;
  }

  _GameSnapshot _parseSnapshot(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Saved 2048 undo state is invalid.');
    }

    final snapshotTiles = _parseTiles(value['tiles']);
    final snapshotScore = _readInt(value, 'score');
    final snapshotNextId = _readInt(value, 'nextId');

    if (snapshotScore < 0 ||
        snapshotNextId <=
            snapshotTiles.fold<int>(
              -1,
              (highestId, tile) => max(highestId, tile.id),
            )) {
      throw const FormatException('Saved 2048 undo state is invalid.');
    }

    return _GameSnapshot(
      tiles: snapshotTiles,
      score: snapshotScore,
      nextId: snapshotNextId,
      hasWon: _readBool(value, 'hasWon'),
      gameOver: _readBool(value, 'gameOver'),
      wonAlready: _readBool(value, 'wonAlready'),
    );
  }

  List<Game2048TileModel> _parseTiles(Object? value) {
    if (value is! List ||
        value.isEmpty ||
        value.length > boardSize * boardSize) {
      throw const FormatException('Saved 2048 board is invalid.');
    }

    final parsedTiles = <Game2048TileModel>[];
    final positions = <int>{};
    final ids = <int>{};

    for (final item in value) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Saved 2048 tile is invalid.');
      }

      final id = _readInt(item, 'id');
      final tileValue = _readInt(item, 'value');
      final row = _readInt(item, 'row');
      final col = _readInt(item, 'col');
      final position = _positionKey(row, col);

      if (id < 0 ||
          tileValue < 2 ||
          (tileValue & (tileValue - 1)) != 0 ||
          row < 0 ||
          row >= boardSize ||
          col < 0 ||
          col >= boardSize ||
          !ids.add(id) ||
          !positions.add(position)) {
        throw const FormatException('Saved 2048 tile is invalid.');
      }

      parsedTiles.add(
        Game2048TileModel(id: id, value: tileValue, row: row, col: col),
      );
    }

    return parsedTiles;
  }

  int _readInt(Map<String, dynamic> value, String key) {
    final field = value[key];
    if (field is! int) {
      throw FormatException('Saved 2048 field "$key" is invalid.');
    }
    return field;
  }

  bool _readBool(Map<String, dynamic> value, String key) {
    final field = value[key];
    if (field is! bool) {
      throw FormatException('Saved 2048 field "$key" is invalid.');
    }
    return field;
  }

  void _queueProgressSave() {
    final serializedProgress = jsonEncode({
      'tiles': tiles.map(_tileToJson).toList(),
      'score': score.value,
      'bestScore': bestScore.value,
      'nextId': _nextId,
      'hasWon': hasWon.value,
      'gameOver': gameOver.value,
      'wonAlready': _wonAlready,
      'previousState': _previousState?.toJson(),
    });

    _saveQueue = _saveQueue.then((_) => _writeProgress(serializedProgress));
  }

  Future<void> _writeProgress(String serializedProgress) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = await preferences.setString(
        _progressKey,
        serializedProgress,
      );
      if (!saved) {
        throw StateError('The 2048 progress was not written to local storage.');
      }
    } catch (error, stackTrace) {
      _reportStorageError('save', error, stackTrace);
    }
  }

  void _reportStorageError(String action, Object error, StackTrace stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: '2048',
        context: ErrorDescription('while trying to $action saved progress'),
      ),
    );

    if (Get.context != null) {
      Get.snackbar(
        'Progress unavailable',
        'Your 2048 progress could not be $action. Check device storage and try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}

Map<String, int> _tileToJson(Game2048TileModel tile) => {
  'id': tile.id,
  'value': tile.value,
  'row': tile.row,
  'col': tile.col,
};
