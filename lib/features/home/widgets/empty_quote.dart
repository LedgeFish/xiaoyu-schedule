import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';

class EmptyQuote extends StatelessWidget {
  const EmptyQuote({
    super.key,
    required this.text,
    required this.hint,
    this.onShuffle,
  });

  final String text;
  final String hint;
  final VoidCallback? onShuffle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: Insets.x8, vertical: Insets.x6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wb_sunny_outlined, size: 26, color: c.brandSoft),
            const SizedBox(height: Insets.x4),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                height: 26 / 16,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: Insets.x2),
            Text(
              hint,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: c.textTertiary),
            ),
            const SizedBox(height: Insets.x5),
            TextButton(
              onPressed: onShuffle,
              style: TextButton.styleFrom(
                foregroundColor: c.textTertiary,
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(horizontal: Insets.x3),
              ),
              child: const Text('换一句', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}
