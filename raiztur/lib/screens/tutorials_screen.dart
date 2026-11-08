import 'package:flutter/material.dart';

import '../models/tutorial_video.dart';
import '../navigation/flow_controller.dart';
import '../theme/raiztur_theme.dart';
import '../widgets/flow_ui.dart';
import '../widgets/video_player_dialog.dart';

/// Aba EduTur: os vídeos aparecem direto, com busca e filtro por tema
/// na mesma tela (sem um passo de escolher o tema antes).
class TutorialsScreen extends StatefulWidget {
  const TutorialsScreen({super.key});

  @override
  State<TutorialsScreen> createState() => _TutorialsScreenState();
}

class _TutorialsScreenState extends State<TutorialsScreen> {
  String _category = 'Todos';
  String _query = '';
  final _searchCtrl = TextEditingController();

  static const _categories = [
    ('Todos', Icons.video_library_outlined),
    ('Reformas & Obras', Icons.handyman_outlined),
    ('Marketing Digital & Fotos', Icons.photo_camera_outlined),
    ('Gastronomia Rural', Icons.restaurant_outlined),
    ('Atrair Turistas', Icons.hiking_outlined),
    ('Gestão Financeira', Icons.savings_outlined),
  ];

  bool _matchesCategory(TutorialVideo v, String c) =>
      c == 'Todos' ||
      v.category.toLowerCase().contains(c.toLowerCase()) ||
      (c == 'Reformas & Obras' && v.category.contains('Reformas')) ||
      (c == 'Marketing Digital & Fotos' && v.category.contains('Marketing')) ||
      (c == 'Gastronomia Rural' && v.category.contains('Gastronomia'));

  bool _matchesQuery(TutorialVideo v) {
    final q = _query.trim().toLowerCase();
    return q.isEmpty || v.title.toLowerCase().contains(q) || v.description.toLowerCase().contains(q) || v.channelName.toLowerCase().contains(q);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _clearFilters() => setState(() {
        _category = 'Todos';
        _query = '';
        _searchCtrl.clear();
      });

  @override
  Widget build(BuildContext context) {
    final videos = mockTutorialVideos.where((v) => _matchesCategory(v, _category) && _matchesQuery(v)).toList();
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: FlowStepView(
          activity: 'APRENDER',
          title: 'Aulas para o seu negócio',
          subtitle: 'Toque numa aula para assistir.',
          onBack: () => FlowNav.exit(context),
          children: [
            TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              style: const TextStyle(fontSize: 16.5),
              decoration: InputDecoration(
                hintText: 'Procurar: Instagram, café, reforma',
                prefixIcon: const Icon(Icons.search_rounded, size: 24),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Limpar busca',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => setState(() {
                          _query = '';
                          _searchCtrl.clear();
                        }),
                      ),
                filled: true,
                fillColor: const Color(0xFFF6F9F7),
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: RaizTurTheme.borderMedium)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: RaizTurTheme.borderMedium)),
              ),
            ),
            const SizedBox(height: 12),
            // Temas como filtro, na própria tela
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final (name, icon) in _categories)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _chip(name, icon),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (videos.isEmpty)
              StatusView(
                inline: true,
                icon: Icons.video_library_outlined,
                color: RaizTurTheme.textMuted,
                title: 'Nenhuma aula encontrada',
                actions: [PrimaryButton(label: 'Ver todas as aulas', onPressed: _clearFilters)],
              )
            else
              ...videos.map(_videoCard),
          ],
        ),
      ),
    );
  }

  Widget _chip(String name, IconData icon) {
    final selected = name == _category;
    return ChoiceChip(
      selected: selected,
      showCheckmark: false,
      avatar: Icon(icon, size: 18, color: selected ? Colors.white : RaizTurTheme.forestGreen),
      label: Text(name),
      labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: selected ? Colors.white : RaizTurTheme.darkForest),
      selectedColor: RaizTurTheme.forestGreen,
      backgroundColor: Colors.white,
      side: BorderSide(color: selected ? RaizTurTheme.forestGreen : RaizTurTheme.borderMedium),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      onSelected: (_) => setState(() => _category = name),
    );
  }

  Widget _videoCard(TutorialVideo video) {
    // Mesmas fotos usadas antes nos cards de aula
    final imageUrl = video.id == 'vid_1'
        ? 'https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=700&q=80'
        : 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=700&q=80';
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFDFE8E0), width: 1.1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => VideoPlayerDialog.show(context, video),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 135,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(imageUrl, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(color: video.thumbnailGradientStart)),
                      Center(
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                          child: const Icon(Icons.play_arrow_rounded, color: RaizTurTheme.forestGreen, size: 30),
                        ),
                      ),
                      Positioned(
                        right: 8,
                        bottom: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.72), borderRadius: BorderRadius.circular(6)),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            const Icon(Icons.schedule_rounded, color: Colors.white, size: 13),
                            const SizedBox(width: 4),
                            Text(video.duration, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                          ]),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 11),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(video.title, style: FlowText.cardTitle, maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 3),
                      Text('${video.channelName} • ${video.views}', style: FlowText.cardText),
                      const SizedBox(height: 7),
                      const Row(children: [
                        Icon(Icons.play_circle_outline_rounded, color: RaizTurTheme.forestGreen, size: 18),
                        SizedBox(width: 5),
                        Text('Assistir aula', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: RaizTurTheme.forestGreen)),
                      ]),
                    ],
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
