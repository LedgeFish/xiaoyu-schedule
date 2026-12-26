import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/theme/tokens.dart';
import '../../core/time_format.dart';
import '../../data/db/app_database.dart';

/// 新建 / 编辑日程。AI 解析出来的条目与手动填的条目共用这一个表单（见方案 §3.1）。
class EventSheet extends ConsumerStatefulWidget {
  const EventSheet({super.key, this.event});

  final Event? event;

  @override
  ConsumerState<EventSheet> createState() => _EventSheetState();
}

class _EventSheetState extends ConsumerState<EventSheet> {
  late final TextEditingController _title;
  late final TextEditingController _location;
  late DateTime _start;
  late Duration _duration;
  bool _saving = false;

  static const List<int> _durations = <int>[15, 30, 60, 120];

  @override
  void initState() {
    super.initState();
    final e = widget.event;
    _title = TextEditingController(text: e?.title ?? '');
    _location = TextEditingController(text: e?.location ?? '');
    final now = DateTime.now();
    _start = e?.startAt ?? DateTime(now.year, now.month, now.day, now.hour + 1);
    _duration =
        e == null ? const Duration(hours: 1) : e.endAt.difference(e.startAt);
  }

  @override
  void dispose() {
    _title.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_start),
    );
    if (picked == null) return;
    setState(() {
      _start = DateTime(
        _start.year,
        _start.month,
        _start.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    setState(() => _saving = true);
    final repo = ref.read(eventRepositoryProvider);
    final location = _location.text.trim();
    if (widget.event == null) {
      await repo.create(
        title: title,
        start: _start,
        duration: _duration,
        location: location.isEmpty ? null : location,
      );
    } else {
      await repo.update(
        id: widget.event!.id,
        title: title,
        start: _start,
        end: _start.add(_duration),
        location: location,
      );
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isEdit = widget.event != null;
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
            Insets.x5, Insets.x3, Insets.x5, Insets.x5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
            const SizedBox(height: Insets.x4),
            Text(
              isEdit ? '编辑日程' : '新建日程',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: Insets.x4),
            _Field(
              child: TextField(
                controller: _title,
                autofocus: !isEdit,
                style: TextStyle(fontSize: 16, color: c.textPrimary),
                decoration: InputDecoration(
                  hintText: '做什么？',
                  hintStyle: TextStyle(color: c.textTertiary, fontSize: 16),
                  border: InputBorder.none,
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(height: Insets.x3),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _pickTime,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 44,
                      padding:
                          const EdgeInsets.symmetric(horizontal: Insets.x3),
                      decoration: BoxDecoration(
                        color: c.tint,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.schedule_rounded,
                              size: 16, color: c.brand),
                          const SizedBox(width: 6),
                          Text(
                            '今天 ${hm(_start)}',
                            style:
                                TextStyle(fontSize: 14, color: c.textPrimary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: Insets.x2),
                Expanded(
                  child: _Field(
                    child: TextField(
                      controller: _location,
                      style: TextStyle(fontSize: 14, color: c.textPrimary),
                      decoration: InputDecoration(
                        hintText: '地点（可选）',
                        hintStyle:
                            TextStyle(color: c.textTertiary, fontSize: 14),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Insets.x3),
            Wrap(
              spacing: Insets.x2,
              children: [
                for (final minutes in _durations)
                  GestureDetector(
                    onTap: () =>
                        setState(() => _duration = Duration(minutes: minutes)),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Insets.x3,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: _duration.inMinutes == minutes
                            ? c.brandSoft
                            : c.tint,
                        borderRadius: BorderRadius.circular(Radii.pill),
                        border: Border.all(
                          color: _duration.inMinutes == minutes
                              ? c.brand
                              : Colors.transparent,
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        durationLabel(Duration(minutes: minutes)),
                        style: TextStyle(
                          fontSize: 12,
                          color: _duration.inMinutes == minutes
                              ? c.brand
                              : c.textSecondary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: Insets.x5),
            SizedBox(
              height: 48,
              child: FilledButton(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: c.brand,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(_saving ? '保存中…' : '保存'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: Insets.x3, vertical: Insets.x3),
      decoration: BoxDecoration(
        color: c.tint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }
}
