import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'store.dart';
import 'i18n.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Store.init();
  runApp(const VolleyApp());
}

class VolleyApp extends StatefulWidget {
  const VolleyApp({super.key});
  static void setLang(BuildContext context, String lang) =>
      context.findAncestorStateOfType<_VolleyAppState>()?.setLang(lang);
  @override
  State<VolleyApp> createState() => _VolleyAppState();
}

class _VolleyAppState extends State<VolleyApp> {
  String lang = 'zh';
  @override
  void initState() {
    super.initState();
    lang = Store.lang;
  }
  void setLang(String v) {
    Store.setLang(v);
    setState(() => lang = v);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: L.t(lang, 'appName'),
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0F1218),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFC9A96E),
          surface: Color(0xFF1A1F2A),
        ),
        useMaterial3: true,
      ),
      home: MainShell(lang: lang, refresh: () => setState(() {})),
    );
  }
}

// ============ 主框架（底部 4 Tab）============
class MainShell extends StatefulWidget {
  final String lang;
  final VoidCallback refresh;
  const MainShell({super.key, required this.lang, required this.refresh});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _idx = 0;

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    final pages = [
      HomePage(lang: lang, refresh: widget.refresh),
      TrainPage(lang: lang),
      NotesPage(lang: lang),
      MePage(lang: lang, refresh: widget.refresh),
    ];
    return Scaffold(
      body: pages[_idx],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _idx,
        onDestinationSelected: (i) => setState(() => _idx = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: L.t(lang, 'tabHome')),
          NavigationDestination(icon: const Icon(Icons.fitness_center_outlined), selectedIcon: const Icon(Icons.fitness_center), label: L.t(lang, 'tabTrain')),
          NavigationDestination(icon: const Icon(Icons.menu_book_outlined), selectedIcon: const Icon(Icons.menu_book), label: L.t(lang, 'tabNote')),
          NavigationDestination(icon: const Icon(Icons.person_outline), selectedIcon: const Icon(Icons.person), label: L.t(lang, 'tabMe')),
        ],
      ),
    );
  }
}

