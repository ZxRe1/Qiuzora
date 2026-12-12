import 'package:flutter/material.dart';

import 'pages/history.dart';
import 'pages/home.dart';
import 'pages/learn.dart';
import 'pages/play.dart';
import 'pages/settings.dart';
import 'pages/welcome.dart';
import 'store.dart';
import 'strings.dart';
import 'ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await app.load();
  runApp(const QuizoraApp());
}

class QuizoraApp extends StatelessWidget {
  const QuizoraApp({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (_, __) => MaterialApp(
          title: 'QUIZORA',
          debugShowCheckedModeBanner: false,
          theme: appTheme,
          home: app.onboarded ? const Shell() : const Welcome(),
        ),
      );
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0, playCat = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomePage(go: (i) => setState(() => tab = i), play: (c) => setState(() { playCat = c; tab = 2; })),
      LearnPage(),
      PlayPage(initCat: playCat),
      HistoryPage(),
      SettingsPage(),
    ];
    return Obs((_) => Scaffold(
          body: SafeArea(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: KeyedSubtree(key: ValueKey('$tab-$playCat'), child: pages[tab]),
            ),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: (i) {
              click();
              setState(() => tab = i);
            },
            destinations: [
              NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home_rounded), label: t('home')),
              NavigationDestination(icon: const Icon(Icons.menu_book_outlined), selectedIcon: const Icon(Icons.menu_book_rounded), label: t('learn')),
              NavigationDestination(icon: const Icon(Icons.play_circle_outline), selectedIcon: const Icon(Icons.play_circle_rounded), label: t('play')),
              NavigationDestination(icon: const Icon(Icons.history), selectedIcon: const Icon(Icons.history_rounded), label: t('history')),
              NavigationDestination(icon: const Icon(Icons.settings_outlined), selectedIcon: const Icon(Icons.settings_rounded), label: t('settings')),
            ],
          ),
        ));
  }
}
