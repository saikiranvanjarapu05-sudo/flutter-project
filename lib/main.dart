// Single-file Flutter app — Light Theme + Animations + Tollywood/Bollywood/English playlists
// DartPad-ready (no external packages). Copy → Paste into DartPad (Flutter) and run.

import 'package:flutter/material.dart';

void main() => runApp(const MusicAnimatedApp());

class MusicAnimatedApp extends StatelessWidget {
  const MusicAnimatedApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Animated Music App (Light Theme)',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: const Color(0xFF05668D),
        scaffoldBackgroundColor: const Color(0xFFF7F7FB),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: Color(0xFF263238),
          centerTitle: true,
        ),
      ),
      home: const MainShell(),
    );
  }
}

/// -------------------- In-memory Playlists --------------------
final List<Map<String, String>> tollywoodSongs = [
  {
    "title": "Trance of OMI",
    "artist": "Thaman S., Harsha Darivemula & Adviteeya Vojjala"
  },
  {"title": "Firestorm", "artist": "Thaman S., STR, Raja Kumari & Deepak Blue"},
  {"title": "Chikiri", "artist": "Ram Miriyala"},
  {"title": "Vibe Undhi Baby", "artist": "Sagar"},
  {"title": "Avunanavaa", "artist": "Sid Sriram"},
  {
    "title": "Nuvvunte Naa Jathagaa",
    "artist": "Arijit Singh, Shashaa Tirupati"
  },
  {"title": "Urike Urike", "artist": "G.V. Prakash, Nikita Gandhi"},
  {"title": "Emai Poyave", "artist": "Sid Sriram"},
  {"title": "Ye Kannulu Chudani Chitrame", "artist": "Karthik"},
  {"title": "Jabilli Kosam", "artist": "Anurag Kulkarni"},
];

final List<Map<String, String>> bollywoodSongs = [
  {"title": "Channa Mereya", "artist": "Arijit Singh"},
  {"title": "Tum Hi Ho", "artist": "Arijit Singh"},
  {"title": "Chahun Main Ya Naa", "artist": "Arijit Singh, Palak Muchhal"},
  {"title": "Finding Her", "artist": "Anuv Jain"},
  {"title": "Jhol", "artist": "Vishal Mishra"},
  {"title": "Arz Kiya Hai", "artist": "Anuv Jain"},
  {"title": "Tere Bina", "artist": "A.R. Rahman, Chinmayi"},
  {"title": "Tu Jaane Na", "artist": "Atif Aslam"},
  {"title": "Samjhawan", "artist": "Arijit Singh / Shreya Ghoshal"},
  {"title": "Kalank Title Track", "artist": "Arijit Singh"},
];

final List<Map<String, String>> englishSongs = [
  {"title": "Heat Waves", "artist": "Glass Animals"}, // placed 1st as requested
  {"title": "Love Story", "artist": "Taylor Swift"},
  {"title": "Cinnamon Girl", "artist": "Neil Young"},
  {"title": "CO2", "artist": "Artiste (CO₂ placeholder)"},
  {"title": "Sweater Weather", "artist": "The Neighbourhood"},
  {"title": "Perfect", "artist": "Ed Sheeran"},
  {"title": "Night Changes", "artist": "One Direction"},
  {"title": "Line Without a Hook", "artist": "Riley Pearce"},
  {"title": "Dandelions", "artist": "Ruth B."},
  {"title": "Until I Found You", "artist": "Stephen Sanchez"},
  {"title": "Blue", "artist": "Unknown / Artist"},
];

/// Central app state (simple)
class AppStore {
  // playlists collection (editable)
  final List<Map<String, dynamic>> playlists = [
    {
      "name": "Tollywood",
      "songs": List<Map<String, String>>.from(tollywoodSongs)
    },
    {
      "name": "Bollywood",
      "songs": List<Map<String, String>>.from(bollywoodSongs)
    },
    {"name": "English", "songs": List<Map<String, String>>.from(englishSongs)},
  ];

  // latest AI recommendations (fake)
  final ValueNotifier<List<Map<String, String>>> aiRecommendations =
      ValueNotifier([]);

  // currently playing (mock)
  final ValueNotifier<Map<String, String>?> nowPlaying = ValueNotifier(null);

  static final AppStore _inst = AppStore._internal();
  factory AppStore() => _inst;
  AppStore._internal();
}

