import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ───────────────────────── THEME ─────────────────────────
const kPurple = Color(0xFFA23BFF);
const kBg = Color(0xFF050507);
const kCard = Color(0xFF14111C);
const kGradient = LinearGradient(
  colors: [Color(0xFFB84DFF), Color(0xFF6A1BD1)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

// ───────────────────────── DATA ─────────────────────────
// Demo songs: SoundHelix example tracks (free test music).
// Artist names are fictional placeholders. Replace with real,
// licensed music from approved artists later.
class Song {
  final String id, title, artist, genre, url;
  final Color c1, c2;
  final int plays;
  const Song(this.id, this.title, this.artist, this.genre, this.url, this.c1,
      this.c2, this.plays);
}

String _u(int n) => 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-$n.mp3';

final List<Song> songs = [
  Song('1', 'Lagos Lights', 'Luna Okoye', 'Afrobeats', _u(1), const Color(0xFFB84DFF), const Color(0xFF3A0CA3), 32800),
  Song('2', 'Golden Hour', 'Kairo Vale', 'Pop', _u(2), const Color(0xFFFF7AC6), const Color(0xFF7B2FF7), 21400),
  Song('3', 'Rise Again', 'Grace Nwosu', 'Gospel', _u(3), const Color(0xFFFFC857), const Color(0xFF8E2DE2), 18900),
  Song('4', 'Midnight Wave', 'Neon Harbor', 'Electronic', _u(4), const Color(0xFF4CC9F0), const Color(0xFF560BAD), 40200),
  Song('5', 'Street Poetry', 'Dre Mensah', 'Hip Hop', _u(5), const Color(0xFF9D4EDD), const Color(0xFF10002B), 27500),
  Song('6', 'Soft Rain', 'Amara Bell', 'Chill', _u(6), const Color(0xFF80FFDB), const Color(0xFF5E60CE), 15300),
  Song('7', 'Slow Dance', 'Tobi Rivers', 'R&B', _u(7), const Color(0xFFF72585), const Color(0xFF3F0D6B), 22100),
  Song('8', 'Home Again', 'Luna Okoye', 'Afrobeats', _u(8), const Color(0xFFE0AAFF), const Color(0xFF7209B7), 29700),
];

Song? songById(String id) {
  for (final s in songs) {
    if (s.id == id) return s;
  }
  return null;
}

// ───────────────────────── PLAYER CONTROLLER ─────────────────────────
class PlayerController extends ChangeNotifier {
  final AudioPlayer player = AudioPlayer();
  SharedPreferences? _prefs;
  List<Song> queue = songs;
  int index = -1;
  Set<String> favs = {};
  List<String> recent = [];
  String? error;
  bool loading = false;

  Song? get current => (index >= 0 && index < queue.length) ? queue[index] : null;

  Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      favs = (_prefs!.getStringList('favs') ?? []).toSet();
      recent = _prefs!.getStringList('recent') ?? [];
    } catch (_) {}
    player.processingStateStream.listen((s) {
      if (s == ProcessingState.completed) next();
    });
  }

  Future<void> playSong(Song s, {List<Song>? list}) async {
    queue = list ?? songs;
    index = queue.indexWhere((e) => e.id == s.id);
    if (index < 0) {
      queue = [s];
      index = 0;
    }
    await _load();
  }

  Future<void> retry() => _load();

  Future<void> _load() async {
    final s = current;
    if (s == null) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      await player.setUrl(s.url);
      player.play();
      _addRecent(s.id);
    } catch (_) {
      error = 'Could not play this song. Check your internet connection.';
    }
    loading = false;
    notifyListeners();
  }

  Future<void> next() async {
    if (queue.isEmpty) return;
    index = (index + 1) % queue.length;
    await _load();
  }

  Future<void> previous() async {
    if (queue.isEmpty) return;
    if (player.position.inSeconds > 3) {
      await player.seek(Duration.zero);
      return;
    }
    index = (index - 1 + queue.length) % queue.length;
    await _load();
  }

  void toggleFav(Song s) {
    favs.contains(s.id) ? favs.remove(s.id) : favs.add(s.id);
    _prefs?.setStringList('favs', favs.toList());
    notifyListeners();
  }

  void _addRecent(String id) {
    recent.remove(id);
    recent.insert(0, id);
    if (recent.length > 20) recent = recent.sublist(0, 20);
    _prefs?.setStringList('recent', recent);
  }
}

final pc = PlayerController();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await pc.init();
  runApp(const HopeWaveApp());
}

