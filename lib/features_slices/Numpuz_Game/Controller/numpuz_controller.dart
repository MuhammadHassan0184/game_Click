import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NumpuzController extends GetxController {
  static const int maxHintsPerGame = 3;
  static const int _savedLevelKeyVersion = 1;
  static const String _savedLevelKey = 'numpuz_level_v$_savedLevelKeyVersion';
  static const int _baseShuffleMoves = 180;
  static const int _shuffleMovesPerLevel = 8;
  static const int _maximumShuffleMoves = 300;

  final RxList<int> tiles = <int>[].obs;

  final RxInt level = 1.obs;
  final RxInt moves = 0.obs;
  final RxInt elapsedSeconds = 0.obs;
  final RxInt highlightedTile = (-1).obs;
  final RxInt hintsRemaining = maxHintsPerGame.obs;
  final RxString hintMessage = ''.obs;

  final RxBool isLoading = true.obs;
  final RxBool isGameWon = false.obs;
  final RxBool isGameStarted = false.obs;
  final RxBool soundEnabled = true.obs;

  final Random _random = Random();

  Timer? _gameTimer;
  Timer? _winDialogTimer;

  bool _showingWinDialog = false;
  List<int> _startingBoard = const [];

  static const List<int> solvedBoard = [1, 2, 3, 4, 5, 6, 7, 8, 0];

  late final Future<void> _initialization;

  Future<void> get ready => _initialization;

  @override
  void onInit() {
    super.onInit();
    tiles.assignAll(solvedBoard);
    _initialization = _initializeGame();
  }

  @override
  void onClose() {
    _gameTimer?.cancel();
    _winDialogTimer?.cancel();
    super.onClose();
  }

  String get formattedTime {
    final minutes = elapsedSeconds.value ~/ 60;
    final seconds = elapsedSeconds.value % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  int get shuffleMoveCount {
    final levelBonus = min(level.value - 1, 15) * _shuffleMovesPerLevel;
    return min(_baseShuffleMoves + levelBonus, _maximumShuffleMoves);
  }

  Future<void> _initializeGame() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final savedLevel = preferences.getInt(_savedLevelKey);
      if (savedLevel != null && savedLevel > 0) {
        level.value = savedLevel;
      }
    } catch (error, stackTrace) {
      _showProgressError('load', error, stackTrace);
    }

    isLoading.value = false;
    shufflePuzzle();
  }

  Future<void> _saveLevel() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = await preferences.setInt(_savedLevelKey, level.value);
      if (!saved) {
        throw StateError('The level was not written to local storage.');
      }
    } catch (error, stackTrace) {
      _showProgressError('save', error, stackTrace);
    }
  }

  void _showProgressError(String action, Object error, StackTrace stackTrace) {
    final pastTense = action == 'load' ? 'loaded' : 'saved';
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'Numpuz',
        context: ErrorDescription('while trying to $action saved progress'),
      ),
    );
    if (Get.context != null) {
      Get.snackbar(
        'Progress unavailable',
        'Your Numpuz level could not be $pastTense. Check device storage and try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  bool get isSolved {
    if (tiles.length != 9) return false;

    for (int i = 0; i < 9; i++) {
      if (tiles[i] != solvedBoard[i]) return false;
    }

    return true;
  }

  void _startTimer() {
    _gameTimer?.cancel();

    _gameTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!isGameWon.value && isGameStarted.value) {
        elapsedSeconds.value++;
      }
    });
  }

  void _stopTimer() {
    _gameTimer?.cancel();
    _gameTimer = null;
  }

  void _resetStats() {
    moves.value = 0;
    elapsedSeconds.value = 0;
    highlightedTile.value = -1;
    hintsRemaining.value = maxHintsPerGame;
    hintMessage.value = '';
    isGameWon.value = false;
    isGameStarted.value = false;
    _showingWinDialog = false;

    _winDialogTimer?.cancel();
    _stopTimer();
  }

  // Shuffle using legal movements, so the puzzle is always solvable.
  void shufflePuzzle() {
    if (isLoading.value) return;
    _resetStats();

    tiles.assignAll(solvedBoard);

    int previousEmptyIndex = -1;

    for (int i = 0; i < shuffleMoveCount; i++) {
      final emptyIndex = tiles.indexOf(0);
      final neighbors = _getNeighbors(emptyIndex);

      final availableMoves = neighbors
          .where((index) => index != previousEmptyIndex)
          .toList();

      final choices = availableMoves.isEmpty ? neighbors : availableMoves;

      final nextIndex = choices[_random.nextInt(choices.length)];

      tiles[emptyIndex] = tiles[nextIndex];
      tiles[nextIndex] = 0;

      previousEmptyIndex = emptyIndex;
    }

    // Guarantee that shuffle never leaves the board solved.
    if (isSolved) {
      final emptyIndex = tiles.indexOf(0);
      final neighbors = _getNeighbors(emptyIndex);
      final nextIndex = neighbors.first;

      tiles[emptyIndex] = tiles[nextIndex];
      tiles[nextIndex] = 0;
    }

    _startingBoard = List<int>.of(tiles);
  }

  List<int> _getNeighbors(int index) {
    final row = index ~/ 3;
    final column = index % 3;

    final neighbors = <int>[];

    if (row > 0) neighbors.add(index - 3);
    if (row < 2) neighbors.add(index + 3);
    if (column > 0) neighbors.add(index - 1);
    if (column < 2) neighbors.add(index + 1);

    return neighbors;
  }

  bool _canMove(int index) {
    final emptyIndex = tiles.indexOf(0);

    return _getNeighbors(emptyIndex).contains(index);
  }

  void moveTile(int index) {
    if (isLoading.value) return;
    if (isGameWon.value) return;
    if (index < 0 || index >= tiles.length) return;
    if (tiles[index] == 0) return;
    if (!_canMove(index)) return;

    final emptyIndex = tiles.indexOf(0);

    final selectedTile = tiles[index];

    tiles[index] = 0;
    tiles[emptyIndex] = selectedTile;

    moves.value++;
    if (!isGameStarted.value) {
      isGameStarted.value = true;
      _startTimer();
    }
    highlightedTile.value = -1;
    hintMessage.value = '';
    if (soundEnabled.value) {
      SystemSound.play(SystemSoundType.click);
    }

    if (isSolved) {
      _completeGame();
    }
  }

  void restartGame() {
    if (isLoading.value) return;
    if (_startingBoard.isEmpty) {
      shufflePuzzle();
      return;
    }

    _resetStats();
    tiles.assignAll(_startingBoard);
  }

  void toggleSound(bool enabled) => soundEnabled.value = enabled;

  void showHint() {
    if (isLoading.value) return;
    if (isGameWon.value) return;
    if (hintsRemaining.value == 0) {
      hintMessage.value =
          'You have used all $maxHintsPerGame hints for this game.';
      return;
    }
    if (isSolved) return;

    final nextMove = _findOptimalHint(tiles);
    if (nextMove == null || nextMove < 0) return;

    hintsRemaining.value--;
    highlightedTile.value = nextMove;
    hintMessage.value =
        'Slide tile ${tiles[nextMove]} into the empty space to get closer to the solution.';
  }

  int? _findOptimalHint(List<int> board) {
    if (board.length != 9) return null;

    final emptyIndex = board.indexOf(0);
    if (emptyIndex == -1) return null;

    final startingCode = _encodeBoard(board);
    final goalCode = _encodeBoard(solvedBoard);
    final openSet = _PuzzleSearchHeap();
    final bestMoves = <int, int>{startingCode: 0};

    openSet.add(
      _PuzzleSearchNode(
        code: startingCode,
        emptyIndex: emptyIndex,
        moves: 0,
        heuristic: _manhattanDistance(board),
        firstMoveIndex: -1,
      ),
    );

    while (openSet.isNotEmpty) {
      final current = openSet.removeFirst();
      if (bestMoves[current.code] != current.moves) continue;
      if (current.code == goalCode) return current.firstMoveIndex;

      for (final neighbor in _getNeighbors(current.emptyIndex)) {
        final shift = neighbor * 4;
        final tile = (current.code >> shift) & 0xF;
        final nextCode =
            current.code - (tile << shift) + (tile << (current.emptyIndex * 4));
        final nextMoves = current.moves + 1;
        final knownMoves = bestMoves[nextCode];

        if (knownMoves != null && knownMoves <= nextMoves) continue;

        bestMoves[nextCode] = nextMoves;

        final targetIndex = tile - 1;
        final oldDistance =
            (neighbor ~/ 3 - targetIndex ~/ 3).abs() +
            (neighbor % 3 - targetIndex % 3).abs();
        final newDistance =
            (current.emptyIndex ~/ 3 - targetIndex ~/ 3).abs() +
            (current.emptyIndex % 3 - targetIndex % 3).abs();

        openSet.add(
          _PuzzleSearchNode(
            code: nextCode,
            emptyIndex: neighbor,
            moves: nextMoves,
            heuristic: current.heuristic - oldDistance + newDistance,
            firstMoveIndex: current.moves == 0
                ? neighbor
                : current.firstMoveIndex,
          ),
        );
      }
    }

    return null;
  }

  int _encodeBoard(List<int> board) {
    var code = 0;
    for (var index = 0; index < board.length; index++) {
      code |= board[index] << (index * 4);
    }
    return code;
  }

  int _manhattanDistance(List<int> board) {
    var distance = 0;
    for (var index = 0; index < board.length; index++) {
      final tile = board[index];
      if (tile == 0) continue;
      final targetIndex = tile - 1;
      distance +=
          (index ~/ 3 - targetIndex ~/ 3).abs() +
          (index % 3 - targetIndex % 3).abs();
    }
    return distance;
  }

  void _completeGame() {
    if (isGameWon.value) return;

    isGameWon.value = true;
    _stopTimer();
    level.value++;
    _saveLevel();

    if (_showingWinDialog) return;

    _showingWinDialog = true;

    _winDialogTimer = Timer(const Duration(milliseconds: 450), () {
      _winDialogTimer = null;
      if (isClosed) return;

      Get.dialog(_buildWinDialog(), barrierDismissible: false);
    });
  }

  Widget _buildWinDialog() {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28),
      child: Container(
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: const Color(0xFF382313),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: const Color(0xFFD9A65B), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 25,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.emoji_events_rounded,
              size: 65,
              color: Color(0xFFFFD36A),
            ),
            const SizedBox(height: 15),
            const Text(
              'PUZZLE COMPLETED!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFFFFD58B),
                fontSize: 21,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Level ${level.value - 1} complete! Level ${level.value} unlocked.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFFF3DCC0), fontSize: 14),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _winStat('LEVEL', '${level.value - 1}'),
                _winStat('MOVES', '${moves.value}'),
                _winStat('TIME', formattedTime),
              ],
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Get.back();
                  shufflePuzzle();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD69B4D),
                  foregroundColor: const Color(0xFF2D1B0F),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  'PLAY AGAIN',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Get.back();
                Get.back();
              },
              child: const Text(
                'Back to Games',
                style: TextStyle(
                  color: Color(0xFFE4C49C),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _winStat(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFFC8A77D),
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 21,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _PuzzleSearchNode {
  const _PuzzleSearchNode({
    required this.code,
    required this.emptyIndex,
    required this.moves,
    required this.heuristic,
    required this.firstMoveIndex,
  });

  final int code;
  final int emptyIndex;
  final int moves;
  final int heuristic;
  final int firstMoveIndex;

  int get score => moves + heuristic;
}

class _PuzzleSearchHeap {
  final List<_PuzzleSearchNode> _nodes = [];

  bool get isNotEmpty => _nodes.isNotEmpty;

  void add(_PuzzleSearchNode node) {
    _nodes.add(node);
    var childIndex = _nodes.length - 1;

    while (childIndex > 0) {
      final parentIndex = (childIndex - 1) ~/ 2;
      if (_compare(_nodes[parentIndex], node) <= 0) break;

      _nodes[childIndex] = _nodes[parentIndex];
      childIndex = parentIndex;
    }

    _nodes[childIndex] = node;
  }

  _PuzzleSearchNode removeFirst() {
    final first = _nodes.first;
    final last = _nodes.removeLast();
    if (_nodes.isEmpty) return first;

    var parentIndex = 0;
    while (true) {
      final leftIndex = parentIndex * 2 + 1;
      if (leftIndex >= _nodes.length) break;

      final rightIndex = leftIndex + 1;
      final childIndex =
          rightIndex < _nodes.length &&
              _compare(_nodes[rightIndex], _nodes[leftIndex]) < 0
          ? rightIndex
          : leftIndex;

      if (_compare(last, _nodes[childIndex]) <= 0) break;

      _nodes[parentIndex] = _nodes[childIndex];
      parentIndex = childIndex;
    }

    _nodes[parentIndex] = last;
    return first;
  }

  int _compare(_PuzzleSearchNode left, _PuzzleSearchNode right) {
    final scoreComparison = left.score.compareTo(right.score);
    if (scoreComparison != 0) return scoreComparison;
    return left.heuristic.compareTo(right.heuristic);
  }
}
