import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';

class ComposerBar extends StatelessWidget {
  const ComposerBar({
    super.key,
    required this.onCreate,
    required this.onVoice,
  });

  final VoidCallback onCreate;
  final VoidCallback onVoice;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      color: c.canvas,
      padding: const EdgeInsets.fromLTRB(Insets.x4, 0, Insets.x4, Insets.x2),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Material(
                color: c.card,
                shape: StadiumBorder(
                  side: BorderSide(color: c.border, width: 0.8),
                ),
                child: InkWell(
                  onTap: onCreate,
                  customBorder: const StadiumBorder(),
                  child: SizedBox(
                    height: 48,
                    child: Row(
                      children: [
                        const SizedBox(width: 14),
                        Icon(Icons.add_rounded, size: 18, color: c.brand),
                        const SizedBox(width: 6),
                        Text(
                          '新建日程',
                          style:
                              TextStyle(fontSize: 14, color: c.textSecondary),
                        ),
                        const Spacer(),
                        Text(
                          'AI 与语音 · W3',
                          style: TextStyle(fontSize: 11, color: c.textTertiary),
                        ),
                        const SizedBox(width: 14),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: Insets.x2),
            Tooltip(
              message: '语音输入（W3 接入）',
              child: Material(
                color: c.card,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: onVoice,
                  customBorder: const CircleBorder(),
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Icon(
                      Icons.mic_none_rounded,
                      size: 20,
                      color: c.textTertiary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
