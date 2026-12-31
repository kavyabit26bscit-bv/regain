import 'dart:math';

abstract final class IdGenerator {
  static final Random _random = Random();

  static String create(String prefix) {
    final timestamp = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final salt = _random.nextInt(46656).toRadixString(36).padLeft(3, '0');
    return '${prefix}_${timestamp}_$salt';
  }
}
