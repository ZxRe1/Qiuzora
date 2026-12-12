import 'package:flutter/material.dart';

import '../store.dart';
import '../strings.dart';
import '../ui.dart';

class Welcome extends StatefulWidget {
  const Welcome({super.key});
  @override
  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> {
  bool nameStep = false;
  final c = TextEditingController();
  String? err;

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  void _save() {
    final n = c.text.trim();
    if (n.isEmpty) {
      setState(() => err = t('name_req'));
      return;
    }
    click();
    app.setName(n); // onboarded = name tidak kosong, MaterialApp pindah ke Home
  }

  Widget _wrap(Key k, List<Widget> children) => Center(
        key: k,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        ),
      );

  Widget _intro() => _wrap(const ValueKey('intro'), [
        const Align(alignment: Alignment.centerRight, child: LangPicker()),
        const SizedBox(height: 32),
        const Center(child: QuizLogo(size: 130)),
        const SizedBox(height: 28),
        const Text('QUIZORA', textAlign: TextAlign.center, style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: 6)),
        const Text('Brain Challenge', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, color: kCyan, letterSpacing: 2)),
        const SizedBox(height: 14),
        Text(t('tagline'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic)),
        const SizedBox(height: 16),
        Text(t('intro_desc'), textAlign: TextAlign.center, style: const TextStyle(color: kMuted, height: 1.5)),
        const SizedBox(height: 32),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
          onPressed: () {
            click();
            setState(() => nameStep = true);
          },
          child: Text(t('get_started')),
        ),
      ]);

  Widget _name() => _wrap(const ValueKey('name'), [
        const Center(child: QuizLogo(size: 80)),
        const SizedBox(height: 24),
        Text(t('your_name'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(t('name_hint'), textAlign: TextAlign.center, style: const TextStyle(color: kMuted)),
        const SizedBox(height: 20),
        TextField(
          controller: c,
          maxLength: 20,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) {
            if (err != null) setState(() => err = null);
          },
          onSubmitted: (_) => _save(),
          decoration: InputDecoration(
            hintText: t('name_ph'),
            errorText: err,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
          onPressed: _save,
          child: Text(t('start')),
        ),
      ]);

  @override
  Widget build(BuildContext context) => Obs((_) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: AnimatedSwitcher(duration: const Duration(milliseconds: 350), child: nameStep ? _name() : _intro()),
          ),
        ),
      ));
}
