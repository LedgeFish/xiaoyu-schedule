import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/theme/tokens.dart';
import '../../app/theme_controller.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final mode = ref.watch(themeModeProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '设置',
          style: TextStyle(
              fontSize: 17, fontWeight: FontWeight.w600, color: c.textPrimary),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            Insets.x4, Insets.x2, Insets.x4, Insets.x6),
        children: [
          const _Section(title: '外观'),
          _Card(
            child: Column(
              children: [
                _ThemeRow(
                  label: '跟随系统',
                  value: ThemeMode.system,
                  group: mode,
                  onTap: () => ref
                      .read(themeModeProvider.notifier)
                      .set(ThemeMode.system),
                ),
                _ThemeRow(
                  label: '浅色',
                  value: ThemeMode.light,
                  group: mode,
                  onTap: () =>
                      ref.read(themeModeProvider.notifier).set(ThemeMode.light),
                ),
                _ThemeRow(
                  label: '深色',
                  value: ThemeMode.dark,
                  group: mode,
                  onTap: () =>
                      ref.read(themeModeProvider.notifier).set(ThemeMode.dark),
                  isLast: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: Insets.x5),
          const _Section(title: '开发者'),
          _Card(
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('填充 100 条测试数据',
                      style: TextStyle(fontSize: 14, color: c.textPrimary)),
                  subtitle: Text('用于验证长列表滚动',
                      style: TextStyle(fontSize: 11, color: c.textTertiary)),
                  onTap: () async {
                    await ref.read(eventRepositoryProvider).seedDemo();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('已插入 100 条测试数据')),
                    );
                  },
                ),
                Divider(height: 1, color: c.border),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('清空全部日程',
                      style: TextStyle(fontSize: 14, color: c.textPrimary)),
                  subtitle: Text('本地数据，不可恢复',
                      style: TextStyle(fontSize: 11, color: c.textTertiary)),
                  onTap: () async {
                    await ref.read(databaseProvider).wipeAll();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('已清空')),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: Insets.x5),
          const _Section(title: '关于'),
          _Card(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('版本',
                  style: TextStyle(fontSize: 14, color: c.textPrimary)),
              trailing: Text('0.1.0 · 预览版',
                  style: TextStyle(fontSize: 12, color: c.textTertiary)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(left: Insets.x1, bottom: Insets.x2),
      child: Text(
        title,
        style:
            TextStyle(fontSize: 12, color: c.textTertiary, letterSpacing: 0.4),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: Insets.x4, vertical: Insets.x1),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(Radii.card),
        border: Border.all(color: c.border, width: 0.8),
      ),
      child: child,
    );
  }
}

class _ThemeRow extends StatelessWidget {
  const _ThemeRow({
    required this.label,
    required this.value,
    required this.group,
    required this.onTap,
    this.isLast = false,
  });

  final String label;
  final ThemeMode value;
  final ThemeMode group;
  final VoidCallback onTap;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final selected = value == group;
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 48,
            child: Row(
              children: [
                Text(label,
                    style: TextStyle(fontSize: 14, color: c.textPrimary)),
                const Spacer(),
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  size: 18,
                  color: selected ? c.brand : c.border,
                ),
              ],
            ),
          ),
        ),
        if (!isLast) Divider(height: 1, color: c.border),
      ],
    );
  }
}
