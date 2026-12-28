import 'dart:math' as math;

enum MathOp {
  add('+', 1),
  sub('−', 2),
  mul('×', 4),
  div('÷', 8);

  final String symbol;
  final int bit;

  const MathOp(this.symbol, this.bit);
}

const int kParenBit = 16;
const int kAllSymbolsMask = 31;

/// Represents a single pair of parentheses wrapping digits [start..end] inclusive.
/// Valid spans cover 2 or 3 consecutive digits out of 4:
/// (0,1), (1,2), (2,3), (0,2), (1,3).
class ParenSpan {
  final int start;
  final int end;

  const ParenSpan(this.start, this.end);

  bool get isValid =>
      start >= 0 && end <= 3 && end > start && !(start == 0 && end == 3);

  static const List<ParenSpan> allValid = [
    ParenSpan(0, 1),
    ParenSpan(1, 2),
    ParenSpan(2, 3),
    ParenSpan(0, 2),
    ParenSpan(1, 3),
  ];

  @override
  bool operator ==(Object other) =>
      other is ParenSpan && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'ParenSpan($start, $end)';
}

/// Exact rational number (numerator / denominator) to guarantee zero floating-point errors.
class Rational {
  final int num;
  final int den;

  const Rational._(this.num, this.den);

  factory Rational(int n, [int d = 1]) {
    if (d == 0) {
      throw ArgumentError('Division by zero');
    }
    if (n == 0) return const Rational._(0, 1);
    if (d < 0) {
      n = -n;
      d = -d;
    }
    final g = _gcd(n.abs(), d);
    return Rational._(n ~/ g, d ~/ g);
  }

  static int _gcd(int a, int b) {
    while (b != 0) {
      final t = a % b;
      a = b;
      b = t;
    }
    return a == 0 ? 1 : a;
  }

  bool get isInteger => den == 1;

  bool equalsInt(int target) => den == 1 && num == target;

  Rational operator +(Rational o) => Rational(num * o.den + o.num * den, den * o.den);
  Rational operator -(Rational o) => Rational(num * o.den - o.num * den, den * o.den);
  Rational operator *(Rational o) => Rational(num * o.num, den * o.den);

  Rational? divide(Rational o) {
    if (o.num == 0) return null;
    return Rational(num * o.den, den * o.num);
  }

  double toDouble() => num / den;

  /// Friendly display for evaluated result feedback (e.g. "20", "12.5", "19/3").
  String format() {
    if (den == 1) return '$num';
    // Check if denominator divides 100 cleanly (terminating up to 2 decimal places)
    if (100 % den == 0) {
      final double v = num / den;
      final s = v.toStringAsFixed(2);
      return s.endsWith('0') ? s.substring(0, s.length - 1) : s;
    }
    return '$num/$den';
  }

  @override
  bool operator ==(Object other) =>
      other is Rational && other.num == num && other.den == den;

  @override
  int get hashCode => Object.hash(num, den);

  @override
  String toString() => den == 1 ? '$num' : '$num/$den';
}

class LevelDef {
  final List<int> digits;
  final int allowedMask;

  const LevelDef({
    required this.digits,
    required this.allowedMask,
  });

  factory LevelDef.unpack(int packed) {
    final mask = packed & 31;
    final d3 = (packed >> 5) & 15;
    final d2 = (packed >> 9) & 15;
    final d1 = (packed >> 13) & 15;
    final d0 = (packed >> 17) & 15;
    return LevelDef(digits: [d0, d1, d2, d3], allowedMask: mask);
  }

  bool isOpAllowed(MathOp op) => (allowedMask & op.bit) != 0;
  bool get isParenAllowed => (allowedMask & kParenBit) != 0;
}

class SolvedExpression {
  final List<int> digits;
  final List<MathOp> ops;
  final ParenSpan? paren;

  const SolvedExpression({
    required this.digits,
    required this.ops,
    this.paren,
  });

  String format() {
    final sb = StringBuffer();
    for (int i = 0; i < 4; i++) {
      if (paren != null && paren!.start == i) sb.write('(');
      sb.write(digits[i]);
      if (paren != null && paren!.end == i) sb.write(')');
      if (i < 3) {
        sb.write(' ${ops[i].symbol} ');
      }
    }
    return sb.toString();
  }
}

class EvalDetails {
  final Rational value;
  final bool usedFraction;

  const EvalDetails(this.value, this.usedFraction);
}

class MathEvaluator {
  static Rational? _apply(Rational a, MathOp op, Rational b) {
    switch (op) {
      case MathOp.add:
        return a + b;
      case MathOp.sub:
        return a - b;
      case MathOp.mul:
        return a * b;
      case MathOp.div:
        return a.divide(b);
    }
  }

  static EvalDetails? _evalFlat(List<Rational> nums, List<MathOp> ops) {
    final vals = List<Rational>.from(nums);
    final o = List<MathOp>.from(ops);
    bool usedFrac = false;

    // Pass 1: × and ÷ left-to-right
    int i = 0;
    while (i < o.length) {
      if (o[i] == MathOp.mul || o[i] == MathOp.div) {
        final res = _apply(vals[i], o[i], vals[i + 1]);
        if (res == null) return null;
        if (!res.isInteger) usedFrac = true;
        vals.replaceRange(i, i + 2, [res]);
        o.removeAt(i);
      } else {
        i++;
      }
    }

    // Pass 2: + and − left-to-right
    Rational acc = vals[0];
    for (int j = 0; j < o.length; j++) {
      final res = _apply(acc, o[j], vals[j + 1]);
      if (res == null) return null;
      if (!res.isInteger) usedFrac = true;
      acc = res;
    }

    return EvalDetails(acc, usedFrac);
  }

