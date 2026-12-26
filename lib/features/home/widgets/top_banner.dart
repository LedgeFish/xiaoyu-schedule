import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/time_format.dart';

class TopBanner extends StatelessWidget {
  const TopBanner({
    super.key,
    required this.now,
    required this.remaining,
    required this.onArchive,
    required this.onPreview,
    required this.onSettings,
    required this.onWeather,
    this.archiveKey,
    this.pulse = 0,
  });

  final DateTime now;
  final int remaining;
  final VoidCallback onArchive;
  final VoidCallback onPreview;
  final VoidCallback onSettings;
  final VoidCallback onWeather;
  final GlobalKey? archiveKey;
  final int pulse;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding:
          const EdgeInsets.fromLTRB(Insets.x4, Insets.x3, Insets.x2, Insets.x2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dateLine(now),
                  style: TextStyle(
                    fontSize: 22,
                    height: 30 / 22,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    InkWell(
                      onTap: onWeather,
                      borderRadius: BorderRadius.circular(Radii.pill),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.cloud_outlined,
                              size: 13,
                              color: c.textTertiary,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '天气',
                              style: TextStyle(
                                  fontSize: 12, color: c.textTertiary),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Text(
                      remaining > 0 ? ' · 今天还有 $remaining 件事' : ' · 今天还没有安排',
                      style: TextStyle(fontSize: 12, color: c.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ),
          _IconButton(
            key: archiveKey,
            icon: Icons.inbox_outlined,
            onTap: onArchive,
            tooltip: '归档日程',
            pulse: pulse,
          ),
          _IconButton(
            icon: Icons.calendar_month_outlined,
            onTap: onPreview,
            tooltip: '日期预览',
          ),
          _IconButton(
              icon: Icons.tune_rounded, onTap: onSettings, tooltip: '设置'),
        ],
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  const _IconButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.pulse = 0,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final int pulse;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: onTap,
        radius: 22,
        child: SizedBox(
          width: 40,
          height: 40,
          child: TweenAnimationBuilder<double>(
            key: ValueKey<int>(pulse),
            tween: Tween<double>(begin: pulse == 0 ? 1 : 1.45, end: 1),
            duration: const Duration(milliseconds: 360),
            curve: Curves.easeOutBack,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: Icon(icon, size: 20, color: c.textSecondary),
          ),
        ),
      ),
    );
  }
}
