import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors;
import '../controller/player_controller.dart';
import '../dto/track_dto.dart';
import 'widgets/artwork_image.dart';

/// Jeo-inspired glass / neon player surface, adapted to IvJe Music playback engine.
class CristalSkin extends StatelessWidget {
  final PlayerController player;
  final TrackDto track;
  final VoidCallback onLyrics, onQueue, onEffects, onToolbox, onArtwork, onShareLyrics;
  const CristalSkin({super.key, required this.player, required this.track,
    required this.onLyrics, required this.onQueue, required this.onEffects, required this.onToolbox, required this.onArtwork, required this.onShareLyrics});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: player,
    builder: (context, _) {
      final accent = player.palette.accent;
      final duration = player.duration;
      final position = player.position;
      final progress = duration.inMilliseconds <= 0 ? 0.0 :
        (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0);
      return LayoutBuilder(builder: (context, constraints) {
        final compact = constraints.maxHeight < 690;
        final artSize = (constraints.maxWidth * (compact ? .48 : .56)).clamp(150.0, 250.0);
        return SingleChildScrollView(physics: const BouncingScrollPhysics(), child: Padding(padding: const EdgeInsets.fromLTRB(18, 10, 18, 18), child: Column(
        mainAxisSize: MainAxisSize.min, children: [
          Row(children: [const Icon(CupertinoIcons.sparkles, color: Color(0xFFB8F5FF), size: 18),
            const SizedBox(width: 9), const Text('CRISTAL SKIN', style: TextStyle(color: Color(0xDDFFFFFF), fontSize: 11, letterSpacing: 2.2, fontWeight: FontWeight.w800)),
            const Spacer(),
            _glassIcon(CupertinoIcons.photo, Colors.white, onArtwork),
            const SizedBox(width: 7),
            _glassIcon(CupertinoIcons.share, Colors.white, onShareLyrics),
            const SizedBox(width: 7),
            _glassIcon(CupertinoIcons.slider_horizontal_3, accent, onToolbox)]),
          SizedBox(height: compact ? 8 : 18),
          Container(width: artSize, height: artSize, decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(34),
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [accent.withOpacity(.48), const Color(0xFF101827), const Color(0xFF06090F)]),
            border: Border.all(color: Colors.white.withOpacity(.26)),
            boxShadow: [BoxShadow(color: accent.withOpacity(.22), blurRadius: 38, spreadRadius: 2)]),
            clipBehavior: Clip.antiAlias,
            child: Stack(alignment: Alignment.center, children: [
              Positioned.fill(child: ArtworkImage(thumbs: track.thumbs, size: artSize, borderRadius: 34, cdnPx: 600)),
              Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(34),
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  colors: [Colors.black.withOpacity(.06), Colors.black.withOpacity(.48)]),
              ))),
              Positioned(top: 18, left: 18, child: Icon(CupertinoIcons.waveform, color: Colors.white.withOpacity(.78), size: 30)),
              Positioned(bottom: 16, right: 18, child: Text('IVJE MUSIC', style: TextStyle(color: Colors.white.withOpacity(.88), fontSize: 10, letterSpacing: 3, fontWeight: FontWeight.bold)))])),
          SizedBox(height: compact ? 12 : 22),
          Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5), Text(track.artistLine, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white.withOpacity(.68), fontSize: 14)),
          SizedBox(height: compact ? 12 : 20),
          _Waveform(progress: progress, color: accent, playing: player.isPlaying, onSeek: (v) {
            if (duration > Duration.zero) player.seek(Duration(milliseconds: (duration.inMilliseconds * v).round()));
          }),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(_time(position), style: _timeStyle), Text('-${_time(duration-position)}', style: _timeStyle)]),
          SizedBox(height: compact ? 8 : 14),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _glassIcon(CupertinoIcons.shuffle, player.shuffle ? accent : Colors.white70, player.toggleShuffle),
            _glassIcon(CupertinoIcons.backward_end_fill, Colors.white, player.skipPrevious),
            _glassIcon(player.isPlaying ? CupertinoIcons.pause_fill : CupertinoIcons.play_fill, Colors.white, player.togglePlayPause, large: true, accent: accent),
            _glassIcon(CupertinoIcons.forward_end_fill, Colors.white, player.skipNext),
            _glassIcon(CupertinoIcons.repeat, player.repeat.index == 0 ? Colors.white70 : accent, player.cycleRepeat)]),
          SizedBox(height: compact ? 9 : 15),
          Row(children: [Expanded(child: _action('LETRAS', CupertinoIcons.quote_bubble, onLyrics)), const SizedBox(width: 8),
            Expanded(child: _action('EFECTOS', CupertinoIcons.slider_horizontal_3, onEffects)), const SizedBox(width: 8),
            Expanded(child: _action('COLA', CupertinoIcons.list_bullet, onQueue))]),
        ])));
      });
    });

  static Widget _glassIcon(IconData icon, Color color, VoidCallback tap, {bool large = false, Color accent = const Color(0xFF20D9FF)}) => GestureDetector(onTap: tap,
    child: Container(width: large ? 62 : 43, height: large ? 62 : 43, decoration: BoxDecoration(shape: BoxShape.circle,
      color: Colors.white.withOpacity(large ? .18 : .075), border: Border.all(color: Colors.white.withOpacity(.20)),
      boxShadow: large ? [BoxShadow(color: accent.withOpacity(.35), blurRadius: 20)] : null), child: Icon(icon, color: color, size: large ? 27 : 19)));
  static Widget _action(String label, IconData icon, VoidCallback tap) => GestureDetector(onTap: tap,
    child: Container(height: 42, decoration: BoxDecoration(color: Colors.white.withOpacity(.09), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white.withOpacity(.15))),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, color: Colors.white, size: 15), const SizedBox(width: 5), Text(label, style: const TextStyle(color: Colors.white, fontSize: 9, letterSpacing: .8, fontWeight: FontWeight.bold))])));
  static const _timeStyle = TextStyle(color: Color(0xAAFFFFFF), fontSize: 11);
  static String _time(Duration d) { final s = math.max(0, d.inSeconds); return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}'; }
}