  /// Evaluates 4 digits with 3 binary operators and an optional single pair of parentheses.
  /// Returns null on division by zero or invalid input.
  static EvalDetails? evaluateDetailed(
    List<int> digits,
    List<MathOp> ops,
    ParenSpan? paren,
  ) {
    if (digits.length != 4 || ops.length != 3) return null;
    final rNums = [for (final d in digits) Rational(d)];

    if (paren == null) {
      return _evalFlat(rNums, ops);
    }
    if (!paren.isValid) return null;

    final sub = _evalFlat(
      rNums.sublist(paren.start, paren.end + 1),
      ops.sublist(paren.start, paren.end),
    );
    if (sub == null) return null;

    final reducedNums = <Rational>[
      ...rNums.sublist(0, paren.start),
      sub.value,
      ...rNums.sublist(paren.end + 1),
    ];
    final reducedOps = <MathOp>[
      ...ops.sublist(0, paren.start),
      ...ops.sublist(paren.end),
    ];

    final outer = _evalFlat(reducedNums, reducedOps);
    if (outer == null) return null;
    return EvalDetails(outer.value, sub.usedFraction || outer.usedFraction);
  }

  static Rational? evaluate(
    List<int> digits,
    List<MathOp> ops,
    ParenSpan? paren,
  ) {
    return evaluateDetailed(digits, ops, paren)?.value;
  }
}

class PuzzleSolver {
  /// Finds a clean valid solution for [digits] reaching [target] under [allowedMask].
  /// Prefers solutions without parentheses and without fractional intermediates.
  static SolvedExpression? solve(List<int> digits, int target, int allowedMask) {
    final allowedOps = [
      for (final op in MathOp.values)
        if ((allowedMask & op.bit) != 0) op,
    ];
    if (allowedOps.isEmpty) return null;
    final allowParen = (allowedMask & kParenBit) != 0;

    final perms = _uniquePermutations(digits);

    SolvedExpression? bestParenInt;
    SolvedExpression? bestNoParenFrac;
    SolvedExpression? bestParenFrac;

    for (final p in perms) {
      for (final o0 in allowedOps) {
        for (final o1 in allowedOps) {
          for (final o2 in allowedOps) {
            final ops = [o0, o1, o2];
            // Check without parentheses first
            final res = MathEvaluator.evaluateDetailed(p, ops, null);
            if (res != null && res.value.equalsInt(target)) {
              final sol = SolvedExpression(digits: p, ops: ops, paren: null);
              if (!res.usedFraction) {
                return sol; // Ideal: no parens, pure integer steps
              }
              bestNoParenFrac ??= sol;
            }

            if (allowParen) {
              for (final span in ParenSpan.allValid) {
                final resP = MathEvaluator.evaluateDetailed(p, ops, span);
                if (resP != null && resP.value.equalsInt(target)) {
                  final sol = SolvedExpression(digits: p, ops: ops, paren: span);
                  if (!resP.usedFraction) {
                    bestParenInt ??= sol;
                  } else {
                    bestParenFrac ??= sol;
                  }
                }
              }
            }
          }
        }
      }
    }

    return bestParenInt ?? bestNoParenFrac ?? bestParenFrac;
  }

  /// Checks if the puzzle has ANY solution without parentheses under [allowedMask].
  static bool needsParentheses(List<int> digits, int target, int allowedMask) {
    final noParenMask = allowedMask & ~kParenBit;
    return solve(digits, target, noParenMask) == null;
  }

  static List<List<int>> _uniquePermutations(List<int> items) {
    final sorted = List<int>.from(items)..sort();
    final results = <List<int>>[];
    final used = List<bool>.filled(sorted.length, false);
    final current = <int>[];

    void backtrack() {
      if (current.length == sorted.length) {
        results.add(List<int>.from(current));
        return;
      }
      for (int i = 0; i < sorted.length; i++) {
        if (used[i]) continue;
        if (i > 0 && sorted[i] == sorted[i - 1] && !used[i - 1]) continue;
        used[i] = true;
        current.add(sorted[i]);
        backtrack();
        current.removeLast();
        used[i] = false;
      }
    }

    backtrack();
    return results;
  }

  /// Generates a fresh random solvable level for free/infinite play.
  static LevelDef generateRandomLevel(int target, math.Random rng) {
    for (int attempt = 0; attempt < 500; attempt++) {
      final d = [
        rng.nextInt(10),
        rng.nextInt(10),
        rng.nextInt(10),
        rng.nextInt(10),
      ];
      if (solve(d, target, kAllSymbolsMask) != null) {
        return LevelDef(digits: d, allowedMask: kAllSymbolsMask);
      }
    }
    return const LevelDef(digits: [5, 5, 5, 5], allowedMask: kAllSymbolsMask);
  }
}
