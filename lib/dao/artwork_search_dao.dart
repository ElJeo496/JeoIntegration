import 'dart:convert';

import 'package:http/http.dart' as http;

class ArtworkSearchResult {
  final String title;
  final String artist;
  final String album;
  final String artworkUrl;
  const ArtworkSearchResult({required this.title, required this.artist, required this.album, required this.artworkUrl});
}

/// Public iTunes Search API lookup. No API key is required; only the search
/// terms are sent, never the local audio file or its filesystem path.
class ArtworkSearchDao {
  final http.Client _client;
  ArtworkSearchDao({http.Client? client}) : _client = client ?? http.Client();

  void dispose() => _client.close();

  Future<List<ArtworkSearchResult>> search(String title, String artist) async {
    final term = '$title $artist'.trim();
    if (term.isEmpty) return const [];
    final uri = Uri.https('itunes.apple.com', '/search', {
      'term': term,
      'entity': 'song',
      'limit': '25',
      'country': 'MX',
    });
    final response = await _client.get(uri).timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) throw Exception('No se pudo consultar el catálogo');
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) return const [];
    final results = decoded['results'];
    if (results is! List) return const [];
    final out = <ArtworkSearchResult>[];
    final seen = <String>{};
    for (final item in results) {
      if (item is! Map) continue;
      var url = (item['artworkUrl100'] as String? ?? '').trim();
      if (url.isEmpty) continue;
      url = url.replaceAll('100x100bb', '600x600bb');
      if (!seen.add(url)) continue;
      out.add(ArtworkSearchResult(
        title: (item['trackName'] as String? ?? '').trim(),
        artist: (item['artistName'] as String? ?? '').trim(),
        album: (item['collectionName'] as String? ?? '').trim(),
        artworkUrl: url,
      ));
    }
    return out;
  }
}
