import 'package:flutter/material.dart';

import '../models/tutorial_video.dart';
import '../navigation/flow_controller.dart';
import '../theme/raiztur_theme.dart';
import '../widgets/flow_ui.dart';
import '../widgets/video_player_dialog.dart';

/// Aba EduTur: o que você quer aprender? → aulas do tema → assistir.
class TutorialsScreen extends StatefulWidget {
  const TutorialsScreen({super.key});

  @override
  State<TutorialsScreen> createState() => _TutorialsScreenState();
}

enum _View { home, list, search }

class _TutorialsScreenState extends State<TutorialsScreen> {
  _View _view = _View.home;
  bool _forward = true;
  String _category = 'Todos';
  String _query = '';
  final _searchCtrl = TextEditingController();

  static const _categories = [
    ('Reformas & Obras', 'Melhorar quartos e espaços', Icons.handyman_outlined),
    ('Marketing Digital & Fotos', 'Instagram, fotos e divulgação', Icons.photo_camera_outlined),
    ('Gastronomia Rural', 'Café colonial e pratos da roça', Icons.restaurant_outlined),
    ('Atrair Turistas', 'Trilhas, passeios e atrações', Icons.hiking_outlined),
    ('Gestão Financeira', 'Organizar o dinheiro e as parcelas', Icons.savings_outlined),
  ];

  // Mesma regra de filtro da tela anterior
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

  void _go(_View v, {bool forward = true}) => setState(() {
        _forward = forward;
        _view = v;
      });

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    FlowNav.onBack(context, () {
      if (_view == _View.home) return false;
      _go(_View.home, forward: false);
      return true;
    });
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(bottom: false, child: FlowSwitcher(stepKey: '$_view$_category', forward: _forward, child: _build())),
    );
  }

  Widget _build() {
    switch (_view) {
      case _View.home:
        return _buildHome();
      case _View.list:
        final videos = mockTutorialVideos.where((v) => _matchesCategory(v, _category)).toList();
        return FlowStepView(
          activity: 'EDUTUR',
          title: _category == 'Todos' ? 'Todas as aulas' : _category,
          subtitle: 'Toque numa aula para assistir.',
          answers: [FlowAnswer('Tema', _category == 'Todos' ? 'Todos' : _category, onEdit: () => _go(_View.home, forward: false))],
          onBack: () => _go(_View.home, forward: false),
          children: videos.isEmpty
              ? [
                  StatusView(
                    inline: true,
                    icon: Icons.video_library_outlined,
                    color: RaizTurTheme.textMuted,
                    title: 'Ainda não tem aulas deste tema',
                    actions: [PrimaryButton(label: 'Ver todas as aulas', onPressed: () => setState(() => _category = 'Todos'))],
                  ),
                ]
              : videos.map(_videoCard).toList(),
        );
      case _View.search:
        final results = mockTutorialVideos.where(_matchesQuery).toList();
        return FlowStepView(
          activity: 'EDUTUR',
          title: 'Procurar uma aula',
          onBack: () => _go(_View.home, forward: false),
          children: [
            TextField(
              controller: _searchCtrl,
              autofocus: true,
              onChanged: (v) => setState(() => _query = v),
              style: const TextStyle(fontSize: 17),
              decoration: InputDecoration(
                hintText: 'Ex.: Instagram, café, reforma',
                prefixIcon: const Icon(Icons.search_rounded, size: 26),
                filled: true,
                fillColor: const Color(0xFFF6F9F7),
                contentPadding: const EdgeInsets.symmetric(vertical: 18),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: RaizTurTheme.borderMedium)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: RaizTurTheme.borderMedium)),
              ),
            ),
            const SizedBox(height: 16),
            if (_query.trim().isEmpty)
              const HelpTip('Digite uma palavra para procurar.', icon: Icons.keyboard_outlined)
            else if (results.isEmpty)
              const HelpTip('Nenhuma aula encontrada para esta busca. Tente outra palavra.', icon: Icons.search_off_rounded)
            else
              ...results.map(_videoCard),
          ],
        );
    }
  }

  Widget _buildHome() {
    return FlowStepView(
      activity: 'APRENDER',
      title: 'Aulas para o seu negócio',
      subtitle: 'O que você quer aprender?',
      onBack: () => FlowNav.exit(context),
      children: [
              if (mockTutorialVideos.isNotEmpty)
                ChoiceCard(
                  icon: Icons.play_circle_outline_rounded,
                  title: 'Continuar de onde parei',
                  description: 'Gestão de reservas sem complicação • Módulo 3 de 5',
                  badge: '60%',
                  onTap: () => VideoPlayerDialog.show(context, mockTutorialVideos.first),
                ),
              ..._categories.map((c) {
                final n = mockTutorialVideos.where((v) => _matchesCategory(v, c.$1)).length;
                return ChoiceCard(
                  icon: c.$3,
                  title: c.$1,
                  description: c.$2,
                  badge: n == 1 ? '1 aula' : '$n aulas',
                  state: n == 0 ? ChoiceState.disabled : ChoiceState.normal,
                  onTap: () {
                    setState(() => _category = c.$1);
                    _go(_View.list);
                  },
                );
              }),
              ChoiceCard(
                icon: Icons.video_library_outlined,
                title: 'Ver todas as aulas',
                badge: '${mockTutorialVideos.length} aulas',
                onTap: () {
                  setState(() => _category = 'Todos');
                  _go(_View.list);
                },
              ),
              ChoiceCard(icon: Icons.search_rounded, title: 'Procurar uma aula', description: 'Digite um assunto', onTap: () => _go(_View.search)),
      ],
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
