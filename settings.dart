import 'package:flutter/material.dart';

import '../store.dart';
import '../strings.dart';
import '../ui.dart';
import 'about.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool busy = false;
  String? msg;

  Future<void> _editName(BuildContext c) async {
    final ctl = TextEditingController(text: app.name);
    final n = await showDialog<String>(
      context: c,
      builder: (d) => AlertDialog(
        title: Text(t('change_name')),
        content: TextField(controller: ctl, maxLength: 20, autofocus: true, textCapitalization: TextCapitalization.words),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: Text(t('cancel'))),
          FilledButton(onPressed: () => Navigator.pop(d, ctl.text.trim()), child: Text(t('save'))),
        ],
      ),
    );
    if (n != null && n.isNotEmpty) app.setName(n);
  }

  Future<void> _update(BuildContext c) async {
    setState(() => busy = true);
    final r = await app.updateContent();
    if (!mounted) return;
    setState(() {
      busy = false;
      msg = r;
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t(r))));
  }

  Widget _head(String s) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 6, left: 4),
        child: Text(s, style: const TextStyle(color: kCyan, fontWeight: FontWeight.bold)),
      );

  @override
  Widget build(BuildContext context) => Obs((c) => ListView(padding: const EdgeInsets.all(20), children: [
        Text(t('settings'), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        _head(t('profile')),
        Panel(
          onTap: () => _editName(c),
          child: Row(children: [
            const Icon(Icons.person_rounded, color: kCyan),
            const SizedBox(width: 14),
            Expanded(child: Text(app.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
            const Icon(Icons.edit_rounded, size: 20, color: kMuted),
          ]),
        ),
        _head(t('language')),
        const LangPicker(),
        _head(t('sound_fx')),
        Panel(
          padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.volume_up_rounded, color: kCyan),
            title: Text(t('sound_fx')),
            subtitle: Text(t('sound_d')),
            value: app.sound,
            onChanged: (v) {
              app.setSound(v);
              click();
            },
          ),
        ),
        _head(t('content')),
        Panel(
          onTap: busy ? null : () => _update(c),
          child: Row(children: [
            busy
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3))
                : const Icon(Icons.system_update_rounded, color: kCyan),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t('check_update'), style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(busy ? t('checking') : msg != null ? t(msg!) : t('update_desc'), style: const TextStyle(color: kMuted, fontSize: 13)),
              ]),
            ),
          ]),
        ),
        _head(t('about')),
        Panel(
          onTap: () => Navigator.push(c, fade(const AboutPage())),
          child: Row(children: [
            const Icon(Icons.info_outline_rounded, color: kCyan),
            const SizedBox(width: 14),
            Expanded(child: Text(t('about'))),
            const Icon(Icons.chevron_right_rounded, color: kMuted),
          ]),
        ),
      ]));
}
