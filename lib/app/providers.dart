import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/time_format.dart';
import '../data/db/app_database.dart';
import '../data/repository/event_repository.dart';
import '../data/repository/settings_repository.dart';

/// 在 main() 里用真实实例 override。
final databaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('databaseProvider 需要在 main() 中覆盖'),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);

final eventRepositoryProvider = Provider<EventRepository>(
  (ref) => EventRepository(ref.watch(databaseProvider)),
);

/// 指定日未完成的日程流（按 sort_key 升序）。
final dayEventsProvider =
    StreamProvider.autoDispose.family<List<Event>, DateTime>((ref, day) {
  final db = ref.watch(databaseProvider);
  return db.watchPlannedBetween(dayStart(day), dayEnd(day));
});

final archiveProvider = FutureProvider.autoDispose<List<Event>>((ref) {
  return ref.watch(databaseProvider).archive();
});

/// 回收站：软删除的条目。
final trashProvider = StreamProvider.autoDispose<List<Event>>((ref) {
  return ref.watch(databaseProvider).watchTrash();
});

/// 每 30 秒跳一次的当前时间，用于「现在」时间线与过期态。
final nowProvider = StreamProvider.autoDispose<DateTime>((ref) => _tick());

Stream<DateTime> _tick() async* {
  yield DateTime.now();
  yield* Stream<DateTime>.periodic(
    const Duration(seconds: 30),
    (_) => DateTime.now(),
  );
}

/// 空状态随机语句（内置语句池，离线可用）。
final randomQuoteProvider = FutureProvider.autoDispose<Quote?>((ref) async {
  final db = ref.watch(databaseProvider);
  final all = await db.select(db.quotes).get();
  if (all.isEmpty) return null;
  return all[Random().nextInt(all.length)];
});
