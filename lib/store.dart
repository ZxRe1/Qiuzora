import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/lessons.dart';
import 'data/questions.dart';
import 'models.dart';

// Ganti dengan URL JSON konten milikmu. Format ada di README.
const kUpdateUrl = 'https://raw.githubusercontent.com/lipu-dev/quizora-content/main/content.json';

final app = AppState();

class AppState extends ChangeNotifier {
  late final SharedPreferences _p;
  String name = '';
  String lang = 'id';
  bool sound = true;
  List<GameRecord> history = [];
  Map<String, int> best = {};
  Set<String> bookmarks = {}, learned = {}, known = {};
  List<Q> extraQ = [];
  List<Lesson> extraL = [];

  bool get onboarded => name.isNotEmpty;
  List<Q> get questions => [...kQuestions, ...extraQ];
  List<Lesson> get lessons => [...kLessons, ...extraL];
  int get learnedCount => lessons.where((l) => learned.contains(l.id)).length;
  int get cardCount => lessons.fold(0, (a, l) => a + l.cards.length);
  int get knownCount => lessons.fold(
      0, (a, l) => a + List.generate(l.cards.length, (i) => '${l.id}#$i').where(known.contains).length);

  Future<void> load() async {
    _p = await SharedPreferences.getInstance();
    name = _p.getString('name') ?? '';
    lang = _p.getString('lang') ?? 'id';
    sound = _p.getBool('sound') ?? true;
    bookmarks = (_p.getStringList('bm') ?? []).toSet();
    learned = (_p.getStringList('ln') ?? []).toSet();
    known = (_p.getStringList('kn') ?? []).toSet();
    try {
      history = (jsonDecode(_p.getString('hist') ?? '[]') as List)
          .map((e) => GameRecord.fromJson(e as Map<String, dynamic>))
          .toList();
      best = Map<String, int>.from(jsonDecode(_p.getString('best') ?? '{}') as Map);
    } catch (_) {} // data rusak: mulai kosong, jangan crash
    final x = _p.getString('extra');
    if (x != null) _parseExtra(x);
  }

  void setName(String n) {
    name = n.trim();
    _p.setString('name', name);
    notifyListeners();
  }

  void setLang(String l) {
    lang = l;
    _p.setString('lang', l);
    notifyListeners();
  }

  void setSound(bool v) {
    sound = v;
    _p.setBool('sound', v);
    notifyListeners();
  }

  void _flip(Set<String> s, String k, String pref, bool on) {
    on ? s.add(k) : s.remove(k);
    _p.setStringList(pref, s.toList());
    notifyListeners();
  }

  void setBookmark(String id, bool on) => _flip(bookmarks, id, 'bm', on);
  void setLearned(String id, bool on) => _flip(learned, id, 'ln', on);
  void setKnown(String id, bool on) => _flip(known, id, 'kn', on);

  void addRecord(GameRecord r) {
    if (r.score > (best[r.cat] ?? 0)) best[r.cat] = r.score;
    history.insert(0, r);
    if (history.length > 100) history.removeLast();
    _saveHistory();
    notifyListeners();
  }

  void clearHistory() {
    history = [];
    _saveHistory();
    notifyListeners();
  }

  void _saveHistory() {
    _p.setString('hist', jsonEncode(history.map((e) => e.toJson()).toList()));
    _p.setString('best', jsonEncode(best));
  }

  void _parseExtra(String s) {
    try {
      final j = jsonDecode(s) as Map<String, dynamic>;
      final qs = <Q>[], ls = <Lesson>[];
      for (final e in (j['questions'] as List? ?? [])) {
        try {
          final o = List<String>.from(e['o'] as List);
          if (o.length == 4 && o.toSet().length == 4 && cats.contains(e['c']) && (e['d'] as int) >= 0 && (e['d'] as int) <= 2) {
            qs.add(Q(e['c'] as String, e['d'] as int, e['q'] as String, o));
          }
        } catch (_) {}
      }
      for (final e in (j['lessons'] as List? ?? [])) {
        try {
          if (cats.contains(e['c'])) {
            ls.add(Lesson('x_${e['id']}', e['c'] as String, e['t'] as String, e['s'] as String, e['b'] as String,
                [for (final f in (e['f'] as List)) List<String>.from(f as List)]));
          }
        } catch (_) {}
      }
      extraQ = qs;
      extraL = ls;
    } catch (_) {}
  }

  /// Mengembalikan kunci string: upd_ok / upd_offline / upd_fail.
  Future<String> updateContent() async {
    final c = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final r = await (await c.getUrl(Uri.parse(kUpdateUrl))).close().timeout(const Duration(seconds: 15));
      if (r.statusCode != 200) return 'upd_fail';
      final body = await r.transform(utf8.decoder).join();
      jsonDecode(body); // validasi sebelum disimpan
      _parseExtra(body);
      await _p.setString('extra', body);
      notifyListeners();
      return 'upd_ok';
    } on SocketException {
      return 'upd_offline';
    } catch (_) {
      return 'upd_fail';
    } finally {
      c.close();
    }
  }
}
