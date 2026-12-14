import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';

import '../app/apple_music_theme.dart';

/// Directorio de radios en vivo basado en Radio Browser (API comunitaria gratuita).
class OnlineRadiosView extends StatefulWidget {
  const OnlineRadiosView({super.key});

  @override
  State<OnlineRadiosView> createState() => _OnlineRadiosViewState();
}

class _OnlineRadiosViewState extends State<OnlineRadiosView> {
  final _search = TextEditingController();
  final _audio = AudioPlayer();
  List<Map<String, dynamic>> _stations = [];
  bool _loading = false;
  String? _error;
  String? _playingId;

  @override
  void initState() {
    super.initState();
    _loadStations();
    _audio.playerStateStream.listen((state) {
      if (mounted && state.processingState == ProcessingState.completed) {
        setState(() => _playingId = null);
      }
    });
  }

  Future<void> _loadStations({String query = ''}) async {
    setState(() { _loading = true; _error = null; });
    try {
      final uri = Uri.https('de1.api.radio-browser.info', '/json/stations/search', {
        if (query.trim().isNotEmpty) 'name': query.trim(),
        'countrycode': 'MX',
        'hidebroken': 'true',
        'limit': '60',
        'order': 'clickcount',
        'reverse': 'true',
      });
      final response = await http.get(uri, headers: {
        'User-Agent': 'IvJeMusic/1.0 (Android; online radio directory)',
        'Accept': 'application/json',
      }).timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) throw Exception('Servidor respondió ${response.statusCode}');
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is! List) throw const FormatException('Respuesta de radios no válida');
      final stations = data.whereType<Map>().map((e) => Map<String, dynamic>.from(e))
          .where((e) => (e['url_resolved'] as String? ?? '').startsWith('http'))
          .toList();
      if (!mounted) return;
      setState(() { _stations = stations; _loading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { _loading = false; _error = 'No se pudo cargar el directorio. Comprueba tu conexión e inténtalo de nuevo.'; });
    }
  }

  Future<void> _play(Map<String, dynamic> station) async {
    final id = '${station['stationuuid'] ?? station['url_resolved']}';
    if (_playingId == id) {
      await _audio.pause();
      if (mounted) setState(() => _playingId = null);
      return;
    }
    try {
      await _audio.stop();
      await _audio.setUrl(station['url_resolved'] as String);
      await _audio.play();
      if (mounted) setState(() => _playingId = id);
    } catch (_) {
      if (mounted) {
        setState(() => _playingId = null);
        showCupertinoDialog<void>(context: context, builder: (context) => CupertinoAlertDialog(
          title: const Text('Radio no disponible'),
          content: const Text('Esta emisora puede estar fuera de línea o bloquear la reproducción. Prueba otra estación.'),
          actions: [CupertinoDialogAction(isDefaultAction: true, onPressed: () => Navigator.pop(context), child: const Text('Aceptar'))],
        ));
      }
    }
  }

  @override
  void dispose() {
    _search.dispose();
    _audio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CupertinoPageScaffold(
    backgroundColor: AppleMusicTheme.backgroundDark,
    navigationBar: const CupertinoNavigationBar(middle: Text('Radios online'), backgroundColor: Color(0xEE111114)),
    child: SafeArea(child: Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 14, 16, 10), child: CupertinoSearchTextField(
        controller: _search,
        placeholder: 'Buscar emisora',
        onSubmitted: (value) => _loadStations(query: value),
        onSuffixTap: () { _search.clear(); _loadStations(); },
      )),
      Expanded(child: _loading && _stations.isEmpty
        ? const Center(child: CupertinoActivityIndicator())
        : _error != null && _stations.isEmpty
          ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(_error!, textAlign: TextAlign.center), CupertinoButton(onPressed: () => _loadStations(query: _search.text), child: const Text('Reintentar'))]))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              itemCount: _stations.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final station = _stations[index];
                final id = '${station['stationuuid'] ?? station['url_resolved']}';
                final playing = _playingId == id;
                final name = (station['name'] as String? ?? 'Radio sin nombre').trim();
                final tags = (station['tags'] as String? ?? '').split(',').take(3).join(' · ');
                return CupertinoListTile(
                  padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
                  backgroundColor: const Color(0xFF202024),
                  leading: Container(width: 46, height: 46, decoration: BoxDecoration(color: const Color(0xFF34343A), borderRadius: BorderRadius.circular(12)), child: const Icon(CupertinoIcons.antenna_radiowaves_left_right, color: CupertinoColors.white)),
                  title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(tags.isEmpty ? 'México · Radio en vivo' : tags, maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: CupertinoButton(padding: EdgeInsets.zero, onPressed: () => _play(station), child: Icon(playing ? CupertinoIcons.pause_fill : CupertinoIcons.play_fill, color: const Color(0xFFFF3158))),
                  onTap: () => _play(station),
                );
              },
            )),
      const Padding(padding: EdgeInsets.fromLTRB(16, 0, 16, 10), child: Text('Directorio gratuito Radio Browser. Las emisoras y sus transmisiones pertenecen a sus respectivos operadores.', textAlign: TextAlign.center, style: TextStyle(color: CupertinoColors.systemGrey, fontSize: 11))),
    ])),
  );
}