final AppStore store = AppStore();

/// -------------------- Main Shell (Bottom Navigation) --------------------
class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with TickerProviderStateMixin {
  int _selected = 0;
  late final PageController _pageController;
  late final AnimationController _fabController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _fabController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
  }

  @override
  void dispose() {
    _pageController.dispose();
    _fabController.dispose();
    super.dispose();
  }

  void _openChat() async {
    _fabController.forward();
    await Navigator.of(context).push(PageRouteBuilder(
      pageBuilder: (context, a1, a2) => const AIChatScreen(),
      transitionsBuilder: (context, a1, a2, child) {
        final curve = CurvedAnimation(parent: a1, curve: Curves.easeOut);
        return SlideTransition(
            position: Tween(begin: const Offset(0, 1), end: Offset.zero)
                .animate(curve),
            child: child);
      },
      transitionDuration: const Duration(milliseconds: 380),
    ));
    _fabController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final items = const [
      BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
      BottomNavigationBarItem(
          icon: Icon(Icons.library_music_outlined), label: 'Library'),
      BottomNavigationBarItem(
          icon: Icon(Icons.playlist_play_outlined), label: 'Playlists'),
      BottomNavigationBarItem(icon: Icon(Icons.chat_outlined), label: 'AI'),
      BottomNavigationBarItem(
          icon: Icon(Icons.play_circle_outline), label: 'Player'),
    ];

    return Scaffold(
      extendBody: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: PageView(
        controller: _pageController,
        onPageChanged: (i) => setState(() => _selected = i),
        children: const [
          HomePage(),
          LibraryPage(),
          PlaylistsPage(),
          Placeholder(),
          PlayerPage()
        ],
      ),
      floatingActionButton: ScaleTransition(
        scale: Tween(begin: 1.0, end: 1.07).animate(
            CurvedAnimation(parent: _fabController, curve: Curves.easeOut)),
        child: FloatingActionButton.extended(
          onPressed: _openChat,
          icon: const Icon(Icons.chat_bubble_outline),
          label: const Text('AI Chat'),
          backgroundColor: const Color(0xFF05668D),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: _buildBottomBar(items),
    );
  }

  Widget _buildBottomBar(List<BottomNavigationBarItem> items) {
    return BottomAppBar(
      color: Colors.white,
      elevation: 8,
      shape: const CircularNotchedRectangle(),
      child: SizedBox(
        height: 66,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (i) {
            final icon = items[i].icon!;
            final label = items[i].label!;
            final active = i == _selected;
            return Expanded(
              child: InkWell(
                onTap: () {
                  setState(() => _selected = i);
                  _pageController.jumpToPage(i);
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconTheme(
                        data: IconThemeData(
                            color: active
                                ? const Color(0xFF05668D)
                                : Colors.black54),
                        child: icon),
                    const SizedBox(height: 4),
                    Text(label!,
                        style: TextStyle(
                            color: active
                                ? const Color(0xFF05668D)
                                : Colors.black54,
                            fontSize: 12)),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

/// -------------------- Home Page --------------------
class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 400),
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Row(
              children: [
                Hero(
                  tag: 'app-logo',
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: const LinearGradient(
                            colors: [Color(0xFFFAFAFA), Color(0xFFECEFF1)])),
                    child: const Icon(Icons.music_note,
                        size: 36, color: Color(0xFF05668D)),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                    child: Text('MusicApp • Demo',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold))),
              ],
            ),
            const SizedBox(height: 18),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Quick Picks',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      Wrap(spacing: 8, children: [
                        _ChipButton(
                            label: 'Relax',
                            onTap: () =>
                                _openAI(context, 'relaxing & calm playlist')),
                        _ChipButton(
                            label: 'Workout',
                            onTap: () =>
                                _openAI(context, 'energetic workout playlist')),
                        _ChipButton(
                            label: 'Focus',
                            onTap: () => _openAI(
                                context, 'instrumental focus playlist')),
                        _ChipButton(
                            label: 'Party',
                            onTap: () => _openAI(context, 'party anthems')),
                      ])
                    ]),
              ),
            ),
            const SizedBox(height: 16),
            ValueListenableBuilder<List<Map<String, String>>>(
              valueListenable: store.aiRecommendations,
              builder: (_, recs, __) {
                if (recs.isEmpty) {
                  return Card(
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text('AI Recommendations (Recent)',
                                  style:
                                      TextStyle(fontWeight: FontWeight.w700)),
                              SizedBox(height: 6),
                              Text(
                                  'No recommendations yet. Tap the AI Chat to generate curated playlists.'),
                            ])),
                  );
                }
                return Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('AI Recommendations (Recent)',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 8),
                          ...recs.take(4).map((s) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(s['title']!,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600)),
                                subtitle: Text(s['artist']!),
                                trailing: IconButton(
                                  icon: const Icon(Icons.play_arrow),
                                  onPressed: () {
                                    store.nowPlaying.value = {
                                      "title": s['title']!,
                                      "artist": s['artist']!
                                    };
                                    Navigator.of(context).push(
                                        MaterialPageRoute(
                                            builder: (_) =>
                                                const PlayerPage()));
                                  },
                                ),
                              ))
                        ]),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openAI(BuildContext ctx, String prefill) {
    Navigator.of(ctx).push(PageRouteBuilder(
      pageBuilder: (c, a1, a2) => AIChatScreen(prefill: prefill),
      transitionsBuilder: (c, a1, a2, child) =>
          FadeTransition(opacity: a1, child: child),
    ));
  }
}

