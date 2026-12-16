import 'package:flutter/material.dart';

class NumpuzTile extends StatelessWidget {
  final int number;
  final double size;
  final bool isHighlighted;
  final VoidCallback onTap;

  const NumpuzTile({
    super.key,
    required this.number,
    required this.size,
    required this.isHighlighted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(size * 0.13);

    return Semantics(
      button: true,
      label: 'Tile $number',
      hint: 'Move this tile into the empty space',
      onTap: onTap,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Material(
            color: Colors.transparent,
            borderRadius: borderRadius,
            child: InkWell(
              onTap: onTap,
              borderRadius: borderRadius,
              splashColor: const Color(0xFFFFF0C9).withValues(alpha: 0.4),
              highlightColor: const Color(0xFFFFF0C9).withValues(alpha: 0.15),
              child: Ink(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isHighlighted
                        ? const [
                            Color(0xFFFFE4A0),
                            Color(0xFFE8AD4E),
                            Color(0xFFC77B2C),
                          ]
                        : const [
                            Color(0xFFFFD99A),
                            Color(0xFFE8B36B),
                            Color(0xFFB9793D),
                          ],
                  ),
                  borderRadius: borderRadius,
                  border: Border.all(
                    color: isHighlighted
                        ? const Color(0xFFFFF0B5)
                        : const Color(0xFFFFE0A8),
                    width: isHighlighted ? 2.5 : 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.35),
                      blurRadius: size * 0.10,
                      offset: Offset(0, size * 0.07),
                    ),
                    BoxShadow(
                      color: const Color(0xFFFFE4B0).withValues(alpha: 0.30),
                      blurRadius: 5,
                      offset: const Offset(-2, -2),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: size * 0.09,
                      left: size * 0.12,
                      right: size * 0.12,
                      child: Container(
                        height: 1,
                        color: Colors.white.withValues(alpha: 0.35),
                      ),
                    ),
                    Center(
                      child: FittedBox(
                        child: Text(
                          '$number',
                          style: TextStyle(
                            fontSize: size * 0.48,
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFF633512),
                            shadows: [
                              Shadow(
                                color: Colors.white.withValues(alpha: 0.35),
                                offset: const Offset(1, 1),
                                blurRadius: 2,
                              ),
                              const Shadow(
                                color: Colors.black26,
                                offset: Offset(1, 2),
                                blurRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (isHighlighted)
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Icon(
                          Icons.lightbulb_rounded,
                          color: const Color(0xFFFFF5CE),
                          size: size * 0.19,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