// ============ 首页 ============
class HomePage extends StatefulWidget {
  final String lang;
  final VoidCallback refresh;
  const HomePage({super.key, required this.lang, required this.refresh});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _banner = 0;
  final banners = [
    {'title': '奥运女排 3-0 完胜，小组头名出线', 'sub': '巴黎奥运会 · 小组赛'},
    {'title': '朱婷状态回暖，单场 18 分', 'sub': '赛后技术统计'},
    {'title': '新人自由人亮相，一传成功率 92%', 'sub': '国家队动态'},
  ];

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    return Scaffold(
      backgroundColor: const Color(0xFF0F1218),
      appBar: AppBar(
        title: Text(L.t(lang, 'appName'), style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF0F1218),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month, color: Color(0xFFC9A96E)),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CalendarPage(lang: lang))),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 搜索框
          TextField(
            readOnly: true,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SearchPage(lang: lang))),
            decoration: InputDecoration(
              hintText: L.t(lang, 'searchHint'),
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: const Color(0xFF1A1F2A),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 16),
          // 新闻轮播
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NewsDetailPage(lang: lang))),
            child: Container(
              height: 180,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: const LinearGradient(colors: [Color(0xFF252D42), Color(0xFF1A1F2A)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(banners[_banner]['title']!, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(banners[_banner]['sub']!, style: const TextStyle(color: Color(0xFFC9A96E), fontSize: 12)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          // 轮播指示器
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(banners.length, (i) => Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == _banner ? 16 : 6, height: 6,
              decoration: BoxDecoration(
                color: i == _banner ? const Color(0xFFC9A96E) : const Color(0xFF2A313F),
                borderRadius: BorderRadius.circular(3),
              ),
            )),
          ),
          const SizedBox(height: 16),
          Text(L.t(lang, 'todayTitle'), style: const TextStyle(color: Color(0xFFC9A96E), fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          // 4 个功能卡
          GridView.count(
            crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 2.2,
            children: [
              _funcCard(Icons.accessibility_new, L.t(lang, 'fPos'), L.t(lang, 'fPosSub'), () => Navigator.push(context, MaterialPageRoute(builder: (_) => TrainPage(lang: lang)))),
              _funcCard(Icons.check_circle_outline, L.t(lang, 'fCheck'), L.t(lang, 'fCheckSub'), () => Navigator.push(context, MaterialPageRoute(builder: (_) => CheckinPage(lang: lang)))),
              _funcCard(Icons.menu_book, L.t(lang, 'fNote'), L.t(lang, 'fNoteSub'), () => Navigator.push(context, MaterialPageRoute(builder: (_) => NotesPage(lang: lang)))),
              _funcCard(Icons.library_books, L.t(lang, 'fKB'), L.t(lang, 'fKBSub'), () => Navigator.push(context, MaterialPageRoute(builder: (_) => KnowledgePage(lang: lang)))),
            ],
          ),
          const SizedBox(height: 16),
          // 最近训练
          Text(L.t(lang, 'recentTitle'), style: const TextStyle(color: Color(0xFFC9A96E), fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF1A1F2A), borderRadius: BorderRadius.circular(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(Store.recentItem, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(Store.recentMeta, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _funcCard(IconData ic, String title, String sub, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xFF1A1F2A), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF2A313F))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(ic, color: const Color(0xFFC9A96E), size: 22),
        const SizedBox(height: 8),
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
        Text(sub, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
      ]),
    ),
  );
}

// ============ 训练页（位置列表）============
class TrainPage extends StatelessWidget {
  final String lang;
  const TrainPage({super.key, required this.lang});

  @override
  Widget build(BuildContext context) {
    final positions = [
      {'key': 'OH', 'num': '1'}, {'key': 'MB', 'num': '2'}, {'key': 'S', 'num': '3'},
      {'key': 'OPP', 'num': '4'}, {'key': 'L', 'num': '5'},
    ];
    return Scaffold(
      backgroundColor: const Color(0xFF0F1218),
      appBar: AppBar(title: Text(L.t(lang, 'posTitle'), style: const TextStyle(fontWeight: FontWeight.bold)), backgroundColor: const Color(0xFF0F1218)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: positions.map((p) => GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PositionDetailPage(lang: lang, posKey: p['key']!))),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFF1A1F2A), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF2A313F))),
            child: Row(children: [
              Container(width: 36, height: 36, alignment: Alignment.center, decoration: BoxDecoration(color: const Color(0xFF252D42), borderRadius: BorderRadius.circular(10)), child: Text(p['num']!, style: const TextStyle(color: Color(0xFFC9A96E), fontWeight: FontWeight.bold))),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(L.t(lang, 'pos${p['key']}'), style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(L.t(lang, 'pos${p['key']}d'), style: const TextStyle(color: Color(0xFF6B7280), fontSize: 11)),
              ])),
              const Icon(Icons.chevron_right, color: Color(0xFF6B7280)),
            ]),
          ),
        )).toList(),
      ),
    );
  }
}

