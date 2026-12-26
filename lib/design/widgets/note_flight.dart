import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';

/// 把一张便签从左向右卷成纸卷，再飞进归档按钮。
Future<void> runNoteFlight({
  required BuildContext context,
  required Widget note,
  required Rect source,
  required Rect target,
  required String seed,
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  final completer = Completer<void>();
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _NoteFlight(
      note: note,
      source: source,
      target: target,
      seed: seed,
      onDone: () {
        if (entry.mounted) entry.remove();
        if (!completer.isCompleted) completer.complete();
      },
    ),
  );
  overlay.insert(entry);
  return completer.future;
}

class _NoteFlight extends StatefulWidget {
  const _NoteFlight({
    required this.note,
    required this.source,
    required this.target,
    required this.seed,
    required this.onDone,
  });

  final Widget note;
  final Rect source;
  final Rect target;
  final String seed;
  final VoidCallback onDone;

  @override
  State<_NoteFlight> createState() => _NoteFlightState();
}

class _NoteFlightState extends State<_NoteFlight>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 940),
  );

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((status) {
      if (status == AnimationStatus.completed) widget.onDone();
    });
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double _phase(double begin, double end) {
    final t = _c.value;
    if (t <= begin) return 0;
    if (t >= end) return 1;
    return Curves.easeInOutCubic.transform((t - begin) / (end - begin));
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.source.width;
    final h = widget.source.height;
    final paper = NotePaper.of(widget.seed, Theme.of(context).brightness);
    final dark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final roll = _phase(0, 0.42);
        final fly = _phase(0.42, 0.92);
        final fade = _phase(0.92, 1);

        // 纸面：右端固定，左端被卷进去
        final paperWidth = w * (1 - roll);
        final paperRect = Rect.fromLTWH(
          widget.source.left + (w - paperWidth),
          widget.source.top,
          paperWidth,
          h,
        );

        // 纸卷：从上到下都卷在一起，直径随进度变粗
        var rollD = 8 + 18 * roll;
        var rollH = h * (1 - 0.12 * roll);
        var center = Offset(paperRect.left, widget.source.top + h / 2);

        center = Offset.lerp(center, widget.target.center, fly)!;
        rollD = rollD + (5 - rollD) * fly;
        rollH = rollH + (8 - rollH) * fly;

        return IgnorePointer(
          child: Opacity(
            opacity: 1 - fade,
            child: Stack(
              children: [
                if (paperWidth > 0.5)
                  Positioned.fromRect(
                    rect: paperRect,
                    child: ClipRRect(
                      borderRadius: BorderRadius.horizontal(
                        left: Radius.circular(rollD / 2),
                      ),
                      child: OverflowBox(
                        alignment: Alignment.centerRight,
                        minWidth: w,
                        maxWidth: w,
                        minHeight: h,
                        maxHeight: h,
                        child: Material(
                          type: MaterialType.transparency,
                          child: widget.note,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  left: center.dx - rollD / 2,
                  top: center.dy - rollH / 2,
                  width: rollD,
                  height: rollH,
                  child: Transform.rotate(
                    angle: 0.9 * fly,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(rollD / 2),
                        gradient: LinearGradient(
                          colors: <Color>[
                            paper,
                            Color.lerp(paper, const Color(0xFF9DB6DE), 0.55)!,
                            paper,
                          ],
                          stops: const <double>[0, 0.45, 1],
                        ),
                        border: Border.all(
                          color: dark
                              ? Colors.white.withValues(alpha: 0.10)
                              : const Color(0xFFB9CBE8).withValues(alpha: 0.55),
                          width: 0.6,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: dark ? 0.35 : 0.10,
                            ),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