/// small chip used on Home
class _ChipButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _ChipButton({required this.label, required this.onTap, super.key});
  @override
  Widget build(BuildContext context) {
    return ActionChip(label: Text(label), onPressed: onTap);
  }
}

/// -------------------- Library Page --------------------
class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});
  @override
  Widget build(BuildContext context) {
    final all = <Map<String, String>>[];
    all.addAll(tollywoodSongs);
    all.addAll(bollywoodSongs);
    all.addAll(englishSongs);
    return SafeArea(
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: all.length,
        itemBuilder: (_, i) {
          final s = all[i];
          return AnimatedCard(
            child: ListTile(
              leading: CircleAvatar(
                  backgroundColor: const Color(0xFFE3F2FD),
                  child: const Icon(Icons.album, color: Color(0xFF05668D))),
              title: Text(s['title']!),
              subtitle: Text(s['artist']!),
              trailing: IconButton(
                  icon: const Icon(Icons.play_arrow),
                  onPressed: () {
                    store.nowPlaying.value = {
                      "title": s['title']!,
                      "artist": s['artist']!
                    };
                    Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const PlayerPage()));
                  }),
            ),
          );
        },
      ),
    );
  }
}

/// small animated card wrapper
class AnimatedCard extends StatefulWidget {
  final Widget child;
  const AnimatedCard({required this.child, super.key});
  @override
  State<AnimatedCard> createState() => _AnimatedCardState();
}

class _AnimatedCardState extends State<AnimatedCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _a;
  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 350));
    _a = CurvedAnimation(parent: _c, curve: Curves.easeOut);
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
        opacity: _a,
        child: Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: widget.child));
  }
}

/// -------------------- Playlists Page --------------------
class PlaylistsPage extends StatelessWidget {
  const PlaylistsPage({super.key});
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: store.playlists.length,
        itemBuilder: (_, i) {
          final pl = store.playlists[i];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ExpansionTile(
              leading: CircleAvatar(
                  backgroundColor: const Color(0xFFE1F5FE),
                  child:
                      const Icon(Icons.queue_music, color: Color(0xFF05668D))),
              title: Text(pl['name'],
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700)),
              children: [
                ...List.generate(pl['songs'].length, (j) {
                  final s = pl['songs'][j];
                  return ListTile(
                    title: Text(s['title']),
                    subtitle: Text(s['artist']),
                    trailing: IconButton(
                        icon: const Icon(Icons.play_arrow),
                        onPressed: () {
                          store.nowPlaying.value = {
                            "title": s['title'],
                            "artist": s['artist']
                          };
                          Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => const PlayerPage()));
                        }),
                  );
                })
              ],
            ),
          );
        },
      ),
    );
  }
}

