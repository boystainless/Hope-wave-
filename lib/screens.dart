
part of 'main.dart';

// ───────────────────────── LIBRARY ─────────────────────────

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Library',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const TabBar(
            indicatorColor: kPurple,
            labelColor: kPurple,
            tabs: [
              Tab(text: 'Favourites'),
              Tab(text: 'Recently played'),
            ],
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: pc,
              builder: (context, _) {
                final favList =
                    songs.where((s) => pc.favs.contains(s.id)).toList();

                final recList =
                    pc.recent.map(songById).whereType<Song>().toList();

                Widget body(List<Song> l, String empty) {
                  return l.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(30),
                            child: Text(
                              empty,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white54),
                            ),
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                          children: [
                            for (final s in l) SongTile(s, l),
                          ],
                        );
                }

                return TabBarView(
                  children: [
                    body(favList, 'No favourites yet.\nTap the heart on any song.'),
                    body(recList, 'Nothing played yet.\nPlay a song and it will appear here.'),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── ARTIST PROFILE ─────────────────────────

class ArtistScreen extends StatelessWidget {
  final String name;

  const ArtistScreen(this.name, {super.key});

  @override
  Widget build(BuildContext context) {
    final list = songs.where((s) => s.artist == name).toList();

    if (list.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(name)),
        body: const Center(
          child: Text(
            'No songs available for this artist yet.',
            style: TextStyle(color: Colors.white70),
          ),
        ),
      );
    }

    final first = list.first;
    final plays = list.fold<int>(0, (a, s) => a + s.plays);

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            height: 300,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [first.c1, first.c2, kBg],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SafeArea(
              child: Stack(
                children: [
                  Positioned(
                    top: 4,
                    left: 4,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    bottom: 16,
                    right: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.music_note, color: kPurple, size: 18),
                            SizedBox(width: 6),
                            Text(
                              'ARTIST',
                              style: TextStyle(
                                fontSize: 12,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          name.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          '${first.genre} • ${_fmtPlays(plays)} plays',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: kPurple,
                    minimumSize: const Size(140, 46),
                  ),
                  onPressed: () => pc.playSong(list.first, list: list),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Play'),
                ),
                sectionTitle('Popular'),
                for (var i = 0; i < list.length; i++)
                  SongTile(list[i], list, rank: i + 1),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _fmtPlays(int n) =>
    n >= 1000 ? '${(n / 1000).toStringAsFixed(1)}K' : '$n';

// ───────────────────────── FULL PLAYER ─────────────────────────

String _fmt(Duration d) =>
    '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: pc,
      builder: (context, _) {
        final s = pc.current;

        if (s == null) return const Scaffold();

        final fav = pc.favs.contains(s.id);
        final w = MediaQuery.of(context).size.width;

        final upNext = [
          for (var i = 1;
              i <= 3 && i < pc.queue.length;
              i++)
            pc.queue[(pc.index + i) % pc.queue.length],
        ];

        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF4A0E8F), kBg],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.keyboard_arrow_down,
                          size: 32,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Expanded(
                        child: Center(
                          child: Text(
                            'NOW PLAYING',
                            style: TextStyle(
                              letterSpacing: 2,
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Art(s, size: w - 64, radius: 24),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => openArtist(context, s.artist),
                              child: Text(
                                s.artist,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        iconSize: 30,
                        icon: Icon(
                          fav ? Icons.favorite : Icons.favorite_border,
                          color: fav ? kPurple : Colors.white,
                        ),
                        onPressed: () => pc.toggleFav(s),
                      ),
                    ],
                  ),
                  if (pc.error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        pc.error!,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                    ),
                  const SizedBox(height: 8),
                  StreamBuilder<Duration>(
                    stream: pc.player.positionStream,
                    builder: (context, snap) {
                      final pos = snap.data ?? Duration.zero;
                      final dur = pc.player.duration ?? Duration.zero;

                      final maxMs = dur.inMilliseconds <= 0
                          ? 1.0
                          : dur.inMilliseconds.toDouble();

                      final val = pos.inMilliseconds
                          .toDouble()
                          .clamp(0.0, maxMs);

                      return Column(
                        children: [
                          Slider(
                            value: val,
                            max: maxMs,
                            onChanged: (v) => pc.player.seek(
                              Duration(milliseconds: v.toInt()),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _fmt(pos),
                                  style: const TextStyle(
                                    color: Colors.white70,
                                  ),
                                ),
                                Text(
                                  _fmt(dur),
                                  style: const TextStyle(
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        iconSize: 44,
                        icon: const Icon(Icons.skip_previous),
                        onPressed: pc.previous,
                      ),
                      const SizedBox(width: 12),
                      const PlayPause(size: 72),
                      const SizedBox(width: 12),
                      IconButton(
                        iconSize: 44,
                        icon: const Icon(Icons.skip_next),
                        onPressed: pc.next,
                      ),
                    ],
                  ),
                  sectionTitle('Up next'),
                  for (final n in upNext)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Art(n, size: 44, radius: 10),
                      title: Text(n.title),
                      subtitle: Text(
                        n.artist,
                        style: const TextStyle(color: Colors.white54),
                      ),
                      onTap: () => pc.playSong(n, list: pc.queue),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
