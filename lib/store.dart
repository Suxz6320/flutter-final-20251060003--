import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class Note {
  String title;
  String body;
  String time;
  Note({required this.title, required this.body, required this.time});

  Map<String, dynamic> toJson() => {'title': title, 'body': body, 'time': time};
  static Note fromJson(Map<String, dynamic> j) =>
      Note(title: j['title'] ?? '', body: j['body'] ?? '', time: j['time'] ?? '');
}

class Store {
  static late SharedPreferences _p;

  static Future<void> init() async {
    _p = await SharedPreferences.getInstance();
  }

  // Notes
  static List<Note> get notes {
    final raw = _p.getString('notes');
    if (raw == null) return [];
    final List data = jsonDecode(raw);
    return data.map((e) => Note.fromJson(e)).toList();
  }

  static Future<void> saveNotes(List<Note> list) async {
    await _p.setString('notes', jsonEncode(list.map((n) => n.toJson()).toList()));
  }

  // Language
  static String get lang => _p.getString('lang') ?? 'zh';
  static Future<void> setLang(String v) async => await _p.setString('lang', v);

  // Nickname / profile
  static String get nickname => _p.getString('nickname') ?? '排球少年 2026';
  static Future<void> setNickname(String v) async => await _p.setString('nickname', v);

  static String get bio => _p.getString('bio') ?? '主攻位置 · 打球 3 年 · 想扣得更高';
  static Future<void> setBio(String v) async => await _p.setString('bio', v);

  // Check-in dates (set of "yyyy-MM-dd")
  static Set<String> get checkedDates {
    final raw = _p.getStringList('checkedDates') ?? [];
    return raw.toSet();
  }

  static Future<void> toggleDate(String d) async {
    final s = checkedDates;
    if (s.contains(d)) {
      s.remove(d);
    } else {
      s.add(d);
    }
    await _p.setStringList('checkedDates', s.toList());
  }

  // Recent training
  static String get recentItem => _p.getString('recentItem') ?? '垫球练习';
  static String get recentMeta => _p.getString('recentMeta') ?? '20 次 · 昨天 · 手感不错';
  static Future<void> setRecent(String item, String meta) async {
    await _p.setString('recentItem', item);
    await _p.setString('recentMeta', meta);
  }
}