class HopeWaveApp extends StatelessWidget {
  const HopeWaveApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HOPE WAVE',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: kBg,
        colorScheme: const ColorScheme.dark(primary: kPurple, surface: kBg),
        sliderTheme: const SliderThemeData(
          activeTrackColor: kPurple,
          thumbColor: Colors.white,
          inactiveTrackColor: Colors.white24,
        ),
      ),
      home: const Shell(),
    );
  }
}

// ───────────────────────── SMALL WIDGETS ─────────────────────────
class Art extends StatelessWidget {
  final Song song;
  final double size, radius;
  const Art(this.song, {this.size = 56, this.radius = 12, super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          colors: [song.c1, song.c2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Icon(Icons.graphic_eq, color: Colors.white.withAlpha(210), size: size * 0.45),
    );
  }
}

class PlayPause extends StatelessWidget {
  final double size;
  const PlayPause({this.size = 48, super.key});
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<PlayerState>(
      stream: pc.player.playerStateStream,
      builder: (context, snap) {
        final st = snap.data;
        final playing = st?.playing ?? false;
        final busy = pc.loading ||
            st?.processingState == ProcessingState.loading ||
            st?.processingState == ProcessingState.buffering;
        if (busy) {
          return SizedBox(
            width: size,
            height: size,
            child: Padding(
              padding: EdgeInsets.all(size * 0.25),
              child: const CircularProgressIndicator(strokeWidth: 3, color: Colors.white),
            ),
          );
        }
        return IconButton(
          iconSize: size,
          padding: EdgeInsets.zero,
          icon: Icon(playing ? Icons.pause_circle_filled : Icons.play_circle_filled, color: Colors.white),
          onPressed: () {
            if (pc.error != null) {
              pc.retry();
            } else if (playing) {
              pc.player.pause();
            } else {
              pc.player.play();
            }
          },
        );
      },
    );
  }
}

class SongTile extends StatelessWidget {
  final Song song;
  final List<Song> list;
  final int? rank;
  const SongTile(this.song, this.list, {this.rank, super.key});
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: pc,
      builder: (context, _) {
        final isCurrent = pc.current?.id == song.id;
        final fav = pc.favs.contains(song.id);
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Row(mainAxisSize: MainAxisSize.min, children: [
            if (rank != null)
              SizedBox(width: 24, child: Text('$rank', style: const TextStyle(color: Colors.white54))),
            Art(song),
          ]),
          title: Text(song.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontWeight: FontWeight.w600, color: isCurrent ? kPurple : Colors.white)),
          subtitle: Text('${song.artist} • ${song.genre}',
              maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white54)),
          trailing: IconButton(
            icon: Icon(fav ? Icons.favorite : Icons.favorite_border, color: fav ? kPurple : Colors.white54),
            onPressed: () => pc.toggleFav(song),
          ),
          onTap: () => pc.playSong(song, list: list),
        );
      },
    );
  }
}

Widget sectionTitle(String t, {Widget? trailing}) => Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(t, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        if (trailing != null) trailing,
      ]),
    );

void openArtist(BuildContext c, String name) =>
    Navigator.push(c, MaterialPageRoute(builder: (_) => ArtistScreen(name)));

void openPlayer(BuildContext c) =>
    Navigator.push(c, MaterialPageRoute(fullscreenDialog: true, builder: (_) => const PlayerScreen()));

// ───────────────────────── SHELL (bottom navigation) ─────────────────────────
class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: tab, children: const [HomeScreen(), ExploreScreen(), LibraryScreen()]),
      ),
      bottomNavigationBar: Column(mainAxisSize: MainAxisSize.min, children: [
        const MiniPlayer(),
        NavigationBar(
          backgroundColor: const Color(0xFF0B0A10),
          indicatorColor: kPurple.withAlpha(90),
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Explore'),
            NavigationDestination(icon: Icon(Icons.library_music_outlined), selectedIcon: Icon(Icons.library_music), label: 'Library'),
          ],
        ),
      ]),
    );
  }
}

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: pc,
      builder: (context, _) {
        final s = pc.current;
        if (s == null) return const SizedBox.shrink();
        return GestureDetector(
          onTap: () => openPlayer(context),
          child: Container(
            margin: const EdgeInsets.fromLTRB(10, 0, 10, 6),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(colors: [Color(0xFF5A14B0), Color(0xFF2A0A55)]),
            ),
            child: Row(children: [
              Art(s, size: 44, radius: 10),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(pc.error ?? s.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: pc.error != null ? Colors.redAccent : Colors.white70, fontSize: 12)),
                ]),
              ),
              const PlayPause(size: 44),
            ]),
          ),
        );
      },
    );
  }
}

