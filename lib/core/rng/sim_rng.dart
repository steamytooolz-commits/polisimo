import 'dart:math' as math;

/// Deterministic, serialisable pseudo-random numbers for the whole simulation.
///
/// Pure Dart (no Flutter imports) so every module that consumes it stays unit
/// testable. Two simulations with the same seed and the same sequence of calls
/// produce identical results.
class SimRng {
  static const int _mask64 = 0xFFFFFFFFFFFFFFFF;
  static const int _mask32 = 0xFFFFFFFF;

  /// The original seed this generator was derived from. Forks are derived from
  /// it rather than from the live state, so a fork always produces the same
  /// stream no matter when it is created.
  final int baseSeed;
  final String streamName;

  int _s0;
  int _s1;
  int _calls;

  SimRng(int seed, {this.streamName = 'root'})
      : baseSeed = seed & _mask64,
        _s0 = _mix64(seed ^ 0x243F6A8885A308D3),
        _s1 = _mix64(seed ^ 0x13198A2E03707344),
        _calls = 0;

  SimRng._restore(this.baseSeed, this.streamName, this._s0, this._s1, this._calls);

  /// Creates an independent stream. Used so a change inside one module never
  /// shifts the random sequence another module sees.
  SimRng fork(String name) {
    final derived = _mix64(baseSeed ^ _hashString('$streamName/$name'));
    return SimRng(derived, streamName: '$streamName/$name');
  }

  /// Number of draws taken so far. Handy in tests and in the debug panel.
  int get draws => _calls;

  int _next() {
    var x = _s0;
    final y = _s1;
    _s0 = y;
    x ^= (x << 23) & _mask64;
    final s1 = (x ^ y ^ (x >>> 17) ^ (y >>> 26)) & _mask64;
    _s1 = s1;
    _calls++;
    return (s1 + y) & _mask64;
  }

  /// Uniform double in [0, 1).
  double nextDouble() => (_next() >>> 11) / 9007199254740992.0;

  /// Uniform int in [min, max] (inclusive).
  int range(int min, int max) {
    if (max <= min) return min;
    return min + (nextDouble() * (max - min + 1)).floor();
  }

  /// Uniform double in [min, max).
  double rangeDouble(double min, double max) => min + nextDouble() * (max - min);

  /// True with probability [p] (clamped to [0, 1]).
  bool chance(double p) {
    if (p <= 0) return false;
    if (p >= 1) return true;
    return nextDouble() < p;
  }

  /// Picks one element, or null for an empty list.
  T? pickOrNull<T>(List<T> items) => items.isEmpty ? null : items[range(0, items.length - 1)];

  T pick<T>(List<T> items) {
    if (items.isEmpty) {
      throw ArgumentError('SimRng.pick needs at least one item');
    }
    return items[range(0, items.length - 1)];
  }

  /// Approximately normal(mean, sd).
  double gaussian([double mean = 0, double sd = 1]) {
    final u1 = math.max(nextDouble(), 1e-12);
    final u2 = nextDouble();
    final z = math.sqrt(-2.0 * math.log(u1)) * math.cos(2 * math.pi * u2);
    return mean + z * sd;
  }

  /// Returns a shuffled copy of [items].
  List<T> shuffled<T>(List<T> items) {
    final out = List<T>.from(items);
    for (var i = out.length - 1; i > 0; i--) {
      final j = range(0, i);
      final tmp = out[i];
      out[i] = out[j];
      out[j] = tmp;
    }
    return out;
  }

  /// Weighted pick; negative weights are treated as zero.
  T weighted<T>(List<T> items, List<double> weights) {
    if (items.isEmpty) throw ArgumentError('SimRng.weighted needs items');
    var total = 0.0;
    for (final w in weights) {
      total += w < 0 ? 0 : w;
    }
    if (total <= 0) return pick(items);
    var roll = nextDouble() * total;
    for (var i = 0; i < items.length; i++) {
      final w = weights[i] < 0 ? 0.0 : weights[i];
      roll -= w;
      if (roll <= 0) return items[i];
    }
    return items.last;
  }

  Map<String, Object?> toJson() => {
        'seed': baseSeed,
        'stream': streamName,
        's0': _s0,
        's1': _s1,
        'calls': _calls,
      };

  static SimRng fromJson(Map<String, Object?> json) => SimRng._restore(
        (json['seed'] as num?)?.toInt() ?? 0,
        json['stream'] as String? ?? 'root',
        (json['s0'] as num?)?.toInt() ?? 1,
        (json['s1'] as num?)?.toInt() ?? 2,
        (json['calls'] as num?)?.toInt() ?? 0,
      );

  static int hashString(String value) => _hashString(value);

  static int _hashString(String value) {
    var hash = 0xCBF29CE484222325;
    for (final unit in value.codeUnits) {
      hash ^= unit & _mask32;
      hash = (hash * 0x100000001B3) & _mask64;
    }
    return hash & _mask64;
  }

  static int _mix64(int z) {
    z = (z + 0x9E3779B97F4A7C15) & _mask64;
    z = ((z ^ (z >>> 30)) * 0xBF58476D1CE4E5B9) & _mask64;
    z = ((z ^ (z >>> 27)) * 0x94D049BB133111EB) & _mask64;
    return (z ^ (z >>> 31)) & _mask64;
  }
}
