/// Deterministic 32-bit pseudo-random generator (mulberry32).
///
/// Used instead of `dart:math` `Random`, whose sequence may change between
/// SDK releases: the same seed must always build the same city.
class SeededRandom {
  SeededRandom(int seed) : _state = seed & _mask;

  static const int _mask = 0xFFFFFFFF;
  static const double _twoPow32 = 4294967296;

  int _state;

  /// Next integer in [0, 2^32).
  int nextUint32() {
    _state = (_state + 0x6D2B79F5) & _mask;
    var t = _imul(_state ^ (_state >> 15), _state | 1);
    t = ((t + _imul(t ^ (t >> 7), t | 61)) & _mask) ^ t;
    return (t ^ (t >> 14)) & _mask;
  }

  /// Next double in [0, 1).
  double nextDouble() => nextUint32() / _twoPow32;

  // 32-bit multiply: the 64-bit product may overflow, but its low 32 bits
  // match JavaScript's Math.imul.
  static int _imul(int a, int b) => (a * b) & _mask;
}