/// -------------------- AI Chat Screen (Fake professional responses) --------------------
class AIChatScreen extends StatefulWidget {
  final String? prefill;
  const AIChatScreen({this.prefill, super.key});
  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen> {
  final TextEditingController _ctrl = TextEditingController();
  final List<Map<String, String>> _messages = [];
  bool _processing = false;

  @override
  void initState() {
    super.initState();
    if (widget.prefill != null) _ctrl.text = widget.prefill!;
  }

  Future<void> _send() async {
    final prompt = _ctrl.text.trim();
    if (prompt.isEmpty) return;
    setState(() {
      _messages.add({"sender": "You", "text": prompt});
      _processing = true;
      _ctrl.clear();
    });
    await Future.delayed(
        const Duration(milliseconds: 700)); // simulate thinking
    final recs = _generate(prompt);
    final reply = _compose(prompt, recs);
    store.aiRecommendations.value = recs;
    setState(() {
      _messages.add({"sender": "AI", "text": reply});
      _processing = false;
    });
  }

  List<Map<String, String>> _generate(String prompt) {
    final text = prompt.toLowerCase();
    final words = text.split(RegExp(r'\s+'));
    final scores = <int, int>{};
    for (var i = 0; i < tollywoodSongs.length; i++) {
      scores[i] = 0;
    } // dummy init
    // simple keyword mapping across combined library
    final combined = [
      ...tollywoodSongs,
      ...bollywoodSongs,
      ...englishSongs,
    ];
    for (var i = 0; i < combined.length; i++) {
      final s = combined[i];
      int score = 0;
      final titleArtist = "${s['title']} ${s['artist']}".toLowerCase();
      for (final w in words) {
        if (titleArtist.contains(w)) score += 3;
        if (w.length > 3 && titleArtist.contains(w)) score += 2;
      }
      // tag heuristics
      if (text.contains('relax') &&
          (s['artist']!.toLowerCase().contains('lunar') ||
              s['title']!.toLowerCase().contains('chill'))) score += 4;
      if (text.contains('workout') &&
          s['title']!.toLowerCase().contains('fire')) score += 4;
      scores[i] = score;
    }
    final sorted = scores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    List<Map<String, String>> result = [];
    for (final e in sorted) {
      if (e.value > 0) {
        final s = combined[e.key];
        result.add({"title": s['title']!, "artist": s['artist']!});
      }
    }
    if (result.isEmpty) {
      // fallback by mood keywords
      if (text.contains('relax') ||
          text.contains('chill') ||
          text.contains('study')) {
        result = [
          {"title": "Night Chill", "artist": "Lunar Notes"},
          {"title": "Focus Loop", "artist": "Zen Beats"},
          {"title": "Heat Waves", "artist": "Glass Animals"},
        ];
      } else if (text.contains('workout') || text.contains('energetic')) {
        result = [
          {
            "title": "Firestorm",
            "artist": "Thaman S., STR, Raja Kumari & Deepak Blue"
          },
          {
            "title": "Trance of OMI",
            "artist": "Thaman S., Harsha Darivemula & Adviteeya Vojjala"
          },
          {"title": "Enemy", "artist": "Imagine Dragons"},
        ];
      } else {
        result = [
          {"title": "Blinding Lights", "artist": "The Weeknd"},
          {"title": "Heat Waves", "artist": "Glass Animals"},
          {"title": "Levitating", "artist": "Dua Lipa"},
        ];
      }
    }
    return result.take(8).toList();
  }

  String _compose(String prompt, List<Map<String, String>> recs) {
    final b = StringBuffer();
    b.writeln("Recommendation summary:");
    b.writeln(
        "Based on your request — \"$prompt\" — I curated a focused playlist considering mood, tempo and instrumentation.");
    b.writeln("");
    b.writeln("Curated tracks:");
    for (var i = 0; i < recs.length; i++) {
      final s = recs[i];
      b.writeln("${i + 1}. ${s['title']} — ${s['artist']}");
    }
    b.writeln("");
    b.writeln(
        "Tip: save these as a playlist or ask for a variation (e.g., 'more instrumental').");
    return b.toString();
  }

  void _saveAsPlaylist() {
    final recs = store.aiRecommendations.value;
    if (recs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No recommendations to save.')));
      return;
    }
    final name =
        'AI Picks ${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}';
    store.playlists
        .add({"name": name, "songs": List<Map<String, String>>.from(recs)});
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Saved playlist "$name"')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('AI Chat (Demo)'), actions: [
        IconButton(
            onPressed: () {
              _saveAsPlaylist();
            },
            icon: const Icon(Icons.save))
      ]),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                ..._messages.map((m) => Align(
                      alignment: m['sender'] == 'You'
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: m['sender'] == 'You'
                              ? const Color(0xFFE0F7FA)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text("${m['sender']}: ${m['text']}"),
                      ),
                    )),
                if (_processing)
                  const Center(
                      child: Padding(
                          padding: EdgeInsets.all(8),
                          child: CircularProgressIndicator())),
                const SizedBox(height: 8),
                ValueListenableBuilder<List<Map<String, String>>>(
                  valueListenable: store.aiRecommendations,
                  builder: (_, recs, __) {
                    if (recs.isEmpty) return const SizedBox.shrink();
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Latest AI Recommendations',
                                  style:
                                      TextStyle(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 8),
                              ...recs.map((r) => ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: const Icon(Icons.music_note),
                                    title: Text(r['title']!),
                                    subtitle: Text(r['artist']!),
                                    trailing: IconButton(
                                        icon: const Icon(Icons.play_arrow),
                                        onPressed: () {
                                          store.nowPlaying.value = {
                                            "title": r['title']!,
                                            "artist": r['artist']!
                                          };
                                          Navigator.of(context).push(
                                              MaterialPageRoute(
                                                  builder: (_) =>
                                                      const PlayerPage()));
                                        }),
                                  )),
                            ]),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Expanded(
                  child: TextField(
                      controller: _ctrl,
                      decoration: const InputDecoration(
                          hintText: 'Describe mood, activity or ask for tracks',
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder()))),
              const SizedBox(width: 8),
              Column(children: [
                ElevatedButton(
                    onPressed: _processing
                        ? null
                        : () async {
                            final p = _ctrl.text.trim();
                            if (p.isEmpty) return;
                            setState(() {
                              _messages.add({'sender': 'You', 'text': p});
                              _processing = true;
                              _ctrl.clear();
                            });
                            await Future.delayed(
                                const Duration(milliseconds: 700));
                            final recs = _generate(p);
                            final reply = _compose(p, recs);
                            store.aiRecommendations.value = recs;
                            setState(() {
                              _messages.add({'sender': 'AI', 'text': reply});
                              _processing = false;
                            });
                          },
                    child: const Icon(Icons.send)),
                const SizedBox(height: 6),
                ElevatedButton(
                    onPressed: store.aiRecommendations.value.isEmpty
                        ? null
                        : _saveAsPlaylist,
                    child: const Text('Save'))
              ])
            ]),
          )
        ]),
      ),
    );
  }
}

