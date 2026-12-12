import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../strings.dart';
import '../ui.dart';

class LearnPage extends StatefulWidget {
  const LearnPage({super.key});
  @override
  State<LearnPage> createState() => _LearnPageState();
}

class _LearnPageState extends State<LearnPage> {
  String q = '';
  String f = 'all'; // all, bm, atau id kategori

  List<Lesson> _list() {
    final k = q.trim().toLowerCase();
    return app.lessons.where((l) {
      if (f == 'bm' && !app.bookmarks.contains(l.id)) return false;
      if (f != 'all' && f != 'bm' && l.cat != f) return false;
      return k.isEmpty || '${L(l.title)} ${L(l.summary)} ${L(l.body)}'.toLowerCase().contains(k);
    }).toList();
  }

  @override
  Widget build(BuildContext context) => Obs((c) {
        final list = _list();
        final total = app.lessons.length;
        return ListView(padding: const EdgeInsets.all(20), children: [
          Text(t('learn'), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          Panel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t('learn_progress'), style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              LinearProgressIndicator(value: total == 0 ? 0 : app.learnedCount / total, minHeight: 8, borderRadius: BorderRadius.circular(8)),
              const SizedBox(height: 8),
              Text('${app.learnedCount}/$total ${t('lessons_done')}  •  ${app.knownCount}/${app.cardCount} ${t('cards_known')}',
                  style: const TextStyle(color: kMuted, fontSize: 13)),
            ]),
          ),
          const SizedBox(height: 14),
          TextField(
            onChanged: (v) => setState(() => q = v),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search_rounded),
              hintText: t('search_ph'),
              filled: true,
              fillColor: kSurface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (final k in ['all', 'bm', ...cats])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(k == 'all' ? t('all') : k == 'bm' ? t('bookmarks') : t('cat_$k')),
                    selected: f == k,
                    onSelected: (_) {
                      click();
                      setState(() => f = k);
                    },
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 10),
          FilledButton.tonalIcon(
            onPressed: list.isEmpty ? null : () => Navigator.push(c, fade(FlashcardsPage(list))),
            icon: const Icon(Icons.style_rounded),
            label: Text(t('flashcards')),
          ),
          const SizedBox(height: 14),
          if (list.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Text(t('no_lessons'), textAlign: TextAlign.center, style: const TextStyle(color: kMuted))),
          for (final l in list)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Panel(
                padding: const EdgeInsets.fromLTRB(16, 12, 6, 12),
                onTap: () => Navigator.push(c, fade(LessonPage(l))),
                child: Row(children: [
                  Icon(catIcons[l.cat], color: catColors[l.cat]),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(L(l.title), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(L(l.summary), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: kMuted, fontSize: 13)),
                    ]),
                  ),
                  if (app.learned.contains(l.id)) const Icon(Icons.check_circle_rounded, color: kGreen, size: 20),
                  IconButton(
                    onPressed: () {
                      click();
                      app.setBookmark(l.id, !app.bookmarks.contains(l.id));
                    },
                    icon: Icon(app.bookmarks.contains(l.id) ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                        color: app.bookmarks.contains(l.id) ? kCyan : kMuted),
                  ),
                ]),
              ),
            ),
        ]);
      });
}

class LessonPage extends StatelessWidget {
  const LessonPage(this.l, {super.key});
  final Lesson l;

