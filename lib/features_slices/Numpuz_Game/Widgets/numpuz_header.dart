import 'package:flutter/material.dart';

class NumpuzHeader extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onSettings;

  const NumpuzHeader({
    super.key,
    required this.onBack,
    required this.onSettings,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _woodButton(
          icon: Icons.arrow_back_rounded,
          onTap: onBack,
        ),
        const SizedBox(width: 13),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'NUMPUZ',
                style: TextStyle(
                  color: Color(0xFFFFD38A),
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              Text(
                'CLASSIC PUZZLE',
                style: TextStyle(
                  color: Color(0xFFD7B48A),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),
        // _woodButton(
        //   icon: Icons.settings_rounded,
        //   onTap: onSettings,
        // ),
      ],
    );
  }

  Widget _woodButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Ink(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF966037),
                Color(0xFF57331F),
              ],
            ),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: const Color(0xFFD5A56B),
              width: 1,
            ),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            icon,
            color: const Color(0xFFFFE0AE),
            size: 22,
          ),
        ),
      ),
    );
  }
}