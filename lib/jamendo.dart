part of 'main.dart';

// ───────────────────────── JAMENDO (free Creative Commons music) ─────────────────────────
// Free, non-commercial use. Before earning money from HOPE WAVE,
// contact licensing@jamendo.com. Credit Jamendo and the artists.
const kJamendoId = 'c61afd49';

// Gives every song its own purple/blue/pink colours (used when there is no cover picture).
Color _hue(String key, double light) {
  final n = key.codeUnits.fold<int>(7, (a, c) => (a * 31 + c) & 0xFFFFFF);
  return HSLColor.fromAHSL(1, 240 + (n % 120).toDouble(), 0.7, light).toColor();
}

void registerSongs(List<Song> list) {
  for (final s in list) {
    if (!songs.any((e) => e.id == s.id)) songs.add(s);
  }
}

Song? songFromJamendo(Map<String, dynamic> j) {
  final audio = '${j['audio'] ?? ''}';
  if (audio.isEmpty) return null;
  final id = 'j${j['id']}';
  var genre = 'Music';
  final mi = j['musicinfo'];
  if (mi is Map && mi['tags'] is Map) {
    final g = (mi['tags'] as Map)['genres'];
    if (g is List && g.isNotEmpty) {
      final t = '${g.first}';
      if (t.isNotEmpty) genre = t[0].toUpperCase() + t.substring(1);
    }
  }
  final img = '${j['image'] ?? ''}';
  final lic = '${j['license_ccurl'] ?? ''}';
  return Song(id, '${j['name']}', '${j['artist_name']}', genre, audio,
      _hue(id, 0.55), _hue(id, 0.22), 0,
      image: img.isEmpty ? null : img, license: lic.isEmpty ? null : lic);
}

class Jamendo {
  static Future<List<Song>> fetch({
    String? search,
    String? tag,
    String? order,
    int limit = 30,
  }) async {
    final params = <String, String>{
      'client_id': kJamendoId,
      'format': 'json',
      'limit': '$limit',
      'imagesize': '300',
      'audioformat': 'mp32',
      'include': 'musicinfo',
    };
    if (search != null && search.isNotEmpty) params['search'] = search;
    if (tag != null && tag.isNotEmpty) params['tags'] = tag;
    if (order != null) params['order'] = order;

    final uri = Uri.https('api.jamendo.com', '/v3.0/tracks/', params);
    final res = await http.get(uri).timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) throw Exception('Server error ${res.statusCode}');
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    final head = body['headers'];
    if (head is Map && head['status'] != 'success') {
      throw Exception('${head['error_message']}');
    }
    final out = <Song>[];
    for (final r in (body['results'] as List? ?? [])) {
      if (r is Map<String, dynamic>) {
        final s = songFromJamendo(r);
        if (s != null) out.add(s);
      }
    }
    registerSongs(out);
    return out;
  }
}
