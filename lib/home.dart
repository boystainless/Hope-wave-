
part of 'main.dart';

// ───────────────────────── HOME ─────────────────────────

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int chip = 0;
  bool loading = true;
  String? loadError;

  @override
  void initState() {
    super.initState();
    _loadDiscover();
  }

  Future<void> _loadDiscover() async {
    try {
      await Jamendo.fetch(order: 'popularity_total', limit: 30);
      if (!mounted) return;
      setState(() {
        loading = false;
        loadError = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        loadError = 'Could not load music. Check your internet connection.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final popular = [...songs]
      ..sort((a, b) => b.plays.compareTo(a.plays));

    final lists = [
      songs,
      songs.reversed.toList(),
      popular,
    ];

    final shown = lists[chip];
    final artists = songs.map((s) => s.artist).toSet().toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/icon.png',
                width: 42,
                height: 42,
              ),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'HOPE WAVE',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                ),
                Text(
                  'Every Sound. Every Story.',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 20),

        Wrap(
          spacing: 8,
          children: [
            for (var i = 0; i < 3; i++)
              ChoiceChip(
                label: Text(
                  ['All', 'New releases', 'Popular'][i],
                ),
                selected: chip == i,
                selectedColor: kPurple,
                onSelected: (_) => setState(() => chip = i),
              ),
          ],
        ),

        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: kGradient,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Discover weekly',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Fresh tracks and hidden gems, picked for you.',
                      style: TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.black,
                      ),
                      onPressed: songs.isEmpty
                          ? null
                          : () => pc.playSong(songs.first, list: songs),
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Play'),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.headphones,
                size: 80,
                color: Colors.white54,
              ),
            ],
          ),
        ),

        if (loading)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(
              child: CircularProgressIndicator(color: kPurple),
            ),
          ),

        if (loadError != null)
          TextButton.icon(
            onPressed: () {
              setState(() {
                loading = true;
                loadError = null;
              });
              _loadDiscover();
            },
            icon: const Icon(Icons.refresh),
            label: Text(loadError!),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Art(s, size: 140, radius: 18),
                      const SizedBox(height: 8),
                      Text(
                        s.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        s.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        sectionTitle(['All songs', 'New releases', 'Popular songs'][chip]),

        for (var i = 0; i < shown.length; i++)
          SongTile(shown[i], shown, rank: i + 1),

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
                  child: Column(
                    children: [
                      Art(s, size: 72, radius: 36),
                      const SizedBox(height: 6),
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ───────────────────────── EXPLORE ─────────────────────────

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String q = '';
  String? genre;

  List<Song> results = [];
  bool searching = false;
  String? searchError;

  Future<void> _searchMusic(String value) async {
    final query = value.trim();

    if (query.isEmpty) return;

    setState(() {
      q = query;
      genre = null;
      searching = true;
      searchError = null;
      results = [];
    });

    try {
      final found = await Jamendo.fetch(
        search: query,
        limit: 30,
      );

      if (!mounted) return;

      setState(() {
        results = found;
        searching = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        searching = false;
        searchError = 'Search failed. Please check your internet connection.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final allGenres = songs.map((s) => s.genre).toSet().toList();

    final localResults = songs.where((s) {
      final matchesGenre = genre == null || s.genre == genre;
      final t = q.toLowerCase();

      final matchesQuery = t.isEmpty ||
          s.title.toLowerCase().contains(t) ||
          s.artist.toLowerCase().contains(t) ||
          s.genre.toLowerCase().contains(t);

      return matchesGenre && matchesQuery;
    }).toList();

    final showResults = q.isNotEmpty || genre != null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        const Center(
          child: Text(
            'Explore',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),

        const SizedBox(height: 16),

        TextField(
          textInputAction: TextInputAction.search,
          onSubmitted: _searchMusic,
          onChanged: (v) {
            setState(() {
              q = v.trim();
              genre = null;
              results = [];
              searchError = null;
            });
          },
          decoration: InputDecoration(
            hintText: 'Search songs and artists worldwide',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: IconButton(
              icon: const Icon(Icons.arrow_forward),
              onPressed: () => _searchMusic(q),
            ),
            filled: true,
            fillColor: kCard,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),

        if (genre != null)
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: InputChip(
                label: Text(genre!),
                onDeleted: () => setState(() => genre = null),
              ),
            ),
          ),

        sectionTitle(showResults ? 'Search results' : 'Categories'),

        if (searching)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(
              child: CircularProgressIndicator(color: kPurple),
            ),
          )

        else if (searchError != null)
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  searchError!,
                  style: const TextStyle(color: Colors.white70),
                ),
                TextButton(
                  onPressed: () => _searchMusic(q),
                  child: const Text('Try again'),
                ),
              ],
            ),
          )

        else if (showResults)
          Column(
            children: [
              if (results.isNotEmpty)
                for (final s in results)
                  SongTile(s, results)
              else if (localResults.isNotEmpty)
                for (final s in localResults)
                  SongTile(s, localResults)
              else
                const Padding(
                  padding: EdgeInsets.only(top: 30),
                  child: Center(
                    child: Text(
                      'No songs found. Try another artist or song.',
                      style: TextStyle(color: Colors.white54),
                    ),
                  ),
                ),
            ],
          )

        else
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            childAspectRatio: 1.9,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: [
              for (final g in allGenres)
                GestureDetector(
                  onTap: () => setState(() {
                    genre = g;
                    q = '';
                  }),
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
                    child: Text(
                      g,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
