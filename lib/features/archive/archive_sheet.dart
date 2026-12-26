import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/theme/tokens.dart';
import '../../core/time_format.dart';
import '../../data/db/app_database.dart';

class ArchiveSheet extends ConsumerWidget {
  const ArchiveSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    return DefaultTabController(
      length: 2,
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.76,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: Insets.x3),
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: c.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: Insets.x3),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Insets.x5),
              child: Row(
                children: [
                  Text(
                    '归档',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(width: Insets.x3),
                  Expanded(
                    child: TabBar(
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      indicatorSize: TabBarIndicatorSize.label,
                      dividerColor: Colors.transparent,
                      labelColor: c.brand,
                      unselectedLabelColor: c.textTertiary,
                      labelStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      unselectedLabelStyle: const TextStyle(fontSize: 13),
                      tabs: const <Widget>[
                        Tab(height: 36, text: '已完成'),
                        Tab(height: 36, text: '回收站'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: const <Widget>[
                  _DoneTab(),
                  _TrashTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DoneTab extends ConsumerWidget {
  const _DoneTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final async = ref.watch(archiveProvider);
    return async.when(
      loading: () =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (e, _) => Center(
        child: Text('读取失败：$e', style: TextStyle(color: c.textSecondary)),
      ),
      data: (list) {
        if (list.isEmpty) {
          return Center(
            child: Text(
              '还没有完成的日程',
              style: TextStyle(fontSize: 13, color: c.textTertiary),
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(
              Insets.x5, Insets.x3, Insets.x5, Insets.x6),
          itemCount: list.length,
          separatorBuilder: (_, __) => Divider(height: 1, color: c.border),
          itemBuilder: (context, index) => _DoneRow(event: list[index]),
        );
      },
    );
  }
}

class _DoneRow extends ConsumerWidget {
  const _DoneRow({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(Icons.check_circle, size: 18, color: c.success),
      title: Text(
        event.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 14, color: c.textSecondary),
      ),
      subtitle: Text(
        '${relativeDay(event.startAt)} ${hm(event.startAt)}',
        style: TextStyle(fontSize: 11, color: c.textTertiary),
      ),
      trailing: TextButton(
        onPressed: () async {
          await ref.read(eventRepositoryProvider).restore(event.id);
          ref.invalidate(archiveProvider);
        },
        child: const Text('恢复'),
      ),
    );
  }
}

class _TrashTab extends ConsumerWidget {
  const _TrashTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final async = ref.watch(trashProvider);
    return async.when(
      loading: () =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (e, _) => Center(
        child: Text('读取失败：$e', style: TextStyle(color: c.textSecondary)),
      ),
      data: (list) {
        if (list.isEmpty) {
          return Center(
            child: Text(
              '回收站是空的',
              style: TextStyle(fontSize: 13, color: c.textTertiary),
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(
              Insets.x5, Insets.x3, Insets.x5, Insets.x6),
          itemCount: list.length,
          separatorBuilder: (_, __) => Divider(height: 1, color: c.border),
          itemBuilder: (context, index) {
            final e = list[index];
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.delete_outline_rounded,
                  size: 18, color: c.textTertiary),
              title: Text(
                e.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14, color: c.textSecondary),
              ),
              subtitle: Text(
                '${relativeDay(e.startAt)} ${hm(e.startAt)}',
                style: TextStyle(fontSize: 11, color: c.textTertiary),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    onPressed: () async {
                      await ref
                          .read(eventRepositoryProvider)
                          .restoreDeleted(e.id);
                      ref.invalidate(trashProvider);
                    },
                    child: const Text('恢复'),
                  ),
                  TextButton(
                    onPressed: () async {
                      await ref.read(databaseProvider).purge(e.id);
                      ref.invalidate(trashProvider);
                    },
                    style: TextButton.styleFrom(foregroundColor: c.warn),
                    child: const Text('删除'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
