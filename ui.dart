import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'store.dart';
import 'strings.dart';

const kBg = Color(0xFF0A1128);
const kSurface = Color(0xFF121C3A);
const kSurface2 = Color(0xFF1B2850);
const kBlue = Color(0xFF2D7DFF);
const kCyan = Color(0xFF38BDF8);
const kGreen = Color(0xFF22C55E);
const kRed = Color(0xFFEF4444);
const kMuted = Color(0xFF93A4C8);

const catIcons = {
  'gk': Icons.public_rounded,
  'his': Icons.account_balance_rounded,
  'sci': Icons.science_rounded,
  'tech': Icons.memory_rounded,
  'phy': Icons.bolt_rounded,
};
const catColors = {
  'gk': Color(0xFF38BDF8),
  'his': Color(0xFFF59E0B),
  'sci': Color(0xFF22C55E),
  'tech': Color(0xFFA78BFA),
  'phy': Color(0xFFF43F5E),
};

final appTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorScheme: ColorScheme.fromSeed(seedColor: kBlue, brightness: Brightness.dark).copyWith(primary: kBlue, surface: kSurface),
  scaffoldBackgroundColor: kBg,
  appBarTheme: const AppBarTheme(backgroundColor: kBg, elevation: 0, scrolledUnderElevation: 0),
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: kSurface,
    indicatorColor: kBlue.withValues(alpha: 0.3),
  ),
);

/// Membangun ulang widget saat state aplikasi (bahasa, data) berubah.
class Obs extends StatelessWidget {
  const Obs(this.builder, {super.key});
  final WidgetBuilder builder;
  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: app, builder: (c, _) => builder(c));
}

void click() {
  if (app.sound) SystemSound.play(SystemSoundType.click);
}

void buzz() {
  if (app.sound) HapticFeedback.heavyImpact();
}

Route<T> fade<T>(Widget page) => PageRouteBuilder<T>(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: const Duration(milliseconds: 250),
      transitionsBuilder: (_, a, __, child) => FadeTransition(
        opacity: a,
        child: SlideTransition(position: Tween(begin: const Offset(0, 0.04), end: Offset.zero).animate(a), child: child),
      ),
    );

Future<bool> confirm(BuildContext c, String msg) async =>
    await showDialog<bool>(
      context: c,
      builder: (d) => AlertDialog(
        content: Text(msg),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: Text(t('no'))),
          FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(t('yes'))),
        ],
      ),
    ) ??
    false;

String fmtDate(DateTime d) {
  String p(int n) => n.toString().padLeft(2, '0');
  return '${p(d.day)}/${p(d.month)}/${d.year}  ${p(d.hour)}:${p(d.minute)}';
}

class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.onTap, this.color, this.border, this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final VoidCallback? onTap;
  final Color? color;
  final BorderSide? border;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Material(
        color: color ?? kSurface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: border ?? BorderSide.none),
        child: InkWell(
          onTap: onTap == null
              ? null
              : () {
                  click();
                  onTap!();
                },
          child: Padding(padding: padding, child: child),
        ),
      );
}

class QuizLogo extends StatelessWidget {
  const QuizLogo({super.key, this.size = 96});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [kSurface2, kBg]),
          border: Border.all(color: kCyan, width: size * 0.03),
          boxShadow: [BoxShadow(color: kBlue.withValues(alpha: 0.55), blurRadius: size * 0.35, spreadRadius: size * 0.02)],
        ),
        child: ShaderMask(
          shaderCallback: (r) => const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [kCyan, kBlue]).createShader(r),
          child: Text('?', style: TextStyle(fontSize: size * 0.62, fontWeight: FontWeight.w900, color: Colors.white, height: 1)),
        ),
      );
}

class LangPicker extends StatelessWidget {
  const LangPicker({super.key});
  @override
  Widget build(BuildContext context) => Obs((_) => SegmentedButton<String>(
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(value: 'id', label: Text('Indonesia')),
          ButtonSegment(value: 'en', label: Text('English')),
        ],
        selected: {app.lang},
        onSelectionChanged: (s) => app.setLang(s.first),
      ));
}
