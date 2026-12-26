const List<String> _weekdays = <String>[
  '周一',
  '周二',
  '周三',
  '周四',
  '周五',
  '周六',
  '周日'
];

String hm(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

String weekdayCn(DateTime d) => _weekdays[(d.weekday - 1).clamp(0, 6)];

/// 例：11月30日 周一
String dateLine(DateTime d) => '${d.month}月${d.day}日 ${weekdayCn(d)}';

/// 例：1h / 30m / 45m
String durationLabel(Duration d) {
  final minutes = d.inMinutes;
  if (minutes >= 60 && minutes % 60 == 0) return '${minutes ~/ 60}h';
  return '${minutes}m';
}

/// 例：今天 / 明天 / 11月30日
String relativeDay(DateTime d, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final a = DateTime(d.year, d.month, d.day);
  final b = DateTime(today.year, today.month, today.day);
  final diff = a.difference(b).inDays;
  if (diff == 0) return '今天';
  if (diff == 1) return '明天';
  if (diff == -1) return '昨天';
  return '${d.month}月${d.day}日';
}

DateTime dayStart(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime dayEnd(DateTime d) => dayStart(d).add(const Duration(days: 1));

/// 便签左侧的时间：上午6点 / 下午3点半 / 晚上8:20
String friendlyTime(DateTime d) {
  final period = switch (d.hour) {
    < 6 => '凌晨',
    < 12 => '上午',
    < 13 => '中午',
    < 18 => '下午',
    _ => '晚上',
  };
  final hour12 = d.hour % 12 == 0 ? 12 : d.hour % 12;
  if (d.minute == 0) return '$period$hour12点';
  if (d.minute == 30) return '$period$hour12点半';
  return '$period$hour12:${d.minute.toString().padLeft(2, '0')}';
}
