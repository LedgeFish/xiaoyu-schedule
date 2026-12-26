import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../core/time_format.dart';

part 'app_database.g.dart';

/// 日程。字段与《总设计方案》§5 一致，同步元数据（hlc / device_id）先预留。
class Events extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get note => text().nullable()();
  TextColumn get location => text().nullable()();
  DateTimeColumn get startAt => dateTime()();
  DateTimeColumn get endAt => dateTime()();
  BoolColumn get allDay => boolean().withDefault(const Constant(false))();
  TextColumn get status => text().withDefault(const Constant('planned'))();
  DateTimeColumn get doneAt => dateTime().nullable()();
  TextColumn get sortKey => text()();
  TextColumn get source => text().withDefault(const Constant('manual'))();
  RealColumn get aiConfidence => real().nullable()();
  TextColumn get aiInferred => text().nullable()();
  TextColumn get tags => text().nullable()();
  IntColumn get remindLead => integer().nullable()();
  TextColumn get weatherFlags => text().nullable()();
  TextColumn get deviceId => text().nullable()();
  IntColumn get rev => integer().withDefault(const Constant(1))();
  BoolColumn get pinned => boolean().withDefault(const Constant(false))();
  DateTimeColumn get pinnedAt => dateTime().nullable()();
  TextColumn get hlc => text().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// 操作日志：Phase A 只记不传，Phase B 直接当 outbox 回放。
class OpLogs extends Table {
  TextColumn get id => text()();
  TextColumn get entity => text()();
  TextColumn get entityId => text()();
  TextColumn get type => text()();
  TextColumn get payload => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class AppSettings extends Table {
  @override
  String get tableName => 'settings';

  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

class AiJobs extends Table {
  TextColumn get id => text()();
  TextColumn get inputType => text()();
  TextColumn get rawText => text()();
  TextColumn get transcript => text().nullable()();
  TextColumn get model => text().nullable()();
  TextColumn get status => text()();
  TextColumn get result => text().nullable()();
  IntColumn get latencyMs => integer().nullable()();
  IntColumn get tokensIn => integer().nullable()();
  IntColumn get tokensOut => integer().nullable()();
  TextColumn get error => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class WeatherCache extends Table {
  TextColumn get placeId => text()();
  TextColumn get kind => text()();
  TextColumn get payload => text()();
  DateTimeColumn get fetchedAt => dateTime()();
  DateTimeColumn get expiresAt => dateTime()();

  @override
  Set<Column> get primaryKey => {placeId, kind};
}

class Quotes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get content => text()();
  TextColumn get author => text().nullable()();
  IntColumn get weight => integer().withDefault(const Constant(1))();
}

@DriftDatabase(
    tables: [Events, OpLogs, AppSettings, AiJobs, WeatherCache, Quotes])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  AppDatabase.open() : super(driftDatabase(name: 'xiaoyu_schedule'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.addColumn(events, events.pinned);
            await m.addColumn(events, events.pinnedAt);
          }
        },
      );

  Stream<List<Event>> watchPlannedBetween(DateTime from, DateTime to) {
    final query = select(events)
      ..where((t) =>
          t.deletedAt.isNull() &
          t.status.equals('planned') &
          t.startAt.isBiggerOrEqualValue(from) &
          t.startAt.isSmallerThanValue(to))
      ..orderBy([(t) => OrderingTerm.asc(t.sortKey)]);
    return query.watch();
  }

  Future<List<Event>> archive() {
    final query = select(events)
      ..where((t) => t.deletedAt.isNull() & t.status.equals('done'))
      ..orderBy([(t) => OrderingTerm.desc(t.doneAt)]);
    return query.get();
  }

  Future<int> countPlannedOn(DateTime day) async {
    final q = selectOnly(events)
      ..addColumns([events.id.count()])
      ..where(events.deletedAt.isNull() &
          events.status.equals('planned') &
          events.startAt.isBiggerOrEqualValue(dayStart(day)) &
          events.startAt.isSmallerThanValue(dayEnd(day)));
    final row = await q.getSingle();
    return row.read(events.id.count()) ?? 0;
  }

  Stream<List<Event>> watchTrash() {
    final query = select(events)
      ..where((t) => t.deletedAt.isNotNull())
      ..orderBy([(t) => OrderingTerm.desc(t.deletedAt)]);
    return query.watch();
  }

  Future<void> purge(String id) async {
    await (delete(events)..where((t) => t.id.equals(id))).go();
    await appendOp(entity: 'event', entityId: id, type: 'purge', opId: id);
  }

  Future<void> clearTrash() async {
    await (delete(events)..where((t) => t.deletedAt.isNotNull())).go();
  }

  Future<String?> lastSortKey() async {
    final q = select(events)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.desc(t.sortKey)])
      ..limit(1);
    final row = await q.getSingleOrNull();
    return row?.sortKey;
  }

  Future<void> appendOp({
    required String entity,
    required String entityId,
    required String type,
    String? payload,
    required String opId,
  }) {
    return into(opLogs).insert(
      OpLogsCompanion.insert(
        id: opId,
        entity: entity,
        entityId: entityId,
        type: type,
        payload: Value(payload),
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }

  Future<void> wipeAll() async {
    await (delete(events)).go();
    await (delete(opLogs)).go();
  }
}
