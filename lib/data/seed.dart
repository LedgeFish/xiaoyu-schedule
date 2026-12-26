import 'package:drift/drift.dart';

import '../core/ids.dart';
import '../domain/rules/sort_keys.dart';
import 'db/app_database.dart';

const List<List<String>> _seedQuotes = <List<String>>[
  <String>['慢慢来，比较快。', '民间智慧'],
  <String>['今天也不必完美，完成比完美好。', ''],
  <String>['把日子过成一条缓缓向前的河。', ''],
  <String>['你不需要跑赢谁，只要别停在原地。', ''],
  <String>['能开始的事，就已经完成一半了。', ''],
  <String>['把今天过好，明天会有它的答案。', ''],
  <String>['先做五分钟，剩下的交给惯性。', ''],
  <String>['与其等风来，不如自己走两步。', ''],
  <String>['所有认真过的时间，都不算浪费。', ''],
  <String>['慢慢走，也是在往前走。', ''],
  <String>['留一点空白，日程才装得下生活。', ''],
  <String>['不必每次都全力以赴，八成也可以。', ''],
];

Future<void> bootstrapDatabase(AppDatabase db) async {
  final hasQuotes = await db.select(db.quotes).get();
  if (hasQuotes.isEmpty) {
    await db.batch((b) {
      b.insertAll(
        db.quotes,
        [
          for (final q in _seedQuotes)
            QuotesCompanion.insert(
              content: q[0],
              author: Value(q[1].isEmpty ? null : q[1]),
            ),
        ],
      );
    });
  }

  final seeded = await (db.select(db.appSettings)
        ..where((t) => t.key.equals('seeded_v1')))
      .getSingleOrNull();
  if (seeded != null) return;

  final today = DateTime.now();
  final start = DateTime(today.year, today.month, today.day);
  final samples = <List<Object>>[
    <Object>['产品评审会', 9, 0, 60, '3 楼会议室'],
    <Object>['和王工对接口', 11, 30, 30, ''],
    <Object>['体检', 15, 0, 45, '市一医院'],
    <Object>['健身房', 19, 0, 60, ''],
  ];

  var key = SortKeys.first();
  final rows = <EventsCompanion>[];
  for (var i = 0; i < samples.length; i++) {
    final s = samples[i];
    if (i > 0) key = SortKeys.after(key);
    final at = start.add(Duration(hours: s[1] as int, minutes: s[2] as int));
    rows.add(
      EventsCompanion.insert(
        id: newId(),
        title: s[0] as String,
        startAt: at,
        endAt: at.add(Duration(minutes: s[3] as int)),
        sortKey: key,
        location: Value((s[4] as String).isEmpty ? null : s[4] as String),
        source: const Value('manual'),
      ),
    );
  }
  await db.batch((b) => b.insertAll(db.events, rows));

  await db.into(db.appSettings).insertOnConflictUpdate(
        AppSettingsCompanion.insert(key: 'seeded_v1', value: '1'),
      );
}
