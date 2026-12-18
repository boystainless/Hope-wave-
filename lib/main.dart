
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

part 'widgets.dart';
part 'home.dart';
part 'screens.dart';
part 'jamendo.dart';

// ───────────────────────── THEME ─────────────────────────

const kPurple = Color(0xFFA23BFF);
const kBg = Color(0xFF050507);
const kCard = Color(0xFF14111C);

const kGradient = LinearGradient(
  colors: [Color(0xFFB84DFF), Color(0xFF6A1BD1)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

// ───────────────────────── SONG DATA ─────────────────────────

class Song {
  final String id, title, artist, genre, url;
  final Color c1, c2;
  final int plays;
  final String? image;
  final String? license;

  const Song(
    this.id,
    this.title,
    this.artist,
    this.genre,
    this.url,
    this.c1,
    this.c2,
    this.plays, {
    this.image,
    this.license,
  });
}

String _u(int n) =>
    'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-$n.mp3';

final List<Song> songs = [
  Song('1', 'Lagos Lights', 'Luna Okoye', 'Afrobeats', _u(1),
      const Color(0xFFB84DFF), const Color(0xFF3A0CA3), 32800),
  Song('2', 'Golden Hour', 'Kairo Vale', 'Pop', _u(2),
      const Color(0xFFFF7AC6), const Color(0xFF7B2FF7), 21400),
  Song('3', 'Rise Again', 'Grace Nwosu', 'Gospel', _u(3),
      const Color(0xFFFFC857), const Color(0xFF8E2DE2), 18900),
  Song('4', 'Midnight Wave', 'Neon Harbor', 'Electronic', _u(4),
      const Color(0xFF4CC9F0), const Color(0xFF560BAD), 40200),
  Song('5', 'Street Poetry', 'Dre Mensah', 'Hip Hop', _u(5),
      const Color(0xFF9D4EDD), const Color(0xFF10002B), 27500),
  Song('6', 'Soft Rain', 'Amara Bell', 'Chill', _u(6),
      const Color(0xFF80FFDB), const Color(0xFF5E60CE), 15300),
  Song('7', 'Slow Dance', 'Tobi Rivers', 'R&B', _u(7),
      const Color(0xFFF72585), const Color(0xFF3F0D6B), 22100),
  Song('8', 'Home Again', 'Luna Okoye', 'Afrobeats', _u(8),
      const Color(0xFFE0AAFF), const Color(0xFF7209B7), 29700),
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

  Song? get current =>
      (index >= 0 && index < queue.length) ? queue[index] : null;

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

    if (recent.length > 20) {
      recent = recent.sublist(0, 20);
    }

    _prefs?.setStringList('recent', recent);
  }
}

final pc = PlayerController();

// ───────────────────────── APP START ─────────────────────────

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
        colorScheme: const ColorScheme.dark(
          primary: kPurple,
          surface: kBg,
        ),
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
