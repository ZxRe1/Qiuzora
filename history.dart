import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../strings.dart';
import '../ui.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) => Obs((c) => ListView(padding: const EdgeInsets.all(20), children: [
        Row(children: [
          Expanded(child: Text(t('history'), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold))),
          IconButton(
            tooltip: t('clear_history'),
            onPressed: app.history.isEmpty
                ? null
                : () async {
                    if (await confirm(c, t('clear_q'))) app.clearHistory();
                  },
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ]),
        const SizedBox(height: 10),
        Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.emoji_events_rounded, color: Color(0xFFFBBF24)),
              const SizedBox(width: 8),
              Text(t('records'), style: const TextStyle(fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 10),
            for (final k in cats)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  Icon(catIcons[k], size: 18, color: catColors[k]),
                  const SizedBox(width: 10),
                  Expanded(child: Text(t('cat_$k'))),
                  Text('${app.best[k] ?? 0}', style: const TextStyle(fontWeight: FontWeight.bold, color: kCyan)),
                ]),
              ),
          ]),
        ),
        const SizedBox(height: 14),
        if (app.history.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Text(t('no_history'), textAlign: TextAlign.center, style: const TextStyle(color: kMuted))),
        for (final r in app.history)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Panel(
              child: Row(children: [
                Icon(catIcons[r.cat], color: catColors[r.cat]),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t('cat_${r.cat}'), style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text('${t('diff_${r.diff}')} • ${r.timed ? t('mode_chal') : t('mode_relax')}', style: const TextStyle(color: kMuted, fontSize: 13)),
                    Text(fmtDate(r.date), style: const TextStyle(color: kMuted, fontSize: 12)),
                  ]),
                ),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text('${r.score}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: kCyan)),
                  Text('${r.correct}/${r.total}', style: const TextStyle(color: kMuted, fontSize: 13)),
                ]),
              ]),
            ),
          ),
      ]));
}
