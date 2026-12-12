import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../strings.dart';
import '../ui.dart';

const kLimit = [20, 15, 12]; // detik per soal di mode Tantangan: easy, medium, hard

/// 10 soal acak sesuai level; bila stok level kurang, diisi dari level lain.
List<Q> pickQuestions(String cat, int diff) {
  final r = Random();
  final all = app.questions;
  final a = all.where((q) => q.cat == cat && q.diff == diff).toList()..shuffle(r);
  if (a.length < 10) a.addAll(all.where((q) => q.cat == cat && q.diff != diff).toList()..shuffle(r));
  return a.take(10).toList();
}

class PlayPage extends StatefulWidget {
  const PlayPage({super.key, this.initCat = 0});
  final int initCat;
  @override
  State<PlayPage> createState() => _PlayPageState();
}

class _PlayPageState extends State<PlayPage> {
  late int cat = widget.initCat;
  int diff = 0;
  bool timed = false;

  @override
  Widget build(BuildContext context) => Obs((c) => ListView(padding: const EdgeInsets.all(20), children: [
        Text(t('play'), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Text(t('choose_cat'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 10),
        for (var i = 0; i < cats.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Panel(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: cat == i ? const BorderSide(color: kBlue, width: 2) : null,
              onTap: () => setState(() => cat = i),
              child: Row(children: [
                Icon(catIcons[cats[i]], color: catColors[cats[i]]),
                const SizedBox(width: 14),
                Expanded(child: Text(t('cat_${cats[i]}'), style: const TextStyle(fontSize: 16))),
                if (cat == i) const Icon(Icons.check_circle_rounded, color: kBlue),
              ]),
            ),
          ),
        const SizedBox(height: 12),
        Text(t('choose_diff'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 10),
        SegmentedButton<int>(
          segments: [for (var i = 0; i < 3; i++) ButtonSegment(value: i, label: Text(t('diff_$i')))],
          selected: {diff},
          onSelectionChanged: (s) {
            click();
            setState(() => diff = s.first);
          },
        ),
        const SizedBox(height: 18),
        Text(t('choose_mode'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 10),
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(value: false, label: Text(t('mode_relax')), icon: const Icon(Icons.spa_rounded)),
            ButtonSegment(value: true, label: Text(t('mode_chal')), icon: const Icon(Icons.timer_rounded)),
          ],
          selected: {timed},
          onSelectionChanged: (s) {
            click();
            setState(() => timed = s.first);
          },
        ),
        const SizedBox(height: 8),
        Text(timed ? '${t('mode_chal_d')} (${kLimit[diff]}s)' : t('mode_relax_d'), style: const TextStyle(color: kMuted)),
        const SizedBox(height: 22),
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
          onPressed: () {
            click();
            Navigator.push(c, fade(QuizPage(cat: cats[cat], diff: diff, timed: timed)));
          },
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(t('start_quiz')),
        ),
      ]));
}

class QuizPage extends StatefulWidget {
  const QuizPage({super.key, required this.cat, required this.diff, required this.timed});
  final String cat;
  final int diff;
  final bool timed;
  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  late final List<Q> qs = pickQuestions(widget.cat, widget.diff);
  late final List<List<int>> orders = [for (final _ in qs) ([0, 1, 2, 3]..shuffle())];
  int idx = 0, correct = 0, left = 0;
  int? sel; // null = belum dijawab, -1 = waktu habis
  Timer? _timer;

