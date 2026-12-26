import 'package:drift/drift.dart';

import '../../core/ids.dart';
import '../../domain/rules/sort_keys.dart';
import '../db/app_database.dart';

/// 所有写操作都走这里：写库 + 记 op_log（Phase B 直接当 outbox 回放）。
class EventRepository {
  EventRepository(this._db);

  final AppDatabase _db;

  Future<Event?> create({
    required String title,
    required DateTime start,
    required Duration duration,
    String? location,
    String? note,
  }) async {
    final id = newId();
    final lastKey = await _db.lastSortKey();
    await _db.into(_db.events).insert(
          EventsCompanion.insert(
            id: id,
            title: title,
            startAt: start,
            endAt: start.add(duration),
            sortKey: SortKeys.after(lastKey),
            location: Value(location),
            note: Value(note),
            source: const Value('manual'),
          ),
        );
    await _db.appendOp(
      entity: 'event',
      entityId: id,
      type: 'upsert',
      opId: newId(),
    );
    return (_db.select(_db.events)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> update({
    required String id,
    String? title,
    DateTime? start,
    DateTime? end,
    String? location,
    String? note,
  }) async {
    final current = await (_db.select(_db.events)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    await (_db.update(_db.events)..where((t) => t.id.equals(id))).write(
      EventsCompanion(
        title: title == null ? const Value.absent() : Value(title),
        startAt: start == null ? const Value.absent() : Value(start),
        endAt: end == null ? const Value.absent() : Value(end),
        location: location == null ? const Value.absent() : Value(location),
        note: note == null ? const Value.absent() : Value(note),
        rev: Value((current?.rev ?? 1) + 1),
        updatedAt: Value(DateTime.now()),
      ),
    );
    await _db.appendOp(
      entity: 'event',
      entityId: id,
      type: 'upsert',
      opId: newId(),
    );
  }

  /// 勾选完成：不删数据，只改状态，归档页按 status=done 查询。
  Future<void> complete(String id) async {
    await (_db.update(_db.events)..where((t) => t.id.equals(id))).write(
      EventsCompanion(
        status: const Value('done'),
        doneAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
      ),
    );
    await _db.appendOp(
      entity: 'event',
      entityId: id,
      type: 'complete',
      opId: newId(),
    );
  }

  Future<void> restore(String id) async {
    await (_db.update(_db.events)..where((t) => t.id.equals(id))).write(
      const EventsCompanion(
        status: Value('planned'),
        doneAt: Value(null),
      ),
    );
    await _db.appendOp(
      entity: 'event',
      entityId: id,
      type: 'restore',
      opId: newId(),
    );
  }

  /// 置顶 / 取消置顶。置顶的便签不再参与时间流，贴在顶部。
  Future<void> pin(String id, {bool pinned = true}) async {
    await (_db.update(_db.events)..where((t) => t.id.equals(id))).write(
      EventsCompanion(
        pinned: Value(pinned),
        pinnedAt: Value(pinned ? DateTime.now() : null),
        updatedAt: Value(DateTime.now()),
      ),
    );
    await _db.appendOp(
      entity: 'event',
      entityId: id,
      type: pinned ? 'pin' : 'unpin',
      opId: newId(),
    );
  }

  /// 从回收站恢复。
  Future<void> restoreDeleted(String id) async {
    await (_db.update(_db.events)..where((t) => t.id.equals(id))).write(
      const EventsCompanion(deletedAt: Value(null)),
    );
    await _db.appendOp(
      entity: 'event',
      entityId: id,
      type: 'restore',
      opId: newId(),
    );
  }

  /// 软删除，回收站可见，30 天后清理。
  Future<void> softDelete(String id) async {
    await (_db.update(_db.events)..where((t) => t.id.equals(id))).write(
      EventsCompanion(
        deletedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
      ),
    );
    await _db.appendOp(
      entity: 'event',
      entityId: id,
      type: 'delete',
      opId: newId(),
    );
  }

  /// 开发用：造一批卡片，验证滚动与布局。
  Future<void> seedDemo({int count = 100, DateTime? day}) async {
    final base = day ?? DateTime.now();
    final start = DateTime(base.year, base.month, base.day, 6);
    var key = await _db.lastSortKey();
    final rows = <EventsCompanion>[];
    for (var i = 0; i < count; i++) {
      key = SortKeys.after(key);
      final at = start.add(Duration(minutes: i * 10));
      rows.add(
        EventsCompanion.insert(
          id: newId(),
          title: '测试日程 $i',
          startAt: at,
          endAt: at.add(const Duration(minutes: 8)),
          sortKey: key,
          source: const Value('manual'),
        ),
      );
    }
    await _db.batch((b) => b.insertAll(_db.events, rows));
  }
}
