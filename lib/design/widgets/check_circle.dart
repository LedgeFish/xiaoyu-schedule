import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';

/// 卡片右侧的完成圆圈。热区 48dp，视觉直径 26dp。
class CheckCircle extends StatelessWidget {
  const CheckCircle({
    super.key,
    required this.done,
    required this.onTap,
    this.semanticLabel,
  });

  final bool done;
  final VoidCallback onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      toggled: done,
      label: semanticLabel ?? (done ? '已完成' : '标记完成'),
      child: SizedBox(
        width: 48,
        height: 48,
        child: InkResponse(
          onTap: onTap,
          radius: 24,
          containedInkWell: true,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? c.brand : Colors.transparent,
                border: Border.all(
                  color: done ? c.brand : c.border,
                  width: 1.6,
                ),
              ),
              child: done
                  ? Icon(Icons.check_rounded, size: 17, color: c.card)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
