import 'package:flutter/material.dart';

import '../strings.dart';
import '../ui.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Text(k, style: const TextStyle(color: kMuted)),
          const Spacer(),
          Text(v, style: const TextStyle(fontWeight: FontWeight.bold)),
        ]),
      );

  @override
  Widget build(BuildContext context) => Obs((_) => Scaffold(
        appBar: AppBar(title: Text(t('about'))),
        body: ListView(padding: const EdgeInsets.all(24), children: [
          const Center(child: QuizLogo(size: 110)),
          const SizedBox(height: 20),
          const Text('QUIZORA', textAlign: TextAlign.center, style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 5)),
          const Text('Brain Challenge', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: kCyan, letterSpacing: 2)),
          const SizedBox(height: 8),
          Text(t('tagline'), textAlign: TextAlign.center, style: const TextStyle(fontStyle: FontStyle.italic)),
          const SizedBox(height: 20),
          Text(t('about_d'), textAlign: TextAlign.center, style: const TextStyle(color: kMuted, height: 1.5)),
          const SizedBox(height: 20),
          Panel(
            child: Column(children: [
              _row(t('version'), '1.0.0'),
              _row(t('developer'), 'Lipu Development'),
            ]),
          ),
          const SizedBox(height: 12),
          Panel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t('credits'), style: const TextStyle(fontWeight: FontWeight.bold, color: kCyan)),
              const SizedBox(height: 6),
              Text(t('credits_d'), style: const TextStyle(height: 1.5)),
            ]),
          ),
        ]),
      ));
}
