import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';
import 'highlighter_text.dart';

/// 顶部置顶区：拖起便签时出现虚线框，松手把便签贴进来。
class PinZone extends StatelessWidget {
  const PinZone({
    super.key,
    required this.notes,
    required this.dragging,
    required this.hovering,
  });

  final List<Widget> notes;
  final bool dragging;
  final bool hovering;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final visible = dragging || notes.isNotEmpty;

    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: !visible
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(bottom: Insets.x2),
              child: DashedBox(
                radius: Radii.card,
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                color: hovering
                    ? c.brand
                    : c.brand.withValues(alpha: dragging ? 0.55 : 0.28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 2, bottom: 6),
                      child: Row(
                        children: [
                          Icon(
                            Icons.push_pin_outlined,
                            size: 13,
                            color: hovering ? c.brand : c.textTertiary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            dragging ? '置顶（松手贴到这里）' : '置顶',
                            style: TextStyle(
                              fontSize: 11,
                              color: hovering ? c.brand : c.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (notes.isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: notes,
                      ),
                    if (notes.isEmpty && dragging)
                      Padding(
                        padding:
                            const EdgeInsets.symmetric(vertical: Insets.x4),
                        child: Text(
                          '把便签拖到虚线框里，它就钉在最上面',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: c.textTertiary),
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}
