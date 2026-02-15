import 'dart:math';

class Ids {
  static String ulid() {
    // Not a strict ULID. It's a simple, collision-resistant ID for MVP.
    final ts = DateTime.now().millisecondsSinceEpoch;
    final rnd = Random.secure().nextInt(1 << 32);
    return '${ts.toRadixString(36)}-${rnd.toRadixString(36)}';
  }
}
