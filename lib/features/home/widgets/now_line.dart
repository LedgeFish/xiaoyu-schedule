import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/time_format.dart';

class NowLine extends StatelessWidget {
  const NowLine({super.key, required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: c.brand, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Container(
              height: 1,
              color: c.brand.withValues(alpha: 0.3),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '现在 ${hm(now)}',
            style: TextStyle(fontSize: 11, color: c.brand),
          ),
        ],
      ),
    );
  }
}
