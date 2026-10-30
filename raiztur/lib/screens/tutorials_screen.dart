import 'package:flutter/material.dart';
import '../models/tutorial_video.dart';
import '../theme/raiztur_theme.dart';
import '../widgets/video_card_item.dart';
import '../widgets/video_player_dialog.dart';

class TutorialsScreen extends StatefulWidget {
  const TutorialsScreen({super.key});

  @override
  State<TutorialsScreen> createState() => _TutorialsScreenState();
}

class _TutorialsScreenState extends State<TutorialsScreen> {
  String _selectedCategory = 'Todos';
  String _searchQuery = '';
  bool _isSearchOpen = false;
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = [
    'Todos',
    'Reformas & Obras',
    'Marketing Digital',
    'Gastronomia',
    'Atrair Turistas',
    'Gestão Financeira',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<TutorialVideo> get _filteredVideos {
    return mockTutorialVideos.where((v) {
      final matchesCategory = _selectedCategory == 'Todos' || v.category == _selectedCategory;
      final matchesQuery = _searchQuery.isEmpty ||
          v.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          v.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          v.channelName.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RaizTurTheme.darkForest,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header Curvo com grafismos geométricos
            RaizTurTheme.buildCurvedHeader(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        RaizTurTheme.buildLogo(size: 24, isLight: true),
                        Row(
                          children: [
                            IconButton(
                              icon: Icon(_isSearchOpen ? Icons.close : Icons.search, color: Colors.white, size: 22),
                              onPressed: () {
                                setState(() {
                                  _isSearchOpen = !_isSearchOpen;
                                  if (!_isSearchOpen) {
                                    _searchController.clear();
                                    _searchQuery = '';
                                  }
                                });
                              },
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'EduTur',
                                style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    if (_isSearchOpen) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: TextField(
                          controller: _searchController,
                          autofocus: true,
                          style: const TextStyle(fontSize: 13, color: RaizTurTheme.textDark),
                          decoration: const InputDecoration(
                            hintText: 'Buscar aulas e dicas de reforma...',
                            border: InputBorder.none,
                            hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                          ),
                          onChanged: (val) => setState(() => _searchQuery = val),
                        ),
                      ),
                    ] else ...[
                      const SizedBox(height: 14),
                      const Text(
                        'EduTur Tutoriais',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Aulas práticas em vídeo para reformar, decorar e atrair turistas.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Conteúdo principal em folha branca com curvas pronunciadas (30px)
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    children: [
                      // Pílulas de Categoria (Scroll horizontal)
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _categories.map((category) {
                            final isSelected = _selectedCategory == category;
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: Text(category),
                                selected: isSelected,
                                selectedColor: RaizTurTheme.mintLight,
                                backgroundColor: const Color(0xFFF8FAFC),
                                showCheckmark: false,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  side: BorderSide(
                                    color: isSelected ? RaizTurTheme.forestGreen : RaizTurTheme.borderLight,
                                    width: isSelected ? 1.4 : 1,
                                  ),
                                ),
                                labelStyle: TextStyle(
                                  color: isSelected ? RaizTurTheme.forestGreen : const Color(0xFF475569),
                                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                                  fontSize: 12,
                                ),
                                onSelected: (_) => setState(() => _selectedCategory = category),
                              ),
                            );
                          }).toList(),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Título de Seção Estilo Referência
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'MASTERCLASSES TURÍSTICAS',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: RaizTurTheme.darkForest,
                              letterSpacing: 0.4,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: RaizTurTheme.mintLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${_filteredVideos.length} Aulas ★',
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: RaizTurTheme.forestGreen,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Lista de Vídeos
                      if (_filteredVideos.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 40),
                          child: Center(
                            child: Column(
                              children: [
                                const Icon(Icons.video_library_outlined, size: 40, color: Color(0xFF94A3B8)),
                                const SizedBox(height: 8),
                                Text(
                                  'Nenhum vídeo para "$_searchQuery"',
                                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ..._filteredVideos.map((video) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: VideoCardItem(
                              video: video,
                              onTap: () => VideoPlayerDialog.show(context, video),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
