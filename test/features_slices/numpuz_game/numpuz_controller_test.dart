import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gameclick/features_slices/Numpuz_Game/Controller/numpuz_controller.dart';
import 'package:gameclick/features_slices/Numpuz_Game/Widgets/numpuz_board.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() {
    Get.reset();
  });

  test(
    'only adjacent tiles move and the clock starts with the first move',
    () async {
      final controller = Get.put(NumpuzController());
      await controller.ready;
      final emptyIndex = controller.tiles.indexOf(0);
      final legalIndex = _neighbors(emptyIndex).first;
      final originalBoard = List<int>.of(controller.tiles);

      expect(controller.isGameStarted.value, isFalse);
      controller.moveTile(legalIndex);

      expect(controller.tiles[emptyIndex], originalBoard[legalIndex]);
      expect(controller.tiles[legalIndex], 0);
      expect(controller.moves.value, 1);
      expect(controller.isGameStarted.value, isTrue);

      final boardAfterMove = List<int>.of(controller.tiles);
      final newEmptyIndex = controller.tiles.indexOf(0);
      final illegalIndex = List<int>.generate(9, (index) => index).firstWhere(
        (index) =>
            index != newEmptyIndex &&
            !_neighbors(newEmptyIndex).contains(index),
      );

      controller.moveTile(illegalIndex);

      expect(controller.tiles, boardAfterMove);
      expect(controller.moves.value, 1);
    },
  );

  test('restart restores the shuffled board and resets its stats', () async {
    final controller = Get.put(NumpuzController());
    await controller.ready;
    _expectRestartResetsGame(controller);
  });

  test(
    'saved level loads and increases shuffle difficulty gradually',
    () async {
      SharedPreferences.setMockInitialValues({'numpuz_level_v1': 5});
      final controller = Get.put(NumpuzController());

      await controller.ready;

      expect(controller.level.value, 5);
      expect(controller.shuffleMoveCount, 212);

      controller.level.value = 6;
      expect(controller.shuffleMoveCount, 220);
      expect(controller.isLoading.value, isFalse);
    },
  );

  test('winning advances and persists the next level', () async {
    final controller = Get.put(NumpuzController());
    await controller.ready;
    controller.tiles.assignAll([1, 2, 3, 4, 5, 6, 7, 0, 8]);

    controller.moveTile(8);
    await Future<void>.delayed(Duration.zero);

    expect(controller.isGameWon.value, isTrue);
    expect(controller.level.value, 2);
    expect(
      (await SharedPreferences.getInstance()).getInt('numpuz_level_v1'),
      2,
    );
    Get.delete<NumpuzController>();

    final reopenedController = Get.put(NumpuzController());
    await reopenedController.ready;
    expect(reopenedController.level.value, 2);
  });

  test('shuffle difficulty has a reasonable upper bound', () async {
    final controller = Get.put(NumpuzController());
    await controller.ready;
    controller.level.value = 100;

    expect(controller.shuffleMoveCount, 300);
  });

  test('restarting does not change the current level', () async {
    final controller = Get.put(NumpuzController());
    await controller.ready;
    controller.level.value = 4;
    controller.restartGame();

    expect(controller.level.value, 4);
  });

  test(
    'hint recommends an optimal move instead of a misleading move',
    () async {
      final controller = Get.put(NumpuzController());
      await controller.ready;
      controller.tiles.assignAll([1, 5, 2, 4, 3, 0, 7, 8, 6]);
      final originalBoard = List<int>.of(controller.tiles);

      controller.showHint();

      expect(controller.highlightedTile.value, 4);
      expect(controller.hintsRemaining.value, 2);
      expect(controller.hintMessage.value, contains('tile 3'));
      expect(controller.tiles, originalBoard);
    },
  );

  test(
    'hints stop after three uses and restart restores the allowance',
    () async {
      final controller = Get.put(NumpuzController());
      await controller.ready;
      controller.tiles.assignAll([1, 2, 3, 4, 5, 6, 0, 7, 8]);

      controller.showHint();
      controller.showHint();
      controller.showHint();
      controller.showHint();

      expect(controller.hintsRemaining.value, 0);
      expect(controller.highlightedTile.value, 7);
      expect(controller.hintMessage.value, contains('all 3 hints'));

      controller.restartGame();

      expect(controller.hintsRemaining.value, 3);
      expect(controller.hintMessage.value, isEmpty);
    },
  );

  testWidgets('board taps move the selected adjacent tile', (tester) async {
    final controller = Get.put(NumpuzController());
    await controller.ready;
    final emptyIndex = controller.tiles.indexOf(0);
    final legalIndex = _neighbors(emptyIndex).first;
    final number = controller.tiles[legalIndex];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 320,
              child: NumpuzBoard(controller: controller),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('$number'));
    await tester.pumpAndSettle();

    expect(controller.tiles[legalIndex], 0);
    expect(controller.moves.value, 1);
    Get.delete<NumpuzController>();
  });
}

void _expectRestartResetsGame(NumpuzController controller) {
  final startingBoard = List<int>.of(controller.tiles);

  controller.moveTile(_neighbors(controller.tiles.indexOf(0)).first);
  controller.restartGame();

  expect(controller.tiles, startingBoard);
  expect(controller.moves.value, 0);
  expect(controller.elapsedSeconds.value, 0);
  expect(controller.isGameStarted.value, isFalse);
  expect(controller.isGameWon.value, isFalse);
}

List<int> _neighbors(int index) {
  final row = index ~/ 3;
  final column = index % 3;
  return [
    if (row > 0) index - 3,
    if (row < 2) index + 3,
    if (column > 0) index - 1,
    if (column < 2) index + 1,
  ];
}
