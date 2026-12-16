import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class NumpuzController extends GetxController {
  final RxList<int> tiles = <int>[].obs;

  final RxInt moves = 0.obs;
  final RxInt elapsedSeconds = 0.obs;
  final RxInt highlightedTile = (-1).obs;

  final RxBool isGameWon = false.obs;
  final RxBool isGameStarted = false.obs;
  final RxBool soundEnabled = true.obs;

  final Random _random = Random();

  Timer? _gameTimer;
  Timer? _hintTimer;

  bool _showingWinDialog = false;
  List<int> _startingBoard = const [];

  static const List<int> solvedBoard = [
    1, 2, 3,
    4, 5, 6,
    7, 8, 0,
  ];

  @override
  void onInit() {
    super.onInit();
    shufflePuzzle();
  }

  @override
  void onClose() {
    _gameTimer?.cancel();
    _hintTimer?.cancel();
    super.onClose();
  }

  String get formattedTime {
    final minutes = elapsedSeconds.value ~/ 60;
    final seconds = elapsedSeconds.value % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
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

    _gameTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) {
        if (!isGameWon.value && isGameStarted.value) {
          elapsedSeconds.value++;
        }
      },
    );
  }

  void _stopTimer() {
    _gameTimer?.cancel();
    _gameTimer = null;
  }

  void _resetStats() {
    moves.value = 0;
    elapsedSeconds.value = 0;
    highlightedTile.value = -1;
    isGameWon.value = false;
    isGameStarted.value = false;
    _showingWinDialog = false;

    _hintTimer?.cancel();
    _stopTimer();
  }

  // Shuffle using legal movements, so the puzzle is always solvable.
  void shufflePuzzle() {
    _resetStats();

    tiles.assignAll(solvedBoard);

    int previousEmptyIndex = -1;

    for (int i = 0; i < 180; i++) {
      final emptyIndex = tiles.indexOf(0);
      final neighbors = _getNeighbors(emptyIndex);

      final availableMoves = neighbors
          .where((index) => index != previousEmptyIndex)
          .toList();

      final choices =
          availableMoves.isEmpty ? neighbors : availableMoves;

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
    isGameStarted.value = true;
    _startTimer();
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
    if (isGameWon.value) return;
    if (index < 0 || index >= tiles.length) return;
    if (tiles[index] == 0) return;
    if (!_canMove(index)) return;

    final emptyIndex = tiles.indexOf(0);

    final selectedTile = tiles[index];

    tiles[index] = 0;
    tiles[emptyIndex] = selectedTile;

    moves.value++;
    highlightedTile.value = -1;

    _hintTimer?.cancel();
    if (soundEnabled.value) {
      SystemSound.play(SystemSoundType.click);
    }

    if (isSolved) {
      _completeGame();
    }
  }

  void restartGame() {
    if (_startingBoard.isEmpty) {
      shufflePuzzle();
      return;
    }

    _resetStats();
    tiles.assignAll(_startingBoard);
    isGameStarted.value = true;
    _startTimer();
  }

  void toggleSound(bool enabled) => soundEnabled.value = enabled;

  void showHint() {
    if (isGameWon.value) return;

    _hintTimer?.cancel();

    final emptyIndex = tiles.indexOf(0);
    final neighbors = _getNeighbors(emptyIndex);

    if (neighbors.isEmpty) return;

    int bestIndex = neighbors.first;
    int bestScore = 1 << 30;

    for (final index in neighbors) {
      final candidate = List<int>.of(tiles);
      candidate[emptyIndex] = candidate[index];
      candidate[index] = 0;

      var score = 0;
      for (var position = 0; position < candidate.length; position++) {
        final tile = candidate[position];
        if (tile == 0) continue;

        final target = tile - 1;
        score += (position ~/ 3 - target ~/ 3).abs() +
            (position % 3 - target % 3).abs();
      }

      if (score < bestScore) {
        bestScore = score;
        bestIndex = index;
      }
    }

    highlightedTile.value = bestIndex;

    _hintTimer = Timer(
      const Duration(seconds: 2),
      () {
        highlightedTile.value = -1;
      },
    );
  }

  void _completeGame() {
    isGameWon.value = true;
    _stopTimer();

    if (_showingWinDialog) return;

    _showingWinDialog = true;

    Future.delayed(
      const Duration(milliseconds: 450),
      () {
        if (isClosed) return;

        Get.dialog(
          _buildWinDialog(),
          barrierDismissible: false,
        );
      },
    );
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
          border: Border.all(
            color: const Color(0xFFD9A65B),
            width: 1.5,
          ),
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
            const Text(
              'Excellent work! You solved the puzzle.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFFF3DCC0),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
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
