part of 'main.dart';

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
