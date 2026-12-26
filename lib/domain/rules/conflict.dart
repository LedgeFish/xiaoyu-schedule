/// 时间段冲突检测（纯函数，便于单测与三端复用）。
class TimeSpan {
  const TimeSpan(this.start, this.end);

  final DateTime start;
  final DateTime end;

  Duration get duration => end.difference(start);
}

bool overlaps(DateTime aStart, DateTime aEnd, DateTime bStart, DateTime bEnd) =>
    aStart.isBefore(bEnd) && bStart.isBefore(aEnd);

/// 返回所有与其它条目重叠的下标。重叠不足 [tolerance] 视为相邻，不报冲突。
Set<int> conflictingIndexes(
  List<TimeSpan> spans, {
  Duration tolerance = const Duration(minutes: 5),
}) {
  final result = <int>{};
  for (var i = 0; i < spans.length; i++) {
    for (var j = i + 1; j < spans.length; j++) {
      final a = spans[i];
      final b = spans[j];
      if (!overlaps(a.start, a.end, b.start, b.end)) continue;
      final overlap = a.end.isBefore(b.end) ? a.end : b.end;
      final begin = a.start.isAfter(b.start) ? a.start : b.start;
      if (overlap.difference(begin) > tolerance) {
        result
          ..add(i)
          ..add(j);
      }
    }
  }
  return result;
}
