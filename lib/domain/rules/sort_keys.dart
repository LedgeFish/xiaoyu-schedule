/// 固定宽度的 base62 排序键（fractional index 的简化实现）。
///
/// 为什么不用「重排整表」：拖拽只改一条记录的 sort_key，多端并发重排也不会互相踩。
/// 为什么是固定宽度：字符串可直接比较，且无需处理进位歧义。
/// 局限：两个键之间反复插入会耗尽间隙，届时需要一次 rebalance（W2 处理）。
abstract final class SortKeys {
  static const String alphabet =
      '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';
  static const int width = 8;
  static const int gap = 100000;
  static const int minValue = 1;
  static const int maxValue = 218340105584895; // 62^8 - 1

  static String encode(int value) {
    var v = value.clamp(minValue, maxValue);
    final buffer = StringBuffer();
    for (var i = 0; i < width; i++) {
      buffer.write(alphabet[v % 62]);
      v ~/= 62;
    }
    return buffer.toString().split('').reversed.join();
  }

  static int decode(String key) {
    var value = 0;
    for (var i = 0; i < key.length; i++) {
      final digit = alphabet.indexOf(key[i]);
      if (digit < 0) throw ArgumentError('非法排序键: $key');
      value = value * 62 + digit;
    }
    return value;
  }

  /// 第一条记录的键。
  static String first() => encode(gap);

  /// 追加到末尾。
  static String after(String? key) {
    if (key == null) return first();
    return encode(decode(key) + gap);
  }

  /// 插到最前。
  static String before(String? key) {
    if (key == null) return first();
    return encode((decode(key) - gap).clamp(minValue, maxValue));
  }

  /// 插在两条之间。
  static String between(String? lower, String? upper) {
    if (lower == null && upper == null) return first();
    if (lower == null) return before(upper);
    if (upper == null) return after(lower);
    final a = decode(lower);
    final b = decode(upper);
    if (b - a <= 1) {
      // 间隙耗尽，调用方应触发 rebalance；先返回 lower 保证顺序稳定。
      return lower;
    }
    return encode(a + (b - a) ~/ 2);
  }

  /// 相邻两条已经没有间隙，需要重排该日所有键。
  static bool needsRebalance(String lower, String upper) =>
      decode(upper) - decode(lower) <= 1;
}