  @override
  Widget build(BuildContext context) => Obs((c) {
        final bm = app.bookmarks.contains(l.id);
        final done = app.learned.contains(l.id);
        return Scaffold(
          appBar: AppBar(
            title: Text(L(l.title), overflow: TextOverflow.ellipsis),
            actions: [
              IconButton(
                onPressed: () {
                  click();
                  app.setBookmark(l.id, !bm);
                },
                icon: Icon(bm ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, color: bm ? kCyan : null),
              ),
            ],
          ),
          body: ListView(padding: const EdgeInsets.all(20), children: [
            Row(children: [
              Icon(catIcons[l.cat], color: catColors[l.cat], size: 20),
              const SizedBox(width: 8),
              Text(t('cat_${l.cat}'), style: TextStyle(color: catColors[l.cat], fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 14),
            Panel(
              color: kSurface2,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t('summary'), style: const TextStyle(color: kCyan, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(L(l.summary), style: const TextStyle(fontSize: 16)),
              ]),
            ),
            const SizedBox(height: 16),
            Text(L(l.body), style: const TextStyle(fontSize: 16, height: 1.6)),
            const SizedBox(height: 24),
            FilledButton.tonalIcon(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              onPressed: l.cards.isEmpty ? null : () => Navigator.push(c, fade(FlashcardsPage([l]))),
              icon: const Icon(Icons.style_rounded),
              label: Text(t('flashcards')),
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50), backgroundColor: done ? kGreen : kBlue),
              onPressed: () {
                click();
                app.setLearned(l.id, !done);
              },
              icon: Icon(done ? Icons.check_circle_rounded : Icons.check_rounded),
              label: Text(done ? t('is_done') : t('mark_done')),
            ),
          ]),
        );
      });
}

class FlashcardsPage extends StatefulWidget {
  const FlashcardsPage(this.lessons, {super.key});
  final List<Lesson> lessons;
  @override
  State<FlashcardsPage> createState() => _FlashcardsPageState();
}

class _FlashcardsPageState extends State<FlashcardsPage> {
  late final List<MapEntry<Lesson, int>> cards = [
    for (final l in widget.lessons)
      for (var i = 0; i < l.cards.length; i++) MapEntry(l, i),
  ];
  int i = 0;
  bool flip = false;

  void _mark(bool know) {
    click();
    final e = cards[i];
    app.setKnown('${e.key.id}#${e.value}', know);
    setState(() {
      i++;
      flip = false;
    });
  }

  @override
  Widget build(BuildContext context) => Obs((c) {
        final done = i >= cards.length;
        return Scaffold(
          appBar: AppBar(title: Text(t('flashcards'))),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: done
                ? Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.celebration_rounded, size: 64, color: kCyan),
                      const SizedBox(height: 12),
                      Text(t('cards_done'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: () {
                          click();
                          setState(() => i = 0);
                        },
                        icon: const Icon(Icons.replay_rounded),
                        label: Text(t('restart')),
                      ),
                      TextButton(onPressed: () => Navigator.pop(c), child: Text(t('back'))),
                    ]),
                  )
                : Column(children: [
                    Text('${i + 1}/${cards.length}', style: const TextStyle(color: kMuted)),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(value: i / cards.length, minHeight: 6, borderRadius: BorderRadius.circular(6)),
                    const SizedBox(height: 20),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          click();
                          setState(() => flip = !flip);
                        },
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          transitionBuilder: (w, a) => ScaleTransition(scale: a, child: FadeTransition(opacity: a, child: w)),
                          child: Container(
                            key: ValueKey('$i-$flip'),
                            width: double.infinity,
                            height: double.infinity,
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: flip ? kSurface2 : kSurface,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: flip ? kCyan : kBlue, width: 2),
                            ),
                            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                              Text(flip ? t('answer') : t('question'), style: TextStyle(color: flip ? kCyan : kMuted, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 16),
                              Text(L(cards[i].key.cards[cards[i].value][flip ? 1 : 0]),
                                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                            ]),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (!flip)
                      Text(t('tap_flip'), style: const TextStyle(color: kMuted))
                    else
                      Row(children: [
                        Expanded(child: OutlinedButton(style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)), onPressed: () => _mark(false), child: Text(t('review_again')))),
                        const SizedBox(width: 10),
                        Expanded(child: FilledButton(style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)), onPressed: () => _mark(true), child: Text(t('i_know')))),
                      ]),
                  ]),
          ),
        );
      });
}
