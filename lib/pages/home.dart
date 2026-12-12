import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../strings.dart';
import '../ui.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.go, required this.play});
  final void Function(int tab) go;
  final void Function(int cat) play;

  Widget _stat(IconData i, String v, String l) => Expanded(
        child: Panel(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(children: [
            Icon(i, color: kCyan),
            const SizedBox(height: 6),
            Text(v, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(l, style: const TextStyle(color: kMuted, fontSize: 12), textAlign: TextAlign.center),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) => Obs((_) {
        final top = app.best.values.fold<int>(0, (a, b) => a > b ? a : b);
        final total = app.lessons.length;
        final pct = total == 0 ? 0 : (app.learnedCount * 100 / total).round();
        return ListView(padding: const EdgeInsets.all(20), children: [
          Row(children: [
            const QuizLogo(size: 56),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${t('hello')}, ${app.name}!', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                Text(t('tagline'), style: const TextStyle(color: kCyan, fontStyle: FontStyle.italic)),
              ]),
            ),
          ]),
          const SizedBox(height: 20),
          Row(children: [
            _stat(Icons.sports_esports_rounded, '${app.history.length}', t('played')),
            const SizedBox(width: 10),
            _stat(Icons.emoji_events_rounded, '$top', t('best')),
            const SizedBox(width: 10),
            _stat(Icons.school_rounded, '$pct%', t('learned_stat')),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: () {
                  click();
                  go(2);
                },
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(t('play_now')),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.tonalIcon(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: () {
                  click();
                  go(1);
                },
                icon: const Icon(Icons.menu_book_rounded),
                label: Text(t('learn_now')),
              ),
            ),
          ]),
          const SizedBox(height: 24),
          Text(t('records'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          for (var i = 0; i < cats.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Panel(
                onTap: () => play(i),
                child: Row(children: [
                  Icon(catIcons[cats[i]], color: catColors[cats[i]]),
                  const SizedBox(width: 14),
                  Expanded(child: Text(t('cat_${cats[i]}'), style: const TextStyle(fontSize: 16))),
                  Text('${app.best[cats[i]] ?? 0} ${t('pts')}', style: const TextStyle(fontWeight: FontWeight.bold, color: kCyan)),
                  const Icon(Icons.chevron_right_rounded, color: kMuted),
                ]),
              ),
            ),
        ]);
      });
}
