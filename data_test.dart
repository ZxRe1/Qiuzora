import 'package:flutter_test/flutter_test.dart';
import 'package:quizora/data/lessons.dart';
import 'package:quizora/data/questions.dart';
import 'package:quizora/models.dart';

void main() {
  test('setiap kategori dan level punya >= 10 soal valid', () {
    for (final c in cats) {
      for (var d = 0; d < 3; d++) {
        final l = kQuestions.where((q) => q.cat == c && q.diff == d).toList();
        expect(l.length >= 10, true, reason: '$c/$d');
        for (final q in l) {
          expect(q.opts.length, 4, reason: q.text);
          expect(q.opts.toSet().length, 4, reason: q.text);
        }
      }
    }
  });

  test('setiap kategori punya materi dengan flashcard', () {
    for (final c in cats) {
      final l = kLessons.where((x) => x.cat == c).toList();
      expect(l.isNotEmpty, true);
      for (final x in l) {
        expect(x.cards.isNotEmpty, true);
      }
    }
  });
}
