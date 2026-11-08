import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Vídeo da pasta assets, sempre sem som, em loop. Começa sozinho e
/// pausa/continua ao tocar. Se o vídeo não puder ser carregado (ex.: nos
/// testes), mostra a foto de capa no lugar.
class MutedVideo extends StatefulWidget {
  final String asset;
  final String? poster;
  final String? caption;
  final double aspectRatio;
  const MutedVideo({
    super.key,
    required this.asset,
    this.poster,
    this.caption,
    this.aspectRatio = 9 / 16,
  });

  @override
  State<MutedVideo> createState() => _MutedVideoState();
}

class _MutedVideoState extends State<MutedVideo> {
  VideoPlayerController? _c;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      final c = VideoPlayerController.asset(
        widget.asset,
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
      );
      _c = c;
      await c.initialize();
      await c.setVolume(0); // sem áudio
      await c.setLooping(true);
      if (!mounted) return;
      setState(() {});
      await c.play();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  void _toggle() {
    final c = _c;
    if (c == null || !c.value.isInitialized) return;
    setState(() => c.value.isPlaying ? c.pause() : c.play());
  }

  @override
  Widget build(BuildContext context) {
    final c = _c;
    final ready = !_failed && c != null && c.value.isInitialized;
    return Semantics(
      label: widget.caption ?? 'Vídeo sem som',
      button: ready,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: AspectRatio(
          aspectRatio: ready ? c.value.aspectRatio : widget.aspectRatio,
          child: GestureDetector(
            onTap: _toggle,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (ready)
                  VideoPlayer(c)
                else if (widget.poster != null)
                  Image.asset(widget.poster!, fit: BoxFit.cover)
                else
                  const ColoredBox(color: Color(0xFF0B2E1A)),
                if (!ready && !_failed)
                  const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                if (ready)
                  ValueListenableBuilder<VideoPlayerValue>(
                    valueListenable: c,
                    builder: (context, v, _) => AnimatedOpacity(
                      opacity: v.isPlaying ? 0 : 1,
                      duration: const Duration(milliseconds: 200),
                      child: const Center(
                        child: CircleAvatar(
                          radius: 30,
                          backgroundColor: Color(0x99000000),
                          child: Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 40,
                          ),
                        ),
                      ),
                    ),
                  ),
                // selo "sem som" e legenda
                Positioned(
                  left: 10,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.volume_off_rounded,
                          size: 15,
                          color: Colors.white,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Sem som',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (widget.caption != null)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(12, 24, 12, 10),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.transparent, Color(0xCC000000)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      child: Text(
                        widget.caption!,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