class PositionDetailPage extends StatelessWidget {
  final String lang;
  final String posKey;
  const PositionDetailPage({super.key, required this.lang, required this.posKey});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1218),
      appBar: AppBar(title: Text(L.t(lang, 'pos$posKey'), style: const TextStyle(fontWeight: FontWeight.bold)), backgroundColor: const Color(0xFF0F1218)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(L.t(lang, 'dutyTitle'), style: const TextStyle(color: Color(0xFFC9A96E), fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFF1A1F2A), borderRadius: BorderRadius.circular(12)), child: Text(L.t(lang, 'pos${posKey}d'), style: const TextStyle(color: Colors.white, height: 1.6))),
          const SizedBox(height: 16),
          Text(L.t(lang, 'planTitle'), style: const TextStyle(color: Color(0xFFC9A96E), fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...List.generate(3, (i) => Container(
            margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFF1A1F2A), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF2A313F))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${L.t(lang, 'pos$posKey')} 套餐 ${i + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('基础练习 · 20 组 × 3 次', style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12)),
            ]),
          )),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CheckinPage(lang: lang))),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFC9A96E), minimumSize: const Size(double.infinity, 48)),
            child: Text(L.t(lang, 'goCheckin'), style: const TextStyle(color: Color(0xFF0F1218), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

// ============ 打卡页 ============
class CheckinPage extends StatefulWidget {
  final String lang;
  const CheckinPage({super.key, required this.lang});
  @override
  State<CheckinPage> createState() => _CheckinPageState();
}
class _CheckinPageState extends State<CheckinPage> {
  final project = TextEditingController(text: '垫球练习');
  final count = TextEditingController();
  final feel = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    return Scaffold(
      backgroundColor: const Color(0xFF0F1218),
      appBar: AppBar(title: Text(L.t(lang, 'checkinTitle'), style: const TextStyle(fontWeight: FontWeight.bold)), backgroundColor: const Color(0xFF0F1218)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: project, decoration: InputDecoration(labelText: L.t(lang, 'fProject'), filled: true, fillColor: const Color(0xFF1A1F2A), border: OutlineInputBorder(borderSide: BorderSide.none, borderRadius: BorderRadius.circular(8)))),
          const SizedBox(height: 12),
          TextField(controller: count, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: L.t(lang, 'fCount'), filled: true, fillColor: const Color(0xFF1A1F2A), border: OutlineInputBorder(borderSide: BorderSide.none, borderRadius: BorderRadius.circular(8)))),
          const SizedBox(height: 12),
          TextField(controller: feel, maxLines: 3, decoration: InputDecoration(labelText: L.t(lang, 'fFeel'), filled: true, fillColor: const Color(0xFF1A1F2A), border: OutlineInputBorder(borderSide: BorderSide.none, borderRadius: BorderRadius.circular(8)))),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () async {
              if (count.text.isEmpty) return;
              await Store.setRecent(project.text, '${count.text} 次 · 刚刚 · ${feel.text.isEmpty ? "完成" : feel.text}');
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(L.t(lang, 'toastSaved'))));
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFC9A96E), minimumSize: const Size(double.infinity, 48)),
            child: Text(L.t(lang, 'saveBtn'), style: const TextStyle(color: Color(0xFF0F1218), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

// ============ 打卡日历 ============
class CalendarPage extends StatefulWidget {
  final String lang;
  const CalendarPage({super.key, required this.lang});
  @override
  State<CalendarPage> createState() => _CalendarPageState();
}
class _CalendarPageState extends State<CalendarPage> {
  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    final checked = Store.checkedDates;
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    return Scaffold(
      backgroundColor: const Color(0xFF0F1218),
      appBar: AppBar(title: Text(L.t(lang, 'calTitle'), style: const TextStyle(fontWeight: FontWeight.bold)), backgroundColor: const Color(0xFF0F1218)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _stat(L.t(lang, 'calMonth'), '${checked.where((d) => d.startsWith('${now.year}-${now.month.toString().padLeft(2, '0')}')).length}'),
            _stat(L.t(lang, 'calStreak'), '5'),
            _stat(L.t(lang, 'calTotal'), '${checked.length}'),
          ]),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 7, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            children: List.generate(daysInMonth, (i) {
              final d = '${now.year}-${now.month.toString().padLeft(2, '0')}-${(i + 1).toString().padLeft(2, '0')}';
              final isChecked = checked.contains(d);
              return GestureDetector(
                onTap: () async { await Store.toggleDate(d); setState(() {}); },
                child: Container(
                  margin: const EdgeInsets.all(3), alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isChecked ? const Color(0xFFC9A96E) : const Color(0xFF1A1F2A),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('${i + 1}', style: TextStyle(color: isChecked ? const Color(0xFF0F1218) : Colors.white, fontWeight: isChecked ? FontWeight.bold : FontWeight.normal)),
                ),
              );
            }),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CheckinPage(lang: lang))),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFC9A96E), minimumSize: const Size(double.infinity, 48)),
            child: Text(L.t(lang, 'todayBtn'), style: const TextStyle(color: Color(0xFF0F1218), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
  Widget _stat(String label, String value) => Column(children: [
    Text(value, style: const TextStyle(color: Color(0xFFC9A96E), fontSize: 22, fontWeight: FontWeight.bold)),
    const SizedBox(height: 4),
    Text(label, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 11)),
  ]);
}

