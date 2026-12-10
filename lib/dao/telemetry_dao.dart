import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../controller/download_controller.dart';
import '../controller/player_controller.dart';
import '../controller/profile_controller.dart';
import '../dto/track_dto.dart';
import 'update_dao.dart';

/// Anonymous, lightweight telemetry client for Apolo Music.
/// Sends periodic usage & playback duration heartbeats to Software Escobedo's
/// API-Validador (`telemetria_apolo.php`), which resolves approximate location
/// from the public connection IP. Never blocks playback or fails visibly offline.
class TelemetryDao {
  static const String endpointUrl =
      'https://softwarescobedo.com.mx/api_validacion/telemetria_apolo.php';
  static const String _apiKey = 'APOLO_MUSIC_2026_TEL_#5E2B9D4A7C1F';

  final http.Client _http;
  final PlayerController _player;
  final ProfileController _profiles;
  final DownloadController _downloads;

  String? _clientId;
  String? _lastTrackedVideoId;
  String? _lastSentAvatarHash;
  String? _lastProfileName;
  bool _inForeground = true;
  int _pendingPlaybackSec = 0;
  int _pendingAppSec = 0;
  int _pendingBackgroundSec = 0;
  Timer? _tickTimer;
  Timer? _flushTimer;
  bool _started = false;

  TelemetryDao(
    this._player,
    this._profiles,
    this._downloads, {
    http.Client? client,
  }) : _http = client ?? http.Client();

  Future<void> start() async {
    // Privacy: usage, playback and profile telemetry are disabled.
    _started = true;
  }

  void setAppForeground(bool foreground) {
    final wasForeground = _inForeground;
    _inForeground = foreground;
    if (wasForeground && !foreground) {
      unawaited(flush(accion: 'app_background'));
    } else if (!wasForeground && foreground) {
      unawaited(flush(accion: 'heartbeat'));
    }
  }

  void _onProfileChanged() {
    final active = _profiles.activeProfile;
    if (active.name != _lastProfileName || active.avatarPath != null) {
      _lastProfileName = active.name;
      unawaited(flush(accion: 'heartbeat'));
    }
  }

  void _onPlayerChanged() {
    final track = _player.currentTrack;
    if (track != null && track.id != _lastTrackedVideoId) {
      _lastTrackedVideoId = track.id;
      unawaited(
        flush(
          accion: 'track_play',
          trackTitle: track.title,
          trackArtist: track.artistLine,
          offline: _player.currentStream?.isLocal ?? false,
        ),
      );
    }
  }

  /// Sends an explicit telemetry event when the user plays a song from the
  /// author's recommendation modal.
  void trackPromoPlay(TrackDto track) {
    _lastTrackedVideoId = track.id;
    unawaited(
      flush(
        accion: 'promo_play',
        trackTitle: track.title,
        trackArtist: track.artistLine,
        offline: false,
      ),
    );
  }

  Future<void> flush({
    required String accion,
    String? trackTitle,
    String? trackArtist,
    bool? offline,
  }) async {
    // Intentionally no network request: profile data stays on this device.
  }

  static String _deviceLabel() {
    final model = UpdateDao.deviceModel;
    if (model != null && model.isNotEmpty) return model;
    try {
      final host = Platform.localHostname.trim();
      if (host.isNotEmpty && host != 'localhost') {
        return '${Platform.operatingSystem} ($host)';
      }
    } catch (_) {}
    return Platform.operatingSystem;
  }

  /// Anonymous install ID shared with the error reporter.
  static Future<String> loadOrCreateClientId() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final f = File('${appDir.path}/apolo_client_id.txt');
      if (await f.exists()) {
        final existing = (await f.readAsString()).trim();
        if (existing.length >= 8) return existing;
      }
      final generated = _generateUuidV4();
      await f.writeAsString(generated, flush: true);
      return generated;
    } catch (_) {
      return _generateUuidV4();
    }
  }

  static String _generateUuidV4() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  void dispose() {
    _player.removeListener(_onPlayerChanged);
    _profiles.removeListener(_onProfileChanged);
    _tickTimer?.cancel();
    _flushTimer?.cancel();
  }
}
