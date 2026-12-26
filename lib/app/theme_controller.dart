import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/repository/settings_repository.dart';
import 'providers.dart';

/// 主题偏好：跟随系统 / 浅色 / 深色。存本机，不参与同步。
final themeModeProvider =
    StateNotifierProvider<ThemeModeController, ThemeMode>((ref) {
  return ThemeModeController(ref.watch(settingsRepositoryProvider));
});

class ThemeModeController extends StateNotifier<ThemeMode> {
  ThemeModeController(this._repo) : super(ThemeMode.system) {
    _restore();
  }

  final SettingsRepository _repo;

  Future<void> _restore() async {
    final value = await _repo.get('theme_mode');
    if (!mounted) return;
    state = switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> set(ThemeMode mode) async {
    state = mode;
    await _repo.set(
      'theme_mode',
      switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      },
    );
  }
}