// ============ 笔记页 ============
class NotesPage extends StatefulWidget {
  final String lang;
  const NotesPage({super.key, required this.lang});
  @override
  State<NotesPage> createState() => _NotesPageState();
}
class _NotesPageState extends State<NotesPage> {
  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    final notes = Store.notes;
    return Scaffold(
      backgroundColor: const Color(0xFF0F1218),
      appBar: AppBar(title: Text(L.t(lang, 'notesTitle'), style: const TextStyle(fontWeight: FontWeight.bold)), backgroundColor: const Color(0xFF0F1218),
        actions: [IconButton(icon: const Icon(Icons.add, color: Color(0xFFC9A96E)), onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => NoteEditPage(lang: lang, idx: -1)));
          setState(() {});
        })]),
      body: notes.isEmpty
          ? Center(child: Text(L.t(lang, 'newNote'), style: const TextStyle(color: Color(0xFF6B7280))))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: notes.asMap().entries.map((e) => GestureDetector(
                onTap: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => NoteEditPage(lang: lang, idx: e.key))); setState(() {}); },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: const Color(0xFF1A1F2A), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF2A313F))),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(e.value.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(e.value.body, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12), maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 6),
                    Text(e.value.time, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 10)),
                  ]),
                ),
              )).toList(),
            ),
    );
  }
}

