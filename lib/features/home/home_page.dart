import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/theme/tokens.dart';
import '../../core/time_format.dart';
import '../../data/db/app_database.dart';
import '../../design/widgets/note_body.dart';
import '../../design/widgets/note_flight.dart';
import '../../design/widgets/pin_zone.dart';
import '../../design/widgets/sticky_note.dart';
import '../../design/widgets/toast.dart';
import '../../domain/rules/conflict.dart';
import '../../services/sfx.dart';
import '../archive/archive_sheet.dart';
import '../editor/event_sheet.dart';
import '../settings/settings_page.dart';
import 'widgets/composer_bar.dart';
import 'widgets/empty_quote.dart';
import 'widgets/event_card.dart';
import 'widgets/now_line.dart';
import 'widgets/top_banner.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final GlobalKey _archiveKey = GlobalKey();
  final ScrollController _scroll = ScrollController();
  final Map<String, GlobalKey> _cardKeys = <String, GlobalKey>{};

  /// 正在飞行/已经撕掉的便签：行收起，避免闪回。
  final Set<String> _flying = <String>{};
  final Set<String> _torn = <String>{};

  String? _draggingId;
  bool _hoveringPin = false;
  int _archivePulse = 0;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  GlobalKey _keyFor(String id) =>
      _cardKeys.putIfAbsent(id, () => GlobalKey(debugLabel: id));

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(nowProvider).valueOrNull ?? DateTime.now();
    final day = dayStart(now);
    final eventsAsync = ref.watch(dayEventsProvider(day));
    final events = eventsAsync.valueOrNull ?? const <Event>[];

    _prune(events);

    final pinned = events.where((e) => e.pinned).toList()
      ..sort((a, b) =>
          (b.pinnedAt ?? b.updatedAt).compareTo(a.pinnedAt ?? a.updatedAt));
    final timeline = events.where((e) => !e.pinned).toList();
    final conflicts = conflictingIndexes(
      [for (final e in timeline) TimeSpan(e.startAt, e.endAt)],
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            TopBanner(
              now: now,
              remaining: timeline.length,
              archiveKey: _archiveKey,
              pulse: _archivePulse,
              onArchive: () => _openArchive(context),
              onPreview: () => showToast(context, '日期预览将在 W4 接入'),
              onSettings: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
              ),
              onWeather: () => showToast(context, '天气模块暂为占位，数据源待定'),
            ),
            Expanded(
              child: eventsAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (error, _) => Center(
                  child: Text(
                    '读取失败：$error',
                    style: TextStyle(
                      fontSize: 13,
                      color: context.colors.textSecondary,
                    ),
                  ),
                ),
                data: (list) {
                  if (list.isEmpty) {
                    return EmptyQuote(
                      text:
                          ref.watch(randomQuoteProvider).valueOrNull?.content ??
                              '今天还没有安排',
                      hint: '点下面的 ＋ 添加一条；W3 起可以直接说一句话',
                      onShuffle: () => ref.invalidate(randomQuoteProvider),
                    );
                  }
                  return LayoutBuilder(
                    builder: (context, constraints) => ListView.builder(
                      controller: _scroll,
                      padding: const EdgeInsets.fromLTRB(
                        Insets.x4,
                        0,
                        Insets.x4,
                        Insets.x4,
                      ),
                      itemCount: timeline.length + 2,
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return Padding(
                            padding: const EdgeInsets.only(top: Insets.x1),
                            child: _buildPinZone(pinned, now),
                          );
                        }
                        final slot = index - 1;
                        final firstFuture = timeline.indexWhere(
                          (e) => e.startAt.isAfter(now),
                        );
                        final nowAt =
                            firstFuture == -1 ? timeline.length : firstFuture;
                        if (slot == nowAt) return NowLine(now: now);
                        final eventIndex = slot < nowAt ? slot : slot - 1;
                        return _buildTimelineItem(
                          timeline[eventIndex],
                          now,
                          conflicts.contains(eventIndex),
                          constraints.maxWidth - Insets.x4 * 2,
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: ComposerBar(
        onCreate: () => _openEditor(context),
        onVoice: () => showToast(context, '语音输入将在 W3 接入'),
      ),
    );
  }

  void _prune(List<Event> events) {
    final alive = events.map((e) => e.id).toSet();
    _torn.removeWhere((id) => !alive.contains(id));
    _flying.removeWhere((id) => !alive.contains(id));
    _cardKeys
        .removeWhere((id, _) => !alive.contains(id) && !_torn.contains(id));
  }

  Widget _buildPinZone(List<Event> pinned, DateTime now) {
    return DragTarget<String>(
      onWillAcceptWithDetails: (_) {
        setState(() => _hoveringPin = true);
        return true;
      },
      onLeave: (_) => setState(() => _hoveringPin = false),
      onAcceptWithDetails: (details) => _pin(details.data),
      builder: (context, candidate, rejected) {
        return PinZone(
          dragging: _draggingId != null,
          hovering: _hoveringPin,
          notes: [
            for (final e in pinned)
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: _flying.contains(e.id) || _torn.contains(e.id)
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.only(bottom: Insets.x2),
                        child: Transform.scale(
                          scale: 1.02,
                          child: EventCard(
                            key: _keyFor(e.id),
                            event: e,
                            now: now,
                            hasConflict: false,
                            highlighted: true,
                            onTap: () => _openEditor(context, event: e),
                            onComplete: () => _tear(e),
                            onLongPress: () => _unpin(e),
                          ),
                        ),
                      ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildTimelineItem(
    Event event,
    DateTime now,
    bool hasConflict,
    double feedbackWidth,
  ) {
    final collapsing = _flying.contains(event.id) || _torn.contains(event.id);

    return LongPressDraggable<String>(
      data: event.id,
      onDragStarted: () {
        HapticFeedback.selectionClick();
        unawaited(Sfx.instance.tape());
        setState(() => _draggingId = event.id);
        if (_scroll.hasClients && _scroll.offset > 8) {
          _scroll.animateTo(
            0,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
          );
        }
      },
      onDragEnd: (_) => setState(() {
        _draggingId = null;
        _hoveringPin = false;
      }),
      onDraggableCanceled: (_, __) => setState(() {
        _draggingId = null;
        _hoveringPin = false;
      }),
      feedback: SizedBox(
        width: feedbackWidth,
        child: Material(
          type: MaterialType.transparency,
          child: Transform.scale(
            scale: 1.04,
            child: StickyNote(
              seed: event.id,
              lifted: true,
              child: NoteBody(
                event: event,
                done: false,
                hasConflict: hasConflict,
                now: now,
              ),
            ),
          ),
        ),
      ),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: collapsing || _draggingId == event.id
            ? const SizedBox(width: double.infinity)
            : Dismissible(
                key: ValueKey<String>('del-${event.id}'),
                direction: DismissDirection.endToStart,
                background: Container(
                  margin: const EdgeInsets.only(top: 8, bottom: 10),
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: Insets.x5),
                  decoration: BoxDecoration(
                    color: context.colors.warn.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(Radii.card),
                  ),
                  child: Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
                    color: context.colors.warn,
                  ),
                ),
                onDismissed: (_) => _delete(event),
                child: EventCard(
                  key: _keyFor(event.id),
                  event: event,
                  now: now,
                  hasConflict: hasConflict,
                  onTap: () => _openEditor(context, event: event),
                  onComplete: () => _tear(event),
                ),
              ),
      ),
    );
  }

  Future<void> _pin(String id) async {
    setState(() {
      _draggingId = null;
      _hoveringPin = false;
    });
    await ref.read(eventRepositoryProvider).pin(id);
    unawaited(Sfx.instance.marker());
    HapticFeedback.lightImpact();
  }

  Future<void> _unpin(Event event) async {
    await ref.read(eventRepositoryProvider).pin(event.id, pinned: false);
    HapticFeedback.lightImpact();
  }

  /// 撕走：便签从左侧揭下 → 飞向归档按钮 → 缩成一卷消失。
  Future<void> _tear(Event event) async {
    final cardBox =
        _keyFor(event.id).currentContext?.findRenderObject() as RenderBox?;
    final targetBox =
        _archiveKey.currentContext?.findRenderObject() as RenderBox?;

    final note = StickyNote(
      seed: event.id,
      child: NoteBody(
        event: event,
        done: true,
        hasConflict: false,
        now: DateTime.now(),
        highlighted: event.pinned,
      ),
    );

    if (cardBox == null ||
        targetBox == null ||
        !cardBox.hasSize ||
        !targetBox.hasSize) {
      await _complete(event);
      return;
    }

    final source = cardBox.localToGlobal(Offset.zero) & cardBox.size;
    final target = targetBox.localToGlobal(Offset.zero) & targetBox.size;

    setState(() => _flying.add(event.id));
    unawaited(Sfx.instance.tape());
    HapticFeedback.mediumImpact();

    await runNoteFlight(
      context: context,
      note: note,
      source: source,
      target: target,
      seed: event.id,
    );
    await _complete(event);
  }

  Future<void> _complete(Event event) async {
    await ref.read(eventRepositoryProvider).complete(event.id);
    if (!mounted) return;
    setState(() {
      _flying.remove(event.id);
      _torn.add(event.id);
      _archivePulse++;
    });
    showToast(
      context,
      '已归档 · ${event.title}',
      action: SnackBarAction(
        label: '撤销',
        onPressed: () {
          setState(() => _torn.remove(event.id));
          ref.read(eventRepositoryProvider).restore(event.id);
        },
      ),
    );
  }

  Future<void> _delete(Event event) async {
    await ref.read(eventRepositoryProvider).softDelete(event.id);
    if (!mounted) return;
    showToast(
      context,
      '已移入回收站',
      action: SnackBarAction(
        label: '撤销',
        onPressed: () =>
            ref.read(eventRepositoryProvider).restoreDeleted(event.id),
      ),
    );
  }

  Future<void> _openEditor(BuildContext context, {Event? event}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => EventSheet(event: event),
    );
  }

  Future<void> _openArchive(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const ArchiveSheet(),
    );
  }
}
