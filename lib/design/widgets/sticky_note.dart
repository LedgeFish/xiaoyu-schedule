import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';

/// 便签纸：一点倾斜、一点纸影、一道胶带。
class StickyNote extends StatelessWidget {
  const StickyNote({
    super.key,
    required this.seed,
    required this.child,
    this.lifted = false,
  });

  final String seed;
  final Widget child;

  /// 拖拽或撕走时抬起：阴影更大、倾斜更明显。
  final bool lifted;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final paper = NotePaper.of(seed, Theme.of(context).brightness);
    final tilt = (seed.hashCode % 7 - 3) * 0.0035;

    return Transform.rotate(
      angle: lifted ? tilt + 0.012 : tilt,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: BoxDecoration(
              color: paper,
              borderRadius: BorderRadius.circular(Radii.card),
              border: Border.all(
                color: c.border.withValues(alpha: dark ? 0.9 : 0.7),
                width: 0.8,
              ),
              boxShadow: lifted
                  ? [
                      BoxShadow(
                        color: c.brand.withValues(alpha: 0.16),
                        blurRadius: 26,
                        offset: const Offset(0, 14),
                      ),
                      BoxShadow(
                        color:
                            Colors.black.withValues(alpha: dark ? 0.3 : 0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: c.brand.withValues(alpha: dark ? 0.10 : 0.07),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                      BoxShadow(
                        color:
                            Colors.black.withValues(alpha: dark ? 0.22 : 0.03),
                        blurRadius: 2,
                        offset: const Offset(0, 1),
                      ),
                    ],
            ),
            child: child,
          ),
          // 胶带
          Positioned(
            top: -6,
            left: 0,
            right: 0,
            child: Center(
              child: Transform.rotate(
                angle: -0.05,
                child: Container(
                  width: 46,
                  height: 13,
                  decoration: BoxDecoration(
                    color: dark
                        ? Colors.white.withValues(alpha: 0.10)
                        : const Color(0xFFEAF1FF).withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(2),
                    border: Border.all(
                      color: c.border.withValues(alpha: dark ? 0.5 : 0.9),
                      width: 0.6,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 撕走时的锯齿线（两条 clip 共用同一组折点）。
List<double> jaggedFractions(String seed) {
  final random = math.Random(seed.hashCode);
  const count = 7;
  return <double>[
    for (var i = 0; i < count; i++) 0.5 + (random.nextDouble() - 0.5) * 0.12,
  ];
}
