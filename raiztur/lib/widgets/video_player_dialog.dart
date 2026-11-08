import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../models/journey.dart';
import '../models/tutorial_video.dart';
import '../theme/raiztur_theme.dart';

/// Aula do EduTur: toca o vídeo do YouTube dentro do app, com o que é a aula
/// e um checklist para aplicar na propriedade.
class VideoPlayerDialog extends StatefulWidget {
  final TutorialVideo video;

  const VideoPlayerDialog({super.key, required this.video});

  static void show(BuildContext context, TutorialVideo video) {
    // assistir a uma aula conclui a etapa "Aprender" da trilha
    JourneyStore.complete('aprender');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => VideoPlayerDialog(video: video),
    );
  }

  @override
  State<VideoPlayerDialog> createState() => _VideoPlayerDialogState();
}

class _VideoPlayerDialogState extends State<VideoPlayerDialog> {
  late final YoutubePlayerController _player;
  late final List<bool> _done;

  @override
  void initState() {
    super.initState();
    _done = List.filled(widget.video.actionPlan.length, false);
    _player = YoutubePlayerController.fromVideoId(
      videoId: widget.video.youtubeId,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showFullscreenButton: true,
        strictRelatedVideos: true, // sugestões só do mesmo canal
        playsInline: true,
      ),
    );
  }

  @override
  void dispose() {
    _player.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final video = widget.video;
    final doneCount = _done.where((d) => d).length;

    return Container(
      height: MediaQuery.sizeOf(context).height * 0.92,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // alça + fechar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 4),
            child: Row(
              children: [
                const Spacer(),
                Container(width: 40, height: 4, decoration: BoxDecoration(color: const Color(0xFFCBD5E1), borderRadius: BorderRadius.circular(10))),
                const Spacer(),
                IconButton(
                  tooltip: 'Fechar',
                  icon: const Icon(Icons.close_rounded, color: RaizTurTheme.darkForest),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          // vídeo do YouTube
          ClipRRect(
            borderRadius: BorderRadius.circular(0),
            child: YoutubePlayer(controller: _player, aspectRatio: 16 / 9),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: RaizTurTheme.mintLight, borderRadius: BorderRadius.circular(10)),
                  child: Text(video.category.toUpperCase(),
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, letterSpacing: 0.4, color: RaizTurTheme.forestGreen)),
                ),
                const SizedBox(height: 10),
                Text(video.title, style: const TextStyle(fontSize: 19, height: 1.25, fontWeight: FontWeight.w900, color: RaizTurTheme.darkForest)),
                const SizedBox(height: 6),
                Row(children: [
                  const Icon(Icons.smart_display_rounded, size: 20, color: Color(0xFFE53935)),
                  const SizedBox(width: 6),
                  Expanded(child: Text('${video.channelName} • YouTube', style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: RaizTurTheme.textMuted))),
                ]),
                const SizedBox(height: 14),
                Text(video.description, style: const TextStyle(fontSize: 15.5, height: 1.45, color: RaizTurTheme.textDark)),
                const SizedBox(height: 22),
                Row(children: [
                  const Expanded(
                    child: Text('Para aplicar na sua propriedade', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900, color: RaizTurTheme.darkForest)),
                  ),
                  Text('$doneCount de ${_done.length}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: RaizTurTheme.forestGreen)),
                ]),
                const SizedBox(height: 8),
                ...List.generate(video.actionPlan.length, (i) {
                  return Material(
                    type: MaterialType.transparency,
                    child: CheckboxListTile(
                      value: _done[i],
                      onChanged: (v) => setState(() => _done[i] = v ?? false),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                      activeColor: RaizTurTheme.forestGreen,
                      title: Text(
                        video.actionPlan[i],
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.35,
                          color: _done[i] ? RaizTurTheme.textMuted : RaizTurTheme.textDark,
                          decoration: _done[i] ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
