/// Shared spaced-repetition rules. Quran revision and English vocabulary use
/// the same maths but are stored in separate tables so they never mix.
enum Rating { difficult, medium, easy }

class Srs {
  /// Review gaps in days. Tune freely.
  static const steps = [1, 3, 7, 14, 30, 60];
  static const masteredFromStep = 4;

  static int nextStep(int step, Rating r) => switch (r) {
        Rating.difficult => 0,
        Rating.medium => step < 1 ? 1 : step,
        Rating.easy => (step + 2).clamp(0, steps.length - 1),
      };

  static int dueAt(int step, [DateTime? from]) {
    final n = from ?? DateTime.now();
    final day = DateTime(n.year, n.month, n.day).add(Duration(days: steps[step]));
    return day.millisecondsSinceEpoch;
  }

  static int startOfToday() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day).millisecondsSinceEpoch;
  }
}