class _Waveform extends StatelessWidget {
  final double progress; final Color color; final bool playing; final ValueChanged<double> onSeek;
  const _Waveform({required this.progress, required this.color, required this.playing, required this.onSeek});
  @override Widget build(BuildContext context) => GestureDetector(behavior: HitTestBehavior.opaque,
    onTapDown: (d) { final box = context.findRenderObject() as RenderBox; onSeek((d.localPosition.dx / box.size.width).clamp(0.0, 1.0)); },
    onHorizontalDragUpdate: (d) { final box = context.findRenderObject() as RenderBox; onSeek((d.localPosition.dx / box.size.width).clamp(0.0, 1.0)); },
    child: SizedBox(height: 48, width: double.infinity, child: CustomPaint(painter: _WavePainter(progress, color, playing))));
}
class _WavePainter extends CustomPainter {
  final double progress; final Color color; final bool playing;
  _WavePainter(this.progress, this.color, this.playing);
  @override void paint(Canvas canvas, Size size) {
    final paint = Paint()..strokeCap = StrokeCap.round..strokeWidth = 2.6;
    const count = 64;
    for (var i=0; i<count; i++) { final x=size.width*i/count; final envelope=.22+.78*math.sin(math.pi*(i+1)/(count+1));
      final wave=.25+.75*((math.sin(i*2.37)+1)/2); final h=size.height*.46*envelope*wave*(playing?1:.82);
      paint.color=i/count<=progress?color:Colors.white.withOpacity(.36); canvas.drawLine(Offset(x,(size.height-h)/2),Offset(x,(size.height+h)/2),paint); }
    paint..color=Colors.white..strokeWidth=1.4; canvas.drawLine(Offset(size.width*progress,1),Offset(size.width*progress,size.height-1),paint);
  }
  @override bool shouldRepaint(covariant _WavePainter old) => old.progress!=progress || old.color!=color || old.playing!=playing;
}
