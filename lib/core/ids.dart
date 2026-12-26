import 'dart:math';

final Random _random = Random.secure();

/// 时间有序的 uuid v7 风格 id，便于排序与后续合并。
String newId() {
  final nowMicros = DateTime.now().microsecondsSinceEpoch;
  final timePart = nowMicros.toRadixString(16).padLeft(12, '0');
  final randPart = List<int>.generate(8, (_) => _random.nextInt(256))
      .map((b) => b.toRadixString(16).padLeft(2, '0'))
      .join();
  return '${timePart.substring(timePart.length - 12)}-$randPart';
}
