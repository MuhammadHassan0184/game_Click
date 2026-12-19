import 'package:flutter_test/flutter_test.dart';
import 'package:gameclick/features_slices/Game_2048_Puzzle/Controller/game_2048_controller.dart';
import 'package:gameclick/features_slices/Game_2048_Puzzle/Model/game_2048_model.dart';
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
    'restores the current game, best score, and undo state locally',
    () async {
      final controller = Get.put(Game2048Controller());
      await controller.ready;

      controller.tiles.assignAll([
        const Game2048TileModel(id: 0, value: 2, row: 0, col: 2),
        const Game2048TileModel(id: 1, value: 2, row: 0, col: 3),
      ]);
      controller.move(MoveDirection.left);
      await controller.ready;

      final savedTiles = controller.tiles
          .map((tile) => (tile.id, tile.value, tile.row, tile.col))
          .toList();
      expect(controller.score.value, 4);
      expect(controller.bestScore.value, 4);
      expect(controller.canUndo.value, isTrue);

      Get.delete<Game2048Controller>();
      final restoredController = Get.put(Game2048Controller());
      await restoredController.ready;

      expect(
        restoredController.tiles
            .map((tile) => (tile.id, tile.value, tile.row, tile.col))
            .toList(),
        savedTiles,
      );
      expect(restoredController.score.value, 4);
      expect(restoredController.bestScore.value, 4);
      expect(restoredController.canUndo.value, isTrue);

      restoredController.undoMove();
      await restoredController.ready;
      expect(restoredController.score.value, 0);
      expect(restoredController.bestScore.value, 4);
    },
  );
}
