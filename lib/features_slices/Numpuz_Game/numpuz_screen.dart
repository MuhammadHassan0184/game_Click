import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:gameclick/features_slices/Numpuz_Game/Controller/numpuz_controller.dart';
import 'package:gameclick/features_slices/Numpuz_Game/Widgets/numpuz_board.dart';
import 'package:gameclick/features_slices/Numpuz_Game/Widgets/numpuz_controls.dart';
import 'package:gameclick/features_slices/Numpuz_Game/Widgets/numpuz_header.dart';
import 'package:gameclick/features_slices/Numpuz_Game/Widgets/numpuz_stats.dart';
import 'package:get/get.dart';

class NumpuzScreen extends StatelessWidget {
  NumpuzScreen({super.key});

  final NumpuzController controller = Get.put(NumpuzController());

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFF28180F),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/Polished_Golden_Walnut_Grain_bg.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0xFF1F1009).withValues(alpha: 0.40),
                const Color(0xFF211208).withValues(alpha: 0.78),
                const Color(0xFF180D07).withValues(alpha: 0.90),
              ],
            ),
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isLandscape =
                    constraints.maxWidth > constraints.maxHeight &&
                    constraints.maxWidth >= 640;

                final horizontalPadding = (screenWidth * 0.055).clamp(
                  16.0,
                  32.0,
                );

                if (isLandscape) {
                  return _buildLandscape(
                    context,
                    horizontalPadding,
                    constraints,
                  );
                }

                return _buildPortrait(
                  context,
                  horizontalPadding,
                  constraints.maxWidth,
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPortrait(
    BuildContext context,
    double horizontalPadding,
    double availableScreenWidth,
  ) {
    final boardSize = math.min(
      430.0,
      availableScreenWidth - horizontalPadding * 2,
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            12,
            horizontalPadding,
            24,
          ),
          child: Column(
            children: [
              NumpuzHeader(onBack: Get.back, onSettings: _showSettings),

              const SizedBox(height: 24),

              const Text(
                'SLIDE • SOLVE • WIN',
                style: TextStyle(
                  color: Color(0xFFE9C28D),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 3,
                ),
              ),

              const SizedBox(height: 18),

              NumpuzStats(controller: controller),

              const SizedBox(height: 25),

              SizedBox(
                width: boardSize,
                child: NumpuzBoard(controller: controller),
              ),

              const SizedBox(height: 25),

              _buildControls(),

              _buildHintMessage(),

              const SizedBox(height: 20),

              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.touch_app_rounded,
                    color: Color(0xFFE6B979),
                    size: 17,
                  ),
                  SizedBox(width: 7),
                  Text(
                    'Tap a tile next to the empty space to move it',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFFD7B995),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLandscape(
    BuildContext context,
    double horizontalPadding,
    BoxConstraints constraints,
  ) {
    final boardSize = math
        .min(
          430.0,
          math.min(
            constraints.maxHeight - 24,
            (constraints.maxWidth - horizontalPadding * 2 - 28) * 0.52,
          ),
        )
        .clamp(140.0, 430.0);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: 12,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 950),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  children: [
                    NumpuzHeader(onBack: Get.back, onSettings: _showSettings),
                    const SizedBox(height: 20),
                    const Text(
                      'SLIDE • SOLVE • WIN',
                      style: TextStyle(
                        color: Color(0xFFE9C28D),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 3,
                      ),
                    ),
                    const SizedBox(height: 20),
                    NumpuzStats(controller: controller),
                    const SizedBox(height: 20),
                    _buildControls(),
                    _buildHintMessage(),
                  ],
                ),
              ),
              const SizedBox(width: 28),
              SizedBox(
                width: boardSize,
                height: boardSize,
                child: NumpuzBoard(controller: controller),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Obx(
      () => NumpuzControls(
        onRestart: controller.restartGame,
        onShuffle: controller.shufflePuzzle,
        onHint: controller.showHint,
        hintsRemaining: controller.hintsRemaining.value,
      ),
    );
  }

  Widget _buildHintMessage() {
    return Obx(() {
      final message = controller.hintMessage.value;
      if (message.isEmpty) return const SizedBox.shrink();

      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF49301C).withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFD5A36A)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.lightbulb_rounded,
              color: Color(0xFFFFD38A),
              size: 19,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Color(0xFFFFE0B2),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  void _showSettings() {
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF402817),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Game Settings',
          style: TextStyle(
            color: Color(0xFFFFD99F),
            fontWeight: FontWeight.w900,
          ),
        ),
        content: Obx(
          () => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Tile sound',
                  style: TextStyle(color: Color(0xFFFFE0AE)),
                ),
                value: controller.soundEnabled.value,
                activeThumbColor: const Color(0xFFFFD99F),
                onChanged: controller.toggleSound,
              ),
              const SizedBox(height: 8),
              const Text(
                'Slide tiles into the empty space to arrange the numbers from 1 to 8.',
                style: TextStyle(color: Color(0xFFE2C7A5)),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: const Text(
              'CLOSE',
              style: TextStyle(
                color: Color(0xFFFFD99F),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