// ───────────────────────── HOME ─────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int chip = 0;
  @override
  Widget build(BuildContext context) {
    final popular = [...songs]..sort((a, b) => b.plays.compareTo(a.plays));
    final lists = [songs, songs.reversed.toList(), popular];
    final shown = lists[chip];
    final artists = songs.map((s) => s.artist).toSet().toList();

    return ListView(padding: const EdgeInsets.fromLTRB(20, 16, 20, 24), children: [
      Row(children: [
        ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.asset('assets/icon.png', width: 42, height: 42)),
        const SizedBox(width: 12),
        const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('HOPE WAVE', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
          Text('Every Sound. Every Story.', style: TextStyle(color: Colors.white54, fontSize: 12)),
        ]),
      ]),
      const SizedBox(height: 20),
      Wrap(spacing: 8, children: [
        for (var i = 0; i < 3; i++)
          ChoiceChip(
            label: Text(['All', 'New releases', 'Popular'][i]),
            selected: chip == i,
            selectedColor: kPurple,
            onSelected: (_) => setState(() => chip = i),
          ),
      ]),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(gradient: kGradient, borderRadius: BorderRadius.circular(24)),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Discover weekly', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              const Text('Fresh tracks and hidden gems, picked for you.', style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 14),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: Colors.black),
                onPressed: () => pc.playSong(songs.first, list: songs),
                icon: const Icon(Icons.play_arrow),
                label: const Text('Play'),
              ),
            ]),
          ),
          const Icon(Icons.headphones, size: 80, color: Colors.white54),
        ]),
      ),
      sectionTitle('Featured'),
      SizedBox(
        height: 200,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: shown.length,
          separatorBuilder: (_, __) => const SizedBox(width: 14),
          itemBuilder: (context, i) {
            final s = shown[i];
            return GestureDetector(
              onTap: () => pc.playSong(s, list: shown),
              child: SizedBox(
                width: 140,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Art(s, size: 140, radius: 18),
                  const SizedBox(height: 8),
                  Text(s.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(s.artist, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                ]),
              ),
            );
          },
        ),
      ),
      sectionTitle(['All songs', 'New releases', 'Popular songs'][chip]),
      for (var i = 0; i < shown.length; i++) SongTile(shown[i], shown, rank: i + 1),
      sectionTitle('Artists'),
      SizedBox(
        height: 110,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: artists.length,
          separatorBuilder: (_, __) => const SizedBox(width: 16),
          itemBuilder: (context, i) {
            final name = artists[i];
            final s = songs.firstWhere((e) => e.artist == name);
            return GestureDetector(
              onTap: () => openArtist(context, name),
              child: SizedBox(
                width: 80,
                child: Column(children: [
                  Art(s, size: 72, radius: 36),
                  const SizedBox(height: 6),
                  Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                ]),
              ),
            );
          },
        ),
      ),
    ]);
  }
}

// ───────────────────────── EXPLORE (search + genres) ─────────────────────────
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});
  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String q = '';
  String? genre;
  @override
  Widget build(BuildContext context) {
    final genres = songs.map((s) => s.genre).toSet().toList();
    final results = songs.where((s) {
      final okGenre = genre == null || s.genre == genre;
      final t = q.toLowerCase();
      final okQuery = t.isEmpty ||
          s.title.toLowerCase().contains(t) ||
          s.artist.toLowerCase().contains(t) ||
          s.genre.toLowerCase().contains(t);
      return okGenre && okQuery;
    }).toList();
    final showResults = q.isNotEmpty || genre != null;

    return ListView(padding: const EdgeInsets.fromLTRB(20, 16, 20, 24), children: [
      const Center(child: Text('Explore', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700))),
      const SizedBox(height: 16),
      TextField(
        onChanged: (v) => setState(() => q = v.trim()),
        decoration: InputDecoration(
          hintText: 'Search music, artists',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: kCard,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        ),
      ),
      if (genre != null)
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: InputChip(label: Text(genre!), onDeleted: () => setState(() => genre = null)),
          ),
        ),
      sectionTitle(showResults ? 'Results' : 'Categories'),
      if (showResults)
        (results.isEmpty
            ? const Padding(
                padding: EdgeInsets.only(top: 30),
                child: Center(child: Text('No songs found.', style: TextStyle(color: Colors.white54))))
            : Column(children: [for (final s in results) SongTile(s, results)]))
      else
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 1.9,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          children: [
            for (final g in genres)
              GestureDetector(
                onTap: () => setState(() => genre = g),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  alignment: Alignment.topLeft,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      colors: [
                        songs.firstWhere((s) => s.genre == g).c1,
                        songs.firstWhere((s) => s.genre == g).c2,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Text(g, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                ),
              ),
          ],
        ),
    ]);
  }
}

// ───────────────────────── LIBRARY ─────────────────────────
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Align(alignment: Alignment.centerLeft, child: Text('Library', style: TextStyle(fon
