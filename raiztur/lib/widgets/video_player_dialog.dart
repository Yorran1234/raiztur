import 'package:flutter/material.dart';
import '../models/journey.dart';
import '../models/tutorial_video.dart';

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
  bool _isPlaying = true;
  double _progress = 0.25;
  bool _isLiked = false;
  late final List<bool> _checklistDone;

  @override
  void initState() {
    super.initState();
    _checklistDone = List.filled(widget.video.actionPlan.length, false);
  }

  @override
  Widget build(BuildContext context) {
    final video = widget.video;
    final size = MediaQuery.of(context).size;

    return Container(
      height: size.height * 0.92,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 8, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

          // Simulated YouTube Video Player
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              color: Colors.black,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Video backdrop with subtle gradient
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          video.thumbnailGradientStart.withValues(alpha: 0.6),
                          video.thumbnailGradientEnd.withValues(alpha: 0.8),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        video.visualIcon,
                        size: 80,
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                  ),

                  // Play/Pause central button
                  IconButton(
                    iconSize: 56,
                    icon: Icon(
                      _isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                    onPressed: () {
                      setState(() {
                        _isPlaying = !_isPlaying;
                      });
                    },
                  ),

                  // Bottom video controls (Scrubber & Duration)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 3,
                            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                            overlayShape: const RoundSliderOverlayShape(overlayRadius: 10),
                            activeTrackColor: Colors.red,
                            inactiveTrackColor: Colors.white30,
                            thumbColor: Colors.red,
                          ),
                          child: Slider(
                            value: _progress,
                            onChanged: (val) {
                              setState(() {
                                _progress = val;
                              });
                            },
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '04:30 / ${video.duration}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    icon: const Icon(Icons.hd, color: Colors.white, size: 18),
                                    onPressed: () {},
                                  ),
                                  const SizedBox(width: 12),
                                  IconButton(
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    icon: const Icon(Icons.fullscreen, color: Colors.white, size: 20),
                                    onPressed: () {},
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Scrollable Video Details & Franchisee Checklist
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              children: [
                // Video Title
                Text(
                  video.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 6),

                // Views & Date
                Text(
                  '${video.views} • ${video.publishedAgo} • #${video.category.replaceAll(' ', '')}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),

                const SizedBox(height: 14),

                // Quick Action Bar (Like, Share, Download, Save)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      // Like button
                      _ActionButton(
                        icon: _isLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
                        label: _isLiked ? 'Curtido' : video.likesCount,
                        color: _isLiked ? const Color(0xFFE6007E) : const Color(0xFF334155),
                        onTap: () {
                          setState(() {
                            _isLiked = !_isLiked;
                          });
                        },
                      ),
                      const SizedBox(width: 8),
                      _ActionButton(
                        icon: Icons.share_outlined,
                        label: 'Compartilhar',
                        onTap: () {},
                      ),
                      const SizedBox(width: 8),
                      _ActionButton(
                        icon: Icons.download_outlined,
                        label: 'Baixar Aula',
                        onTap: () {},
                      ),
                      const SizedBox(width: 8),
                      _ActionButton(
                        icon: Icons.bookmark_border_rounded,
                        label: 'Salvar',
                        onTap: () {},
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),
                const Divider(color: Color(0xFFF1F5F9)),

                // Channel Info Bar
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: video.thumbnailGradientStart,
                      child: Text(
                        video.channelAvatar,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                video.channelName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              if (video.isVerified) ...[
                                const SizedBox(width: 4),
                                const Icon(Icons.check_circle, size: 14, color: Colors.blue),
                              ],
                            ],
                          ),
                          Text(
                            video.mentorRole,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F172A),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      ),
                      child: const Text('Inscrito', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Description Box
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    video.description,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF334155), height: 1.4),
                  ),
                ),

                const SizedBox(height: 20),

                // SPECIAL SECTION FOR HACKATHON: "Como aplicar na sua propriedade"
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDF2F8),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFFBCFE8)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.checklist_rounded, color: Color(0xFFE6007E), size: 22),
                          SizedBox(width: 8),
                          Text(
                            'Plano de Ação para o Franqueado',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF9D174D),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Marque as melhorias implementadas na sua propriedade usando o crédito:',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF831843),
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...List.generate(video.actionPlan.length, (index) {
                        return CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(
                            video.actionPlan[index],
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: _checklistDone[index] ? FontWeight.w700 : FontWeight.w500,
                              decoration: _checklistDone[index] ? TextDecoration.lineThrough : null,
                              color: _checklistDone[index] ? const Color(0xFF9D174D) : const Color(0xFF1E293B),
                            ),
                          ),
                          value: _checklistDone[index],
                          activeColor: const Color(0xFFE6007E),
                          onChanged: (val) {
                            setState(() {
                              _checklistDone[index] = val ?? false;
                            });
                          },
                        );
                      }),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Franchisee Community Comments
                const Text(
                  'Comentários da Comunidade de Franqueados',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 10),

                _CommentItem(
                  author: 'Carlos Mendonça (Pousada Vila das Águas)',
                  comment: 'Peguei R\$ 250 mil no FUNGETUR pela Caixa e apliquei a dica dos banheiros e iluminação quente. Minha taxa de ocupação subiu de 40% para 92%!',
                  time: 'há 1 dia',
                ),
                _CommentItem(
                  author: 'Ana Paula (Chalés Serra Bonita)',
                  comment: 'Essa aula de marketing no Instagram para cidades vizinhas mudou nosso jogo. Recebemos muitos casais da capital no final de semana.',
                  time: 'há 3 dias',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    this.color = const Color(0xFF334155),
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommentItem extends StatelessWidget {
  final String author;
  final String comment;
  final String time;

  const _CommentItem({
    required this.author,
    required this.comment,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: const Color(0xFFE2E8F0),
            child: Text(
              author.isNotEmpty ? author[0] : 'U',
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        author,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      time,
                      style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  comment,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF334155), height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
