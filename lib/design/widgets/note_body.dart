import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';
import '../../core/time_format.dart';
import '../../data/db/app_database.dart';
import 'check_circle.dart';
import 'highlighter_text.dart';

/// 便签的纸面内容。列表里的卡片、拖拽时的浮层、撕走飞行都用这一份，保证视觉一致。
class NoteBody extends StatelessWidget {
  const NoteBody({
    super.key,
    required this.event,
    required this.done,
    required this.hasConflict,
    required this.now,
    this.highlighted = false,
    this.onTap,
    this.onComplete,
  });

  final Event event;
  final bool done;
  final bool hasConflict;
  final DateTime now;
  final bool highlighted;
  final VoidCallback? onTap;
  final VoidCallback? onComplete;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final past = event.endAt.isBefore(now);
    final titleColor =
        done ? c.textTertiary : (past ? c.textSecondary : c.textPrimary);

    final content = Padding(
      padding: const EdgeInsets.fromLTRB(Insets.x3, Insets.x5, 0, Insets.x3),
      child: Row(
        children: [
          SizedBox(
            width: 62,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    friendlyTime(event.startAt),
                    style: TextStyle(
                      fontSize: 14,
                      height: 20 / 14,
                      fontWeight: FontWeight.w700,
                      color: done
                          ? c.textTertiary
                          : (past ? c.textTertiary : c.brand),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  durationLabel(event.endAt.difference(event.startAt)),
                  style: TextStyle(fontSize: 11, color: c.textTertiary),
                ),
              ],
            ),
          ),
          const SizedBox(width: Insets.x2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (highlighted)
                  HighlighterText(
                    text: event.title,
                    active: true,
                    style: TextStyle(
                      fontSize: 16,
                      height: 22 / 16,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  )
                else
                  Text(
                    event.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      height: 22 / 16,
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                      decoration: done ? TextDecoration.lineThrough : null,
                      decorationColor: c.textTertiary,
                    ),
                  ),
                if (event.location != null && event.location!.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Icon(Icons.place_outlined,
                          size: 12, color: c.textTertiary),
                      const SizedBox(width: 2),
                      Flexible(
                        child: Text(
                          event.location!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              TextStyle(fontSize: 12, color: c.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ],
                if (event.note != null && event.note!.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    event.note!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: c.textSecondary),
                  ),
                ],
                if (hasConflict) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: c.warn.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '时间重叠',
                      style: TextStyle(fontSize: 11, color: c.warn),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onComplete != null)
            CheckCircle(
                done: done,
                onTap: onComplete!,
                semanticLabel: '完成 ${event.title}')
          else
            Padding(
              padding: const EdgeInsets.only(right: Insets.x3),
              child: Icon(
                done ? Icons.check_circle : Icons.radio_button_unchecked,
                size: 20,
                color: done ? c.success : c.border,
              ),
            ),
        ],
      ),
    );

    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Radii.card),
        child: content,
      ),
    );
  }
}
