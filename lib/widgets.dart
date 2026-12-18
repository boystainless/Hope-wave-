
part of 'main.dart';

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
      clipBehavior: Clip.antiAlias,
      child: song.image != null && song.image!.isNotEmpty
          ? Image.network(
              song.image!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  _fallbackArtwork(),
            )
          : _fallbackArtwork(),
    );
  }

  Widget _fallbackArtwork() {
    return Center(
      child: Icon(
        Icons.graphic_eq,
        color: Colors.white.withAlpha(210),
        size: size * 0.45,
      ),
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
              child: const CircularProgressIndicator(
                strokeWidth: 3,
                color: Colors.white,
              ),
            ),
          );
        }

        return IconButton(
          iconSize: size,
          padding: EdgeInsets.zero,
          icon: Icon(
            playing
                ? Icons.pause_circle_filled
                : Icons.play_circle_filled,
            color: Colors.white,
          ),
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
          leading: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (rank != null)
                SizedBox(
                  width: 24,
                  child: Text(
                    '$rank',
                    style: const TextStyle(color: Colors.white54),
                  ),
                ),
              Art(song),
            ],
          ),
          title: Text(
            song.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isCurrent ? kPurple : Colors.white,
            ),
          ),
          subtitle: Text(
            '${song.artist} • ${song.genre}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white54),
          ),
          trailing: IconButton(
            icon: Icon(
              fav ? Icons.favorite : Icons.favorite_border,
              color: fav ? kPurple : Colors.white54,
            ),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            t,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );

void openArtist(BuildContext c, String name) =>
    Navigator.push(c, MaterialPageRoute(builder: (_) => ArtistScreen(name)));

void openPlayer(BuildContext c) =>
    Navigator.push(
      c,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const PlayerScreen(),
      ),
    );

// ───────────────────────── SHELL ─────────────────────────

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
        child: IndexedStack(
          index: tab,
          children: const [
            HomeScreen(),
            ExploreScreen(),
            LibraryScreen(),
          ],
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MiniPlayer(),
          NavigationBar(
            backgroundColor: const Color(0xFF0B0A10),
            indicatorColor: kPurple.withAlpha(90),
            selectedIndex: tab,
            onDestinationSelected: (i) => setState(() => tab = i),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.explore_outlined),
                selectedIcon: Icon(Icons.explore),
                label: 'Explore',
              ),
              NavigationDestination(
                icon: Icon(Icons.library_music_outlined),
                selectedIcon: Icon(Icons.library_music),
                label: 'Library',
              ),
            ],
          ),
        ],
      ),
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
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF5A14B0),
                  Color(0xFF2A0A55),
                ],
              ),
            ),
            child: Row(
              children: [
                Art(s, size: 44, radius: 10),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        pc.error ?? s.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: pc.error != null
                              ? Colors.redAccent
                              : Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const PlayPause(size: 44),
              ],
            ),
          ),
        );
      },
    );
  }
}
