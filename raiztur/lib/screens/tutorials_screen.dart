import 'package:flutter/material.dart';
import '../models/tutorial_video.dart';
import '../theme/raiztur_theme.dart';
import '../widgets/auth_modal.dart';
import '../widgets/video_player_dialog.dart';

class TutorialsScreen extends StatefulWidget {
  const TutorialsScreen({super.key});

  @override
  State<TutorialsScreen> createState() => _TutorialsScreenState();
}

class _TutorialsScreenState extends State<TutorialsScreen> {
  String _selectedCategory = 'Todos';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = [
    'Todos',
    'Reformas & Obras',
    'Marketing Digital & Fotos',
    'Gastronomia Rural',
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
      final matchesCategory = _selectedCategory == 'Todos' ||
          v.category.toLowerCase().contains(_selectedCategory.toLowerCase()) ||
          (_selectedCategory == 'Reformas & Obras' && v.category.contains('Reformas')) ||
          (_selectedCategory == 'Marketing Digital & Fotos' && v.category.contains('Marketing'));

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
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Header Minimalista Branco idêntico à imagem de referência
            RaizTurTheme.buildStandardHeader(
              context,
              onProfileTap: () => AuthModal.show(context),
            ),

            // 2. Conteúdo com Scroll
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  const SizedBox(height: 6),

                  // Tag EDUTUR
                  const Text(
                    'EDUTUR',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1B6A3C),
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Título Principal
                  const Text(
                    'Conhecimento para fazer seu\nnegócio florescer',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF133625),
                      letterSpacing: -0.5,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Subtítulo
                  const Text(
                    'Aulas práticas e gratuitas, criadas por quem entende do turismo rural.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF6B7E74),
                      height: 1.3,
                    ),
                  ),

                  const SizedBox(height: 18),

                  // 3. Card Destaque Hero: "CONTINUE APRENDENDO" com paisagem verde rural
                  _buildHeroContinueLearningCard(),

                  const SizedBox(height: 24),

                  // 4. Seção "Explore as aulas" + Campo de Busca Clean
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Explore as\naulas',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF133625),
                                letterSpacing: -0.4,
                                height: 1.1,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Conteúdo novo\ntoda semana',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF718078),
                                height: 1.25,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Input de Busca em Pill Arredondado
                      Expanded(
                        flex: 2,
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFDFE8E0), width: 1.2),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.search_rounded, size: 20, color: Color(0xFF718078)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _searchController,
                                  style: const TextStyle(fontSize: 13, color: Color(0xFF133625)),
                                  decoration: const InputDecoration(
                                    hintText: 'Buscar aula',
                                    border: InputBorder.none,
                                    isDense: true,
                                    hintStyle: TextStyle(color: Color(0xFF9EABA3), fontSize: 13),
                                  ),
                                  onChanged: (val) => setState(() => _searchQuery = val),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // 5. Categorias em Pílulas (Pill verde ativa com "Todos")
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _categories.map((category) {
                        final isSelected = _selectedCategory == category;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InkWell(
                            onTap: () => setState(() => _selectedCategory = category),
                            borderRadius: BorderRadius.circular(22),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFF105B2C) : Colors.white,
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: isSelected ? const Color(0xFF105B2C) : const Color(0xFFDFE8E0),
                                  width: 1.2,
                                ),
                              ),
                              child: Text(
                                category,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                  color: isSelected ? Colors.white : const Color(0xFF4A5C52),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // 6. Lista de Cards de Aulas Estilo Foto Autêntica
                  if (_filteredVideos.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text('Nenhuma aula encontrada para esta busca.', style: TextStyle(color: Color(0xFF718078))),
                      ),
                    )
                  else
                    ..._filteredVideos.map((video) => _buildCleanVideoCard(video)),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Card Hero "CONTINUE APRENDENDO" com foto da colina e botão amarelo
  Widget _buildHeroContinueLearningCard() {
    return Container(
      height: 225,
      decoration: BoxDecoration(
        color: const Color(0xFF123524),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF123524).withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Imagem de paisagem rural autêntica na metade direita
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: 210,
              child: Image.network(
                'https://images.unsplash.com/photo-1500382017468-9049fed747ef?auto=format&fit=crop&w=700&q=80',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(color: const Color(0xFF1B6A3C)),
              ),
            ),

            // Gradiente verde escuro para fundir o texto com a foto
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF123524),
                      Color(0xFF123524),
                      Colors.transparent,
                    ],
                    stops: [0.0, 0.52, 1.0],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
              ),
            ),

            // Botão Play Flutuante Translúcido sobre a foto
            Positioned(
              right: 28,
              top: 65,
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.35),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.7), width: 1.5),
                ),
                child: const Center(
                  child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: 30),
                ),
              ),
            ),

            // Conteúdo textual
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tag Dourada
                  const Text(
                    'CONTINUE APRENDENDO',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFFFB511),
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Título da aula atual
                  const SizedBox(
                    width: 210,
                    child: Text(
                      'Gestão de reservas\nsem complicação',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: -0.3,
                        height: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Módulo
                  const Text(
                    'Módulo 3 de 5 • Organizando a rotina',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFFCBDACD),
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const Spacer(),

                  // Barra de Progresso Dourada
                  SizedBox(
                    width: 140,
                    height: 4,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: const LinearProgressIndicator(
                        value: 0.60,
                        backgroundColor: Color(0xFF234B36),
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFFB511)),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Botão Amarelo "Continuar aula"
                  InkWell(
                    onTap: () {
                      if (mockTutorialVideos.isNotEmpty) {
                        VideoPlayerDialog.show(context, mockTutorialVideos.first);
                      }
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFB511),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.play_circle_outline_rounded, size: 16, color: Color(0xFF133625)),
                          SizedBox(width: 6),
                          Text(
                            'Continuar aula',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF133625),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Card de Aula com Fotografia Rústica Autêntica, Badge Amarelo e Ícone Central
  Widget _buildCleanVideoCard(TutorialVideo video) {
    // Escolhe foto de arquitetura rústica, chalé ou quarto biofílico
    final imageUrl = video.id == 'vid_1'
        ? 'https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=700&q=80'
        : 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=700&q=80';

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFDFE8E0), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner com Foto Real + Tag "MAIS ASSISTIDA" + Botão Play Circular
          GestureDetector(
            onTap: () => VideoPlayerDialog.show(context, video),
            child: Container(
              height: 175,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(21)),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(21)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: video.thumbnailGradientStart,
                      ),
                    ),

                    // Gradiente suave
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withValues(alpha: 0.3),
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.5),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),

                    // Tag Superior Esquerda: "MAIS ASSISTIDA" ou Categoria
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFB511),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          video.id == 'vid_1' ? 'MAIS ASSISTIDA' : video.category.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF133625),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),

                    // Duração no canto inferior direito
                    Positioned(
                      bottom: 10,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          video.duration,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),

                    // Botão Play Circular Branco no Centro
                    Center(
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          shape: BoxShape.circle,
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.play_arrow_rounded,
                            color: Color(0xFF105B2C),
                            size: 30,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Informações da Aula
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  video.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF133625),
                    letterSpacing: -0.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  video.description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF718078),
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${video.channelName} • ${video.views}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF105B2C),
                      ),
                    ),
                    Text(
                      video.publishedAgo,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF9EABA3),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