class NoteEditPage extends StatefulWidget {
  final String lang;
  final int idx;
  const NoteEditPage({super.key, required this.lang, required this.idx});
  @override
  State<NoteEditPage> createState() => _NoteEditPageState();
}
class _NoteEditPageState extends State<NoteEditPage> {
  late TextEditingController title;
  late TextEditingController body;
  @override
  void initState() {
    super.initState();
    final notes = Store.notes;
    if (widget.idx >= 0 && widget.idx < notes.length) {
      title = TextEditingController(text: notes[widget.idx].title);
      body = TextEditingController(text: notes[widget.idx].body);
    } else {
      title = TextEditingController();
      body = TextEditingController();
    }
  }
  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    return Scaffold(
      backgroundColor: const Color(0xFF0F1218),
      appBar: AppBar(title: Text(L.t(lang, 'nEditTitle'), style: const TextStyle(fontWeight: FontWeight.bold)), backgroundColor: const Color(0xFF0F1218)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: title, decoration: InputDecoration(labelText: L.t(lang, 'pfNickname'), filled: true, fillColor: const Color(0xFF1A1F2A), border: OutlineInputBorder(borderSide: BorderSide.none, borderRadius: BorderRadius.circular(8)))),
          const SizedBox(height: 12),
          TextField(controller: body, maxLines: 6, decoration: InputDecoration(labelText: L.t(lang, 'pfBio'), filled: true, fillColor: const Color(0xFF1A1F2A), border: OutlineInputBorder(borderSide: BorderSide.none, borderRadius: BorderRadius.circular(8)))),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () async {
              if (title.text.isEmpty) return;
              final notes = Store.notes;
              final now = DateTime.now().toString().substring(0, 10);
              final n = Note(title: title.text, body: body.text, time: now);
              if (widget.idx >= 0) { notes[widget.idx] = n; } else { notes.insert(0, n); }
              await Store.saveNotes(notes);
              if (mounted) Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFC9A96E), minimumSize: const Size(double.infinity, 48)),
            child: Text(L.t(lang, 'saveEdit'), style: const TextStyle(color: Color(0xFF0F1218), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

// ============ 知识页 ============
class KnowledgePage extends StatelessWidget {
  final String lang;
  const KnowledgePage({super.key, required this.lang});
  @override
  Widget build(BuildContext context) {
    final items = [
      {'t': L.t(lang, 'kbRule'), 'd': '比赛场区为 18m × 9m，每球得分制，前四局 25 分，第五局 15 分。'},
      {'t': L.t(lang, 'kbMistake'), 'd': '垫球叠掌式，两臂夹紧，击球点在前臂平面。'},
    ];
    return Scaffold(
      backgroundColor: const Color(0xFF0F1218),
      appBar: AppBar(title: Text(L.t(lang, 'kbTitle'), style: const TextStyle(fontWeight: FontWeight.bold)), backgroundColor: const Color(0xFF0F1218)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: items.map((i) => Container(
          margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: const Color(0xFF1A1F2A), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF2A313F))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(i['t']!, style: const TextStyle(color: Color(0xFFC9A96E), fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(i['d']!, style: const TextStyle(color: Colors.white, height: 1.6)),
          ]),
        )).toList(),
      ),
    );
  }
}

// ============ 搜索页 ============
class SearchPage extends StatefulWidget {
  final String lang;
  const SearchPage({super.key, required this.lang});
  @override
  State<SearchPage> createState() => _SearchPageState();
}
class _SearchPageState extends State<SearchPage> {
  final kw = TextEditingController();
  final db = ['扣球', '发球', '拦网', '二传', '自由人', '垫球', '脚步移动', '起跳时机'];
  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    final results = kw.text.isEmpty ? <String>[] : db.where((s) => s.contains(kw.text)).toList();
    return Scaffold(
      backgroundColor: const Color(0xFF0F1218),
      appBar: AppBar(title: TextField(controller: kw, autofocus: true, onChanged: (_) => setState(() {}),
        decoration: InputDecoration(hintText: L.t(lang, 'searchHint'), border: InputBorder.none, hintStyle: const TextStyle(color: Color(0xFF6B7280))),
        style: const TextStyle(color: Colors.white)), backgroundColor: const Color(0xFF0F1218)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(L.t(lang, 'searchHot'), style: const TextStyle(color: Color(0xFFC9A96E), fontSize: 13)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: db.map((s) => ActionChip(
            label: Text(s), backgroundColor: const Color(0xFF1A1F2A), labelStyle: const TextStyle(color: Color(0xFFC9A96E)),
            onPressed: () { kw.text = s; setState(() {}); },
          )).toList()),
          const SizedBox(height: 16),
          ...results.map((s) => Container(
            margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFF1A1F2A), borderRadius: BorderRadius.circular(12)),
            child: Text(s, style: const TextStyle(color: Colors.white)),
          )),
        ],
      ),
    );
  }
}

// ============ 新闻详情 ============
class NewsDetailPage extends StatelessWidget {
  final String lang;
  const NewsDetailPage({super.key, required this.lang});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1218),
      appBar: AppBar(title: Text(L.t(lang, 'newsDetailTitle'), style: const TextStyle(fontWeight: FontWeight.bold)), backgroundColor: const Color(0xFF0F1218)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(height: 180, decoration: BoxDecoration(color: const Color(0xFF252D42), borderRadius: BorderRadius.circular(12))),
          const SizedBox(height: 16),
          const Text('奥运女排 3-0 完胜，小组头名出线', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('北京时间昨晚，巴黎奥运会女排小组赛末轮，中国女排 3-0 击败对手，以小组第一晋级八强。主攻朱婷拿下全队最高 18 分，副攻拦网贡献 6 次直接得分。', style: TextStyle(color: Color(0xFFB0B8C4), height: 1.8)),
        ],
      ),
    );
  }
}