/// -------------------- Player Page --------------------
class PlayerPage extends StatelessWidget {
  const PlayerPage({super.key});
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ValueListenableBuilder<Map<String, String>?>(
          valueListenable: store.nowPlaying,
          builder: (_, now, __) {
            if (now == null) {
              return Column(mainAxisSize: MainAxisSize.min, children: [
                Hero(
                    tag: 'app-logo',
                    child: Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18)),
                        child: const Icon(Icons.music_note,
                            size: 70, color: Color(0xFF05668D)))),
                const SizedBox(height: 16),
                const Text('Nothing playing',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                ElevatedButton(
                    onPressed: () {
                      store.nowPlaying.value = {
                        "title": "Heat Waves",
                        "artist": "Glass Animals"
                      };
                    },
                    child: const Text('Play demo track')),
              ]);
            }
            return Column(mainAxisSize: MainAxisSize.min, children: [
              Hero(
                  tag: 'app-logo',
                  child: Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18)),
                      child: const Icon(Icons.album,
                          size: 90, color: Color(0xFF05668D)))),
              const SizedBox(height: 14),
              Text(now['title']!,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(now['artist']!,
                  style: const TextStyle(fontSize: 14, color: Colors.black54)),
              const SizedBox(height: 18),
              const SizedBox(
                  width: 260,
                  child: LinearProgressIndicator(value: 0.37, minHeight: 6)),
              const SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                IconButton(
                    icon: const Icon(Icons.skip_previous, size: 36),
                    onPressed: () {}),
                const SizedBox(width: 12),
                CircleAvatar(
                    radius: 28,
                    backgroundColor: const Color(0xFF05668D),
                    child: IconButton(
                        icon: const Icon(Icons.pause, color: Colors.white),
                        onPressed: () {})),
                const SizedBox(width: 12),
                IconButton(
                    icon: const Icon(Icons.skip_next, size: 36),
                    onPressed: () {}),
              ])
            ]);
          },
        ),
      ),
    );
  }
}
