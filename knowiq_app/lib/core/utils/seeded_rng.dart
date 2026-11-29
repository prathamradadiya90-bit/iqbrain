/// Deterministic 32-bit Mulberry32 PRNG for reproducible session shuffling
/// and procedural item generation across interruptions.
class SeededRng {
  int _state;

  SeededRng(int seed) : _state = seed & 0xFFFFFFFF;

  /// FNV-1a style deterministic 32-bit string hash.
  static int hashSeed(String key) {
    var hash = 0x811C9DC5;
    for (final unit in key.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash == 0 ? 0x6D2B79F5 : hash;
  }

  /// Next unsigned 32-bit integer.
  int nextUint32() {
    _state = (_state + 0x6D2B79F5) & 0xFFFFFFFF;
    var t = _state;
    t = _imul(t ^ (t >>> 15), t | 1);
    t ^= (t + _imul(t ^ (t >>> 7), t | 61)) & 0xFFFFFFFF;
    return (t ^ (t >>> 14)) & 0xFFFFFFFF;
  }

  /// Integer in [0, maxExclusive).
  int nextInt(int maxExclusive) {
    if (maxExclusive <= 0) {
      throw ArgumentError.value(maxExclusive, 'maxExclusive', 'Must be > 0');
    }
    return nextUint32() % maxExclusive;
  }

  /// Float in [0.0, 1.0).
  double nextDouble() => nextUint32() / 4294967296.0;

  /// Returns a new shuffled copy using Fisher-Yates without mutating [items].
  List<T> shuffled<T>(Iterable<T> items) {
    final list = List<T>.from(items);
    for (var i = list.length - 1; i > 0; i--) {
      final j = nextInt(i + 1);
      final tmp = list[i];
      list[i] = list[j];
      list[j] = tmp;
    }
    return list;
  }

  static int _imul(int a, int b) {
    final aHi = (a >>> 16) & 0xFFFF;
    final aLo = a & 0xFFFF;
    final bHi = (b >>> 16) & 0xFFFF;
    final bLo = b & 0xFFFF;
    return ((aLo * bLo) + (((aHi * bLo + aLo * bHi) << 16) & 0xFFFFFFFF)) &
        0xFFFFFFFF;
  }
}