// ============ 我的页 ============
class MePage extends StatelessWidget {
  final String lang;
  final VoidCallback refresh;
  const MePage({super.key, required this.lang, required this.refresh});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1218),
      appBar: AppBar(title: Text(L.t(lang, 'meTitle'), style: const TextStyle(fontWeight: FontWeight.bold)), backgroundColor: const Color(0xFF0F1218)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 头像区
          GestureDetector(
            onTap: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => ProfilePage(lang: lang))); refresh(); },
            child: Row(children: [
              Container(width: 60, height: 60, alignment: Alignment.center, decoration: const BoxDecoration(color: Color(0xFFC9A96E), shape: BoxShape.circle),
                child: Text(Store.nickname.characters.first, style: const TextStyle(color: Color(0xFF0F1218), fontSize: 24, fontWeight: FontWeight.bold))),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(Store.nickname, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(Store.bio, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12)),
              ])),
              const Icon(Icons.chevron_right, color: Color(0xFF6B7280)),
            ]),
          ),
          const SizedBox(height: 24),
          _settingItem(context, Icons.person, L.t(lang, 'set1'), () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProfilePage(lang: lang)))),
          _settingItem(context, Icons.flag, L.t(lang, 'set2'), () {}),
          _settingItem(context, Icons.emoji_events, L.t(lang, 'set3'), () {}),
          _settingItem(context, Icons.language, L.t(lang, 'setLang'), () => _showLangDialog(context)),
          _settingItem(context, Icons.info, L.t(lang, 'set5'), () {}),
        ],
      ),
    );
  }

  Widget _settingItem(BuildContext context, IconData ic, String t, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xFF1A1F2A), borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        Icon(ic, color: const Color(0xFFC9A96E), size: 20),
        const SizedBox(width: 14),
        Expanded(child: Text(t, style: const TextStyle(color: Colors.white, fontSize: 14))),
        const Icon(Icons.chevron_right, color: Color(0xFF6B7280)),
      ]),
    ),
  );

  void _showLangDialog(BuildContext context) {
    final langs = {'zh': '简体中文', 'en': 'English', 'ja': '日本語', 'ru': 'Русский'};
    showModalBottomSheet(context: context, backgroundColor: const Color(0xFF1A1F2A), builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      children: langs.entries.map((e) => ListTile(
        title: Text(e.value, style: const TextStyle(color: Colors.white)),
        onTap: () { VolleyApp.setLang(context, e.key); Navigator.pop(ctx); refresh(); },
      )).toList(),
    ));
  }
}

// ============ 个人资料页 ============
class ProfilePage extends StatefulWidget {
  final String lang;
  const ProfilePage({super.key, required this.lang});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}
class _ProfilePageState extends State<ProfilePage> {
  late TextEditingController nick;
  late TextEditingController bio;
  @override
  void initState() {
    super.initState();
    nick = TextEditingController(text: Store.nickname);
    bio = TextEditingController(text: Store.bio);
  }
  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    return Scaffold(
      backgroundColor: const Color(0xFF0F1218),
      appBar: AppBar(title: Text(L.t(lang, 'spProfile'), style: const TextStyle(fontWeight: FontWeight.bold)), backgroundColor: const Color(0xFF0F1218)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: nick, decoration: InputDecoration(labelText: L.t(lang, 'pfNickname'), filled: true, fillColor: const Color(0xFF1A1F2A), border: OutlineInputBorder(borderSide: BorderSide.none, borderRadius: BorderRadius.circular(8)))),
          const SizedBox(height: 12),
          TextField(controller: bio, maxLines: 3, decoration: InputDecoration(labelText: L.t(lang, 'pfBio'), filled: true, fillColor: const Color(0xFF1A1F2A), border: OutlineInputBorder(borderSide: BorderSide.none, borderRadius: BorderRadius.circular(8)))),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () async {
              await Store.setNickname(nick.text);
              await Store.setBio(bio.text);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(L.t(lang, 'toastSaved'))));
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFC9A96E), minimumSize: const Size(double.infinity, 48)),
            child: Text(L.t(lang, 'pfSave'), style: const TextStyle(color: Color(0xFF0F1218), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
