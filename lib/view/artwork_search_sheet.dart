import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';

import '../app/apple_music_theme.dart';
import '../controller/local_music_controller.dart';
import '../controller/player_controller.dart';
import '../dao/artwork_search_dao.dart';
import '../dto/track_dto.dart';

class ArtworkSearchSheet extends StatefulWidget {
  final TrackDto track;
  final PlayerController player;
  const ArtworkSearchSheet({super.key, required this.track, required this.player});

  static Future<void> show(BuildContext context, TrackDto track, PlayerController player) =>
      showCupertinoModalPopup<void>(context: context, builder: (_) => ArtworkSearchSheet(track: track, player: player));

  @override
  State<ArtworkSearchSheet> createState() => _ArtworkSearchSheetState();
}

class _ArtworkSearchSheetState extends State<ArtworkSearchSheet> {
  final _dao = ArtworkSearchDao();
  late final TextEditingController _query = TextEditingController(text: '${widget.track.title} ${widget.track.artistLine}'.trim());
  List<ArtworkSearchResult> _results = const [];
  bool _loading = false;
  String? _error;

  @override
  void initState() { super.initState(); _search(); }

  Future<void> _search() async {
    setState(() { _loading = true; _error = null; });
    try {
      final results = await _dao.search(_query.text, '');
      if (!mounted) return;
      setState(() { _results = results; _loading = false; });
      if (results.isEmpty) setState(() => _error = 'No encontramos portadas. Prueba con otro título o artista.');
    } catch (_) {
      if (mounted) setState(() { _loading = false; _error = 'No se pudo buscar. Comprueba tu conexión.'; });
    }
  }

  Future<void> _select(ArtworkSearchResult result) async {
    await LocalMusicController.instance.updateArtwork(widget.track.id, result.artworkUrl);
    widget.player.updateTrackArtwork(widget.track.id, result.artworkUrl);
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() { _query.dispose(); _dao.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => CupertinoPageScaffold(
    backgroundColor: const Color(0xFF17171A),
    navigationBar: CupertinoNavigationBar(
      middle: const Text('Buscar portada'),
      trailing: CupertinoButton(padding: EdgeInsets.zero, onPressed: _search, child: const Text('Buscar')),
    ),
    child: SafeArea(child: Column(children: [
      Padding(padding: const EdgeInsets.all(14), child: CupertinoSearchTextField(
        controller: _query, placeholder: 'Canción o artista', onSubmitted: (_) => _search(),
      )),
      if (_loading) const Padding(padding: EdgeInsets.all(16), child: CupertinoActivityIndicator()),
      if (_error != null) Padding(padding: const EdgeInsets.all(18), child: Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: CupertinoColors.systemGrey))),
      Expanded(child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
        itemCount: _results.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final result = _results[index];
          return CupertinoButton(
            padding: const EdgeInsets.all(8), color: const Color(0xFF242428),
            onPressed: () => _select(result),
            child: Row(children: [
              ClipRRect(borderRadius: BorderRadius.circular(7), child: CachedNetworkImage(
                imageUrl: result.artworkUrl, width: 58, height: 58, fit: BoxFit.cover,
                errorWidget: (_, __, ___) => const SizedBox(width: 58, height: 58, child: Icon(CupertinoIcons.music_note)),
              )),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(result.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: CupertinoColors.white, fontWeight: FontWeight.w600)),
                const SizedBox(height: 3),
                Text('${result.artist} · ${result.album}', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: CupertinoColors.systemGrey, fontSize: 12)),
              ])),
              const Icon(CupertinoIcons.checkmark_circle, color: AppleMusicTheme.accent),
            ]),
          );
        },
      )),
    ])),
  );
}