  int get _right => orders[idx].indexOf(0);
  int get _limit => kLimit[widget.diff];

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    if (!widget.timed) return;
    left = _limit;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (left <= 1) {
        setState(() => left = 0);
        _answer(-1);
      } else {
        setState(() => left--);
      }
    });
  }

  void _answer(int i) {
    if (sel != null) return;
    _timer?.cancel();
    final ok = i == _right;
    if (ok) {
      click();
    } else {
      buzz();
    }
    setState(() {
      sel = i;
      if (ok) correct++;
    });
  }

  void _next() {
    click();
    if (idx == qs.length - 1) {
      final score = correct * 10;
      final isNew = score > (app.best[widget.cat] ?? 0);
      app.addRecord(GameRecord(widget.cat, widget.diff, widget.timed, score, correct, qs.length, DateTime.now()));
      Navigator.pushReplacement(
          context, fade(ResultPage(cat: widget.cat, diff: widget.diff, timed: widget.timed, score: score, correct: correct, total: qs.length, isNew: isNew)));
      return;
    }
    setState(() {
      idx++;
      sel = null;
    });
    _startTimer();
  }

  Widget _option(int i, Q q) {
    final answered = sel != null;
    final isRight = i == _right;
    final isSel = sel == i;
    var border = kSurface2, fill = kSurface;
    if (answered && isRight) {
      border = kGreen;
      fill = kGreen.withValues(alpha: 0.15);
    } else if (answered && isSel) {
      border = kRed;
      fill = kRed.withValues(alpha: 0.15);
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: answered ? null : () => _answer(i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(16), border: Border.all(color: border, width: 2)),
          child: Row(children: [
            CircleAvatar(radius: 14, backgroundColor: kSurface2, child: Text('ABCD'[i], style: const TextStyle(fontWeight: FontWeight.bold))),
            const SizedBox(width: 12),
            Expanded(child: Text(L(q.opts[orders[idx][i]]), style: const TextStyle(fontSize: 16))),
            if (answered && isRight) const Icon(Icons.check_circle_rounded, color: kGreen),
            if (answered && isSel && !isRight) const Icon(Icons.cancel_rounded, color: kRed),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = qs[idx];
    final last = idx == qs.length - 1;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final ok = await confirm(context, t('quit_q'));
        if (ok && context.mounted) Navigator.pop(context);
      },
      child: Obs((_) => Scaffold(
            appBar: AppBar(title: Text('${t('cat_${widget.cat}')} • ${t('diff_${widget.diff}')}', style: const TextStyle(fontSize: 18))),
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Column(children: [
                  Row(children: [
                    Text('${idx + 1}/${qs.length}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const Spacer(),
                    Text('${t('score')}: ${correct * 10}', style: const TextStyle(color: kCyan, fontWeight: FontWeight.bold)),
                  ]),
                  const SizedBox(height: 8),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: (idx + (sel != null ? 1 : 0)) / qs.length),
                    duration: const Duration(milliseconds: 300),
                    builder: (_, v, __) => LinearProgressIndicator(value: v, minHeight: 8, borderRadius: BorderRadius.circular(8)),
                  ),
                  if (widget.timed) ...[
                    const SizedBox(height: 10),
                    Row(children: [
                      Icon(Icons.timer_rounded, size: 18, color: left <= 5 ? kRed : kCyan),
                      const SizedBox(width: 6),
                      Text('${left}s', style: TextStyle(fontWeight: FontWeight.bold, color: left <= 5 ? kRed : kCyan)),
                      const SizedBox(width: 10),
                      Expanded(child: LinearProgressIndicator(value: left / _limit, minHeight: 4, color: left <= 5 ? kRed : kCyan, borderRadius: BorderRadius.circular(4))),
                    ]),
                  ],
                  const SizedBox(height: 16),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: SingleChildScrollView(
                        key: ValueKey(idx),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          Panel(color: kSurface2, padding: const EdgeInsets.all(20), child: Text(L(q.text), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, height: 1.35))),
                          const SizedBox(height: 16),
                          for (var i = 0; i < 4; i++) _option(i, q),
                          if (sel == -1) Text(t('times_up'), textAlign: TextAlign.center, style: const TextStyle(color: kRed, fontWeight: FontWeight.bold)),
                        ]),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  sel == null
                      ? const SizedBox(height: 52)
                      : FilledButton(
                          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                          onPressed: _next,
                          child: Text(last ? t('finish') : t('next')),
                        ),
                ]),
              ),
            ),
          )),
    );
  }
}

class ResultPage extends StatelessWidget {
  const ResultPage({super.key, required this.cat, required this.diff, required this.timed, required this.score, required this.correct, required this.total, required this.isNew});
  final String cat;
  final int diff, score, correct, total;
  final bool timed, isNew;

  @override
  Widget build(BuildContext context) => Obs((c) => Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const Icon(Icons.emoji_events_rounded, size: 80, color: Color(0xFFFBBF24)),
                if (isNew)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(t('new_record'), textAlign: TextAlign.center, style: const TextStyle(color: kGreen, fontWeight: FontWeight.bold, fontSize: 18)),
                  ),
                TweenAnimationBuilder<int>(
                  tween: IntTween(begin: 0, end: score),
                  duration: const Duration(milliseconds: 900),
                  builder: (_, v, __) => Text('$v', textAlign: TextAlign.center, style: const TextStyle(fontSize: 76, fontWeight: FontWeight.w900, color: kCyan)),
                ),
                Text(t('points'), textAlign: TextAlign.center, style: const TextStyle(color: kMuted)),
                const SizedBox(height: 16),
                Text('${t('correct_ans')}: $correct/$total', textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(correct >= 8 ? t('res_great') : correct >= 5 ? t('res_good') : t('res_try'), textAlign: TextAlign.center, style: const TextStyle(color: kMuted)),
                const SizedBox(height: 32),
                FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  onPressed: () {
                    click();
                    Navigator.pushReplacement(c, fade(QuizPage(cat: cat, diff: diff, timed: timed)));
                  },
                  icon: const Icon(Icons.replay_rounded),
                  label: Text(t('play_again')),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  onPressed: () {
                    click();
                    Navigator.popUntil(c, (r) => r.isFirst);
                  },
                  child: Text(t('to_home')),
                ),
              ]),
            ),
          ),
        ),
      ));
}
