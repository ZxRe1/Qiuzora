const cats = ['gk', 'his', 'sci', 'tech', 'phy'];

/// Teks dwibahasa ditulis 'indonesia|english'. opts[0] = jawaban benar (diacak saat main).
class Q {
  const Q(this.cat, this.diff, this.text, this.opts);
  final String cat;
  final int diff; // 0 easy, 1 medium, 2 hard
  final String text;
  final List<String> opts;
}

class Lesson {
  const Lesson(this.id, this.cat, this.title, this.summary, this.body, this.cards);
  final String id, cat, title, summary, body;
  final List<List<String>> cards; // [pertanyaan, jawaban]
}

class GameRecord {
  const GameRecord(this.cat, this.diff, this.timed, this.score, this.correct, this.total, this.date);
  final String cat;
  final int diff;
  final bool timed;
  final int score, correct, total;
  final DateTime date;

  Map<String, dynamic> toJson() => {
        'c': cat, 'd': diff, 't': timed, 's': score, 'k': correct, 'n': total,
        'at': date.millisecondsSinceEpoch,
      };

  factory GameRecord.fromJson(Map<String, dynamic> j) => GameRecord(
        j['c'] as String, j['d'] as int, j['t'] as bool, j['s'] as int,
        j['k'] as int, j['n'] as int,
        DateTime.fromMillisecondsSinceEpoch(j['at'] as int),
      );
}
