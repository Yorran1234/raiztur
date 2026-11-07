import 'package:flutter/material.dart';

import '../models/tutorial_video.dart';
import '../theme/raiztur_theme.dart';
import '../widgets/auth_modal.dart';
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
    return PopScope(
      canPop: _view == _View.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(_View.home, forward: false);
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(child: FlowSwitcher(stepKey: '$_view$_category', forward: _forward, child: _build())),
      ),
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
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        AppHomeHeader(onAccount: () => AuthModal.show(context)),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Aulas para o seu negócio', style: FlowText.title),
              const SizedBox(height: 6),
              const Text('O que você quer aprender?', style: FlowText.subtitle),
              const SizedBox(height: 18),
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
          ),
        ),
      ],
    );
  }

  Widget _videoCard(TutorialVideo video) {
    // Mesmas fotos usadas antes nos cards de aula
    final imageUrl = video.id == 'vid_1'
        ? 'https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=700&q=80'
        : 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=700&q=80';
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: RaizTurTheme.borderMedium, width: 1.2)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => VideoPlayerDialog.show(context, video),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 160,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(imageUrl, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(color: video.thumbnailGradientStart)),
                    Center(
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: const Icon(Icons.play_arrow_rounded, color: RaizTurTheme.forestGreen, size: 38),
                      ),
                    ),
                    Positioned(
                      right: 10,
                      bottom: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.72), borderRadius: BorderRadius.circular(8)),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.schedule_rounded, color: Colors.white, size: 16),
                          const SizedBox(width: 4),
                          Text(video.duration, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
                        ]),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(video.title, style: FlowText.cardTitle, maxLines: 3, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text('${video.channelName} • ${video.views}', style: FlowText.cardText),
                    const SizedBox(height: 10),
                    const Row(children: [
                      Icon(Icons.play_circle_outline_rounded, color: RaizTurTheme.forestGreen, size: 22),
                      SizedBox(width: 6),
                      Text('Assistir aula', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: RaizTurTheme.forestGreen)),
                    ]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
