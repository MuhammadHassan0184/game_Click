import 'package:flutter/material.dart';

class NumpuzControls extends StatelessWidget {
  final VoidCallback onRestart;
  final VoidCallback onShuffle;
  final VoidCallback onHint;
  final int hintsRemaining;

  const NumpuzControls({
    super.key,
    required this.onRestart,
    required this.onShuffle,
    required this.onHint,
    required this.hintsRemaining,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _controlButton(
            icon: Icons.refresh_rounded,
            label: 'RESTART',
            onTap: onRestart,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _controlButton(
            icon: Icons.shuffle_rounded,
            label: 'SHUFFLE',
            onTap: onShuffle,
            highlighted: true,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _controlButton(
            icon: Icons.lightbulb_rounded,
            label: 'HINT $hintsRemaining/3',
            onTap: onHint,
            enabled: hintsRemaining > 0,
          ),
        ),
      ],
    );
  }

  Widget _controlButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool highlighted = false,
    bool enabled = true,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(15),
        child: Ink(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: highlighted
                  ? const [
                      Color(0xFFE2B36B),
                      Color(0xFFAC6C35),
                    ]
                  : const [
                      Color(0xFF82512F),
                      Color(0xFF4A2D1C),
                    ],
            ),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: const Color(0xFFD5A36A),
              width: 1,
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 7,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Opacity(
            opacity: enabled ? 1 : 0.48,
            child: Column(
              children: [
                Icon(
                  icon,
                  color: highlighted
                      ? const Color(0xFF40230F)
                      : const Color(0xFFFFD9A4),
                  size: 22,
                ),
                const SizedBox(height: 5),
                FittedBox(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: highlighted
                          ? const Color(0xFF40230F)
                          : const Color(0xFFFFD9A4),
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}