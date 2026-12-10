import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app/apple_music_theme.dart';
import '../controller/download_controller.dart';
import '../controller/play_history_controller.dart';
import '../controller/player_controller.dart';
import '../dao/backup_dao.dart';
import '../dao/update_dao.dart';

/// Información de IvJe Music.
class AboutView extends StatefulWidget {
  /// For the hidden "El despertar de IvJe Music" (7 taps on the logo).
  final PlayerController? player;
  final PlayHistoryController? history;
  final DownloadController? downloads;
  final String userName;

  const AboutView({
    super.key,
    this.player,
    this.history,
    this.downloads,
    this.userName = '',
  });

  static Future<void> open(
    BuildContext context, {
    PlayerController? player,
    PlayHistoryController? history,
    DownloadController? downloads,
    String userName = '',
  }) {
    return Navigator.of(context).push(
      CupertinoPageRoute<void>(
        builder: (_) => AboutView(
          player: player,
          history: history,
          downloads: downloads,
          userName: userName,
        ),
      ),
    );
  }

  @override
  State<AboutView> createState() => _AboutViewState();
}

class _AboutViewState extends State<AboutView> {
  static const String _facebookUrl = 'https://www.facebook.com/share/1A4qyYRtym/';
  static const String _ytmRsRepoUrl = 'https://github.com/grapedjuice/ytm-rs';
  bool _copied = false;
  bool _checkingUpdate = false;
  bool _backingUp = false;
  String? _updateStatus;
  String? _backupStatus;

  Future<void> _backupNow() async {
    if (_backingUp) return;
    setState(() {
      _backingUp = true;
      _backupStatus = 'Respaldando...';
    });
    final info = await BackupDao.backupAll(reason: 'manual');
    if (!mounted) return;
    setState(() {
      _backingUp = false;
      _backupStatus = info != null
          ? 'Copia guardada en:\n${info.backupPath}\nMúsica: ${info.musicBasePath}'
          : 'No se pudo completar el respaldo';
    });
  }

  Future<void> _openFacebook() async {
    try {
      await launchUrl(
        Uri.parse(_facebookUrl),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {}
  }

  Future<void> _checkUpdates() async {
    if (_checkingUpdate) return;
    setState(() {
      _checkingUpdate = true;
      _updateStatus = null;
    });
    final info = await UpdateDao.checkForUpdate();
    if (!mounted) return;
    setState(() => _checkingUpdate = false);
    if (info != null) {
      await UpdateDao.showUpdateDialog(context, info);
    } else {
      setState(() => _updateStatus = 'Tienes la última versión (${UpdateDao.currentVersion})');
    }
  }

  Future<void> _copyRepoUrl() async {
    await Clipboard.setData(const ClipboardData(text: _ytmRsRepoUrl));
    if (!mounted) return;
    setState(() => _copied = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _copied = false);
  }

  @override
  Widget build(BuildContext context) {
    final bg = AppleMusicTheme.bg(context);
    final surface = AppleMusicTheme.surface(context);
    final primary = AppleMusicTheme.labelPrimary(context);
    final secondary = AppleMusicTheme.labelSecondary(context);
    return CupertinoPageScaffold(
      backgroundColor: bg,
      navigationBar: const CupertinoNavigationBar(middle: Text('Información')),
      child: ListView(
        padding: const EdgeInsets.only(top: 108, bottom: 48),
        children: [
          const SizedBox(height: 20),
          Center(child: Image.asset('assets/ivje_music_icon.png', width: 112, height: 112)),
          const SizedBox(height: 14),
          Text('IvJe Music', textAlign: TextAlign.center,
            style: TextStyle(color: primary, fontSize: 27, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text('Tu música, a tu manera.', textAlign: TextAlign.center,
            style: TextStyle(color: secondary, fontSize: 14)),
          const SizedBox(height: 12),
          Center(child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(color: AppleMusicTheme.accentSoft, borderRadius: BorderRadius.circular(14)),
            child: Text('Versión ${UpdateDao.currentVersion}', style: const TextStyle(color: AppleMusicTheme.accent, fontWeight: FontWeight.w700)))),
          const SizedBox(height: 28),
          CupertinoListSection.insetGrouped(
            backgroundColor: bg,
            header: Text('CONECTA CON IVJE MUSIC', style: TextStyle(color: secondary, fontSize: 12, letterSpacing: .6)),
            children: [
              CupertinoListTile.notched(backgroundColor: surface,
                leading: const Icon(CupertinoIcons.person_2_fill, color: CupertinoColors.activeBlue, size: 27),
                title: Text('Facebook', style: TextStyle(color: primary, fontWeight: FontWeight.w600)),
                subtitle: const Text('Visita nuestra página', style: TextStyle(fontSize: 12)),
                trailing: Icon(CupertinoIcons.arrow_up_right_square, color: secondary), onTap: _openFacebook),
              CupertinoListTile.notched(backgroundColor: surface,
                leading: const Icon(CupertinoIcons.arrow_down_circle_fill, color: AppleMusicTheme.accent),
                title: Text('Buscar actualizaciones', style: TextStyle(color: primary)),
                subtitle: Text(_updateStatus ?? 'Comprobar si hay una versión nueva', style: TextStyle(color: secondary, fontSize: 12)),
                trailing: _checkingUpdate ? const CupertinoActivityIndicator() : const Icon(CupertinoIcons.chevron_forward),
                onTap: _checkingUpdate ? null : _checkUpdates),
              CupertinoListTile.notched(backgroundColor: surface,
                leading: const Icon(CupertinoIcons.cloud_upload_fill, color: CupertinoColors.systemGreen),
                title: Text('Respaldar datos y música', style: TextStyle(color: primary)),
                subtitle: Text(_backupStatus ?? 'Crear una copia de seguridad antes de actualizar', style: TextStyle(color: secondary, fontSize: 12)),
                trailing: _backingUp ? const CupertinoActivityIndicator() : const Icon(CupertinoIcons.chevron_forward),
                onTap: _backingUp ? null : _backupNow),
            ],
          ),
          CupertinoListSection.insetGrouped(
            backgroundColor: bg,
            header: Text('LICENCIAS Y CÓDIGO ABIERTO', style: TextStyle(color: secondary, fontSize: 12, letterSpacing: .6)),
            footer: Text('IvJe Music incorpora componentes de proyectos de código abierto. Se conservan sus avisos y licencias correspondientes.', style: TextStyle(color: secondary, fontSize: 12)),
            children: [CupertinoListTile(backgroundColor: surface,
              leading: const Icon(CupertinoIcons.doc_text, color: CupertinoColors.systemOrange),
              title: Text('ytm-rs y colaboradores', style: TextStyle(color: primary)),
              subtitle: const Text('Proyecto base bajo licencia GPL-3.0', style: TextStyle(fontSize: 12)),
              trailing: const Icon(CupertinoIcons.arrow_up_right_square),
              onTap: () => launchUrl(Uri.parse(_ytmRsRepoUrl), mode: LaunchMode.externalApplication))],
          ),
          const SizedBox(height: 24),
          Text('© 2026 IvJe Music', textAlign: TextAlign.center, style: TextStyle(color: secondary, fontSize: 12)),
        ],
      ),
    );
  }

}

