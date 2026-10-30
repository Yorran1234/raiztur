import 'dart:async';
import 'package:flutter/material.dart';
import '../models/credit_offer.dart';
import '../theme/raiztur_theme.dart';
import '../widgets/simulation_bottom_sheet.dart';

enum RenovationFlowStep {
  questionnaire,
  filming,
  analyzing,
  projectResult,
}

class AiRenovationPlannerScreen extends StatefulWidget {
  const AiRenovationPlannerScreen({super.key});

  @override
  State<AiRenovationPlannerScreen> createState() => _AiRenovationPlannerScreenState();
}

class _AiRenovationPlannerScreenState extends State<AiRenovationPlannerScreen> {
  RenovationFlowStep _currentStep = RenovationFlowStep.questionnaire;

  // Chat conversacional com IA
  bool _hasStartedChat = false;
  String _selectedEnvironment = '';
  String _selectedStyle = '';
  double _budgetRange = 75000;
  bool _budgetConfirmed = false;
  final ScrollController _chatScrollController = ScrollController();

  // Filmagem simulada
  int _recordingSeconds = 0;
  Timer? _recordingTimer;
  final List<String> _detectedFeatures = [];

  // Análise IA
  double _analysisProgress = 0.0;
  String _analysisStatusText = 'Processando vídeo espacial 3D...';
  Timer? _analysisTimer;

  // Comparação Antes / Depois
  bool _showAfter = true;

  final List<Map<String, dynamic>> _environmentOptions = [
    {'title': 'Quarto', 'icon': Icons.bed_rounded},
    {'title': 'Chalé', 'icon': Icons.cottage_rounded},
    {'title': 'Deck & Lazer', 'icon': Icons.deck_rounded},
    {'title': 'Restaurante', 'icon': Icons.restaurant_rounded},
  ];

  final List<Map<String, dynamic>> _styleOptions = [
    {'title': 'Rústico', 'icon': Icons.park_rounded},
    {'title': 'Moderno', 'icon': Icons.apartment_rounded},
    {'title': 'Biofílico', 'icon': Icons.spa_rounded},
    {'title': 'Charme', 'icon': Icons.star_rounded},
  ];

  final List<double> _quickBudgets = [25000, 50000, 75000, 100000];

  @override
  void dispose() {
    _recordingTimer?.cancel();
    _analysisTimer?.cancel();
    _chatScrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chatScrollController.hasClients) {
        _chatScrollController.animateTo(
          _chatScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _startFilming() {
    setState(() {
      _currentStep = RenovationFlowStep.filming;
      _recordingSeconds = 0;
      _detectedFeatures.clear();
    });

    _recordingTimer?.cancel();
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _recordingSeconds++;
        if (_recordingSeconds == 2) {
          _detectedFeatures.add('📐 26.4 m² • Área útil');
        } else if (_recordingSeconds == 4) {
          _detectedFeatures.add('☀️ Iluminação Natural');
        } else if (_recordingSeconds == 6) {
          _detectedFeatures.add('🪵 Piso Amadeirado');
        } else if (_recordingSeconds == 8) {
          _detectedFeatures.add('⚡ Climatização Eco');
        }
      });
    });
  }

  void _finishFilmingAndAnalyze() {
    _recordingTimer?.cancel();
    setState(() {
      _currentStep = RenovationFlowStep.analyzing;
      _analysisProgress = 0.0;
      _analysisStatusText = 'Processando geometria 3D do ambiente...';
    });

    _analysisTimer?.cancel();
    _analysisTimer = Timer.periodic(const Duration(milliseconds: 300), (timer) {
      if (!mounted) return;
      setState(() {
        _analysisProgress += 0.12;
        if (_analysisProgress >= 0.3 && _analysisProgress < 0.6) {
          _analysisStatusText = 'Compatibilizando materiais sustentáveis...';
        } else if (_analysisProgress >= 0.6 && _analysisProgress < 0.85) {
          _analysisStatusText = 'Otimizando custos no teto de R\$ ${_budgetRange.toStringAsFixed(0)}...';
        } else if (_analysisProgress >= 0.85) {
          _analysisStatusText = 'Renderizando maquete 3D...';
        }

        if (_analysisProgress >= 1.0) {
          _analysisTimer?.cancel();
          _currentStep = RenovationFlowStep.projectResult;
        }
      });
    });
  }

  void _resetFlow() {
    setState(() {
      _currentStep = RenovationFlowStep.questionnaire;
      _hasStartedChat = false;
      _selectedEnvironment = '';
      _selectedStyle = '';
      _budgetConfirmed = false;
      _budgetRange = 75000;
      _recordingSeconds = 0;
      _detectedFeatures.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RaizTurTheme.darkForest,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header Curvo com grafismos geométricos vetoriais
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
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: RaizTurTheme.amberGold,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.auto_awesome, size: 12, color: Colors.black87),
                              SizedBox(width: 4),
                              Text(
                                'IA Arquiteto',
                                style: TextStyle(
                                  color: Colors.black87,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Reforma Inteligente com IA',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Filme seu espaço e receba um projeto 3D completo para valorizar sua pousada.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Conteúdo principal em folha branca com curvas pronunciadas (30px)
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: RaizTurTheme.background,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: _buildCurrentStepView(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentStepView() {
    switch (_currentStep) {
      case RenovationFlowStep.questionnaire:
        return _buildQuestionnaireView();
      case RenovationFlowStep.filming:
        return _buildFilmingView();
      case RenovationFlowStep.analyzing:
        return _buildAnalyzingView();
      case RenovationFlowStep.projectResult:
        return _buildProjectResultView();
    }
  }

  // 1. TELA DO QUESTIONÁRIO (Começar Projeto -> Conversa Dinâmica com IA)
  Widget _buildQuestionnaireView() {
    if (!_hasStartedChat) {
      return _buildIntroView();
    }
    return _buildChatView();
  }

  // Tela Inicial: Apresentação e Botão "Começar Projeto"
  Widget _buildIntroView() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: RaizTurTheme.borderLight),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: RaizTurTheme.mintLight,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFCDEBD6), width: 2),
                ),
                child: const Center(
                  child: Icon(Icons.architecture_rounded, color: RaizTurTheme.forestGreen, size: 32),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Arquiteto Inteligente IA',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: RaizTurTheme.darkForest,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Converse com nossa IA para planejar a reforma da sua pousada com maquete 3D e orçamento instantâneo.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: RaizTurTheme.textMuted, height: 1.4),
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  _buildStepTile(Icons.chat_bubble_outline_rounded, 'Chat IA', '3 Perguntas'),
                  const SizedBox(width: 8),
                  _buildStepTile(Icons.view_in_ar_rounded, 'Filmar 360°', 'Leitura AR'),
                  const SizedBox(width: 8),
                  _buildStepTile(Icons.cottage_rounded, 'Projeto 3D', 'Custos & ROI'),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        SizedBox(
          height: 48,
          child: ElevatedButton(
            onPressed: () {
              setState(() {
                _hasStartedChat = true;
              });
              _scrollToBottom();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: RaizTurTheme.forestGreen,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.auto_awesome, size: 18),
                SizedBox(width: 8),
                Text(
                  'Começar Projeto',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                ),
                SizedBox(width: 6),
                Icon(Icons.arrow_forward_rounded, size: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Tela de Chat Dinâmico Conversacional com a IA
  Widget _buildChatView() {
    return Column(
      children: [
        // Barra Superior do Chat
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: const BoxDecoration(
                          color: RaizTurTheme.mintLight,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.auto_awesome, color: RaizTurTheme.forestGreen, size: 16),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: const Color(0xFF22C55E),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 10),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'IA Arquiteto RaizTur',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: RaizTurTheme.darkForest),
                      ),
                      Text(
                        'Online agora • Consultoria Ativa',
                        style: TextStyle(fontSize: 10, color: Color(0xFF16A34A), fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ],
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _selectedEnvironment = '';
                    _selectedStyle = '';
                    _budgetConfirmed = false;
                  });
                },
                child: const Text('Reiniciar', style: TextStyle(fontSize: 11.5, color: RaizTurTheme.textMuted)),
              ),
            ],
          ),
        ),

        // Área de Conversa e Mensagens Dinâmicas
        Expanded(
          child: ListView(
            controller: _chatScrollController,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              // Mensagem 1 (IA): Pergunta sobre o Ambiente
              _buildAiMessage(
                'Olá! Sou seu Arquiteto Virtual RaizTur. Vou ajudar você a planejar a reforma ideal para valorizar sua pousada.\n\nPara começarmos: **qual ambiente você quer reformar?**',
              ),
              const SizedBox(height: 12),

              if (_selectedEnvironment.isEmpty) ...[
                _buildEnvironmentGrid(),
                const SizedBox(height: 12),
              ] else ...[
                _buildUserMessage(_selectedEnvironment),
                const SizedBox(height: 14),

                // Mensagem 2 (IA): Pergunta sobre o Estilo
                _buildAiMessage(
                  'Excelente escolha! Ambientes de **$_selectedEnvironment** são os que mais agregam valor à diária.\n\nAgora me conte: **qual estilo de arquitetura combina mais com sua pousada?**',
                ),
                const SizedBox(height: 12),

                if (_selectedStyle.isEmpty) ...[
                  _buildStyleRow(),
                  const SizedBox(height: 12),
                ] else ...[
                  _buildUserMessage(_selectedStyle),
                  const SizedBox(height: 14),

                  // Mensagem 3 (IA): Pergunta sobre o Orçamento
                  _buildAiMessage(
                    'Perfeito! O estilo **$_selectedStyle** é uma das maiores tendências no ecoturismo.\n\nPor fim: **qual o orçamento previsto para essa intervenção?**',
                  ),
                  const SizedBox(height: 12),

                  if (!_budgetConfirmed) ...[
                    _buildBudgetSelector(),
                    const SizedBox(height: 12),
                  ] else ...[
                    _buildUserMessage('R\$ ${_budgetRange.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')} ★'),
                    const SizedBox(height: 14),

                    // Mensagem 4 (IA): Resumo e Convite para Filmar em 360°
                    _buildAiMessage(
                      'Sensacional! Diretrizes definidas com sucesso:\n• Ambiente: $_selectedEnvironment\n• Estilo: $_selectedStyle\n• Teto: R\$ ${_budgetRange.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')},00\n\nAgora vamos escanear o ambiente com a câmera em 360° para captar iluminação, ângulos e sugerir os materiais ideais!',
                    ),
                    const SizedBox(height: 16),

                    // Botão para avançar para a filmagem
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFCDEBD6)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: const [
                              Icon(Icons.videocam_rounded, color: RaizTurTheme.forestGreen, size: 20),
                              SizedBox(width: 8),
                              Text(
                                'Pronto para o Scanner 3D',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: RaizTurTheme.darkForest,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: ElevatedButton(
                              onPressed: _startFilming,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: RaizTurTheme.forestGreen,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.videocam_rounded, size: 18),
                                  SizedBox(width: 8),
                                  Text(
                                    'Avançar para Filmar o Ambiente',
                                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                                  ),
                                  SizedBox(width: 6),
                                  Icon(Icons.arrow_forward_rounded, size: 16),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAiMessage(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: const BoxDecoration(
            color: RaizTurTheme.mintLight,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.auto_awesome, color: RaizTurTheme.forestGreen, size: 16),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(16),
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
              border: Border.all(color: RaizTurTheme.borderLight),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12.5,
                color: RaizTurTheme.textDark,
                height: 1.4,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUserMessage(String text) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          constraints: const BoxConstraints(maxWidth: 260),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(
            color: RaizTurTheme.forestGreen,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16),
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(16),
            ),
          ),
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEnvironmentGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 1.6,
      children: _environmentOptions.map((opt) {
        return InkWell(
          onTap: () {
            setState(() {
              _selectedEnvironment = opt['title'] as String;
            });
            _scrollToBottom();
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: RaizTurTheme.borderLight),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(opt['icon'] as IconData, color: RaizTurTheme.forestGreen, size: 18),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    opt['title'] as String,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: RaizTurTheme.textDark),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStyleRow() {
    return Row(
      children: _styleOptions.map((st) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2.5),
            child: InkWell(
              onTap: () {
                setState(() {
                  _selectedStyle = st['title'] as String;
                });
                _scrollToBottom();
              },
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: RaizTurTheme.borderLight),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(st['icon'] as IconData, size: 20, color: RaizTurTheme.forestGreen),
                    const SizedBox(height: 4),
                    Text(
                      st['title'] as String,
                      style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: RaizTurTheme.textDark),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildBudgetSelector() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: RaizTurTheme.borderLight),
      ),
      child: Column(
        children: [
          Row(
            children: _quickBudgets.map((val) {
              final isSelected = (_budgetRange - val).abs() < 1000;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2.5),
                  child: InkWell(
                    onTap: () => setState(() => _budgetRange = val),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: isSelected ? RaizTurTheme.forestGreen : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? RaizTurTheme.forestGreen : RaizTurTheme.borderLight,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'R\$ ${(val / 1000).toStringAsFixed(0)}k',
                          style: TextStyle(
                            color: isSelected ? Colors.white : RaizTurTheme.textDark,
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 38,
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  _budgetConfirmed = true;
                });
                _scrollToBottom();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: RaizTurTheme.forestGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: Text(
                'Confirmar: R\$ ${_budgetRange.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')} ★',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepTile(IconData icon, String title, String subtitle) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: [
            Icon(icon, color: RaizTurTheme.forestGreen, size: 20),
            const SizedBox(height: 6),
            Text(
              title,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: RaizTurTheme.darkForest),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 9.5, color: RaizTurTheme.textMuted),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  // 2. TELA DE FILMAGEM DO AMBIENTE (Câmera Scanner AR)
  Widget _buildFilmingView() {
    return Column(
      children: [
        // Visor de Câmera com malha LiDAR
        Expanded(
          child: Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Malha vetorial LiDAR
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: RadialGradient(
                          center: Alignment.center,
                          radius: 1.1,
                          colors: [Color(0xFF1E293B), Color(0xFF020617)],
                        ),
                      ),
                      child: CustomPaint(painter: _SpatialGridPainter()),
                    ),
                  ),
                ),

                // Mira central AR
                Center(
                  child: Container(
                    width: 190,
                    height: 190,
                    decoration: BoxDecoration(
                      border: Border.all(color: RaizTurTheme.amberGold.withValues(alpha: 0.4), width: 1.2),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.view_in_ar,
                        color: RaizTurTheme.amberGold.withValues(alpha: 0.65),
                        size: 36,
                      ),
                    ),
                  ),
                ),

                // Top HUD
                Positioned(
                  top: 14,
                  left: 14,
                  right: 14,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.6),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle)),
                            const SizedBox(width: 6),
                            Text('REC 00:0$_recordingSeconds', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: RaizTurTheme.forestGreen,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.auto_awesome, color: Colors.white, size: 12),
                            SizedBox(width: 4),
                            Text('IA Scanner Ativo', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Tags de detecção em tempo real
                Positioned(
                  bottom: 14,
                  left: 14,
                  right: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ..._detectedFeatures.map((f) => Container(
                            margin: const EdgeInsets.only(bottom: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.75),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: RaizTurTheme.forestGreen.withValues(alpha: 0.5)),
                            ),
                            child: Text(f, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                          )),
                      const SizedBox(height: 2),
                      Text(
                        'Movimente o celular lentamente em 360° para captar todo o ambiente.',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 10.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Barra inferior com botão Pílula
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            children: [
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: _finishFilmingAndAnalyze,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: RaizTurTheme.forestGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                  icon: const Icon(Icons.auto_fix_high, size: 18),
                  label: const Text(
                    'Concluir Filmagem e Gerar Projeto com IA',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => setState(() => _currentStep = RenovationFlowStep.questionnaire),
                child: const Text('Voltar', style: TextStyle(color: RaizTurTheme.textMuted, fontSize: 12)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // 3. TELA DE ANÁLISE IA
  Widget _buildAnalyzingView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 86,
                  height: 86,
                  child: CircularProgressIndicator(
                    value: _analysisProgress,
                    strokeWidth: 4,
                    color: RaizTurTheme.forestGreen,
                    backgroundColor: RaizTurTheme.mintLight,
                  ),
                ),
                Container(
                  width: 62,
                  height: 62,
                  decoration: const BoxDecoration(
                    color: RaizTurTheme.mintLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.architecture_rounded,
                    color: RaizTurTheme.forestGreen,
                    size: 30,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'A IA RaizTur está construindo seu projeto...',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: RaizTurTheme.darkForest,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _analysisStatusText,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12.5, color: RaizTurTheme.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  // 4. PROJETO DE REFORMA GERADO
  Widget _buildProjectResultView() {
    final calculatedCost = (_budgetRange * 0.94);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: RaizTurTheme.forestGreen,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_awesome, size: 13, color: Colors.white),
                  SizedBox(width: 5),
                  Text(
                    'PROJETO 3D GERADO ★',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '8s de Análise',
                style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Colors.grey.shade600),
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        Text(
          'Suíte EcoTurismo',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: RaizTurTheme.darkForest,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          'Plano 3D otimizado gerado pela IA a partir do seu vídeo.',
          style: TextStyle(fontSize: 12, color: RaizTurTheme.textMuted),
        ),

        const SizedBox(height: 14),

        // Comparador Antes / Depois
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: RaizTurTheme.borderLight),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Render Visual
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(21)),
                    child: Container(
                      height: 170,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: _showAfter
                              ? [const Color(0xFF0E5928), const Color(0xFF1B4D3E), const Color(0xFF132A13)]
                              : [const Color(0xFF334155), const Color(0xFF1E293B)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            right: -20,
                            bottom: -20,
                            child: Icon(
                              _showAfter ? Icons.cottage_rounded : Icons.crop_original,
                              size: 150,
                              color: Colors.white.withValues(alpha: 0.08),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                                      decoration: BoxDecoration(
                                        color: _showAfter ? RaizTurTheme.amberGold : Colors.white24,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        _showAfter ? 'MAQUETE 3D IA (DEPOIS)' : 'AMBIENTE FILMADO (ANTES)',
                                        style: TextStyle(
                                          color: _showAfter ? Colors.black87 : Colors.white,
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                    const Text('26.4 m²', style: TextStyle(color: Colors.white70, fontSize: 10)),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _showAfter
                                          ? 'Retrofit Sustentável & Acolhedor'
                                          : 'Ambiente Atual',
                                      style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w800),
                                    ),
                                    Text(
                                      _showAfter
                                          ? 'Madeira de reflorestamento, piso vinílico e iluminação 3000K'
                                          : 'Padrão básico sem valorização de diária',
                                      style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 10.5),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Toggle Antes/Depois Pílula
                  Positioned(
                    bottom: 10,
                    right: 12,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => setState(() => _showAfter = false),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: !_showAfter ? Colors.white : Colors.transparent,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Antes',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: !_showAfter ? Colors.black : Colors.white70),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => setState(() => _showAfter = true),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: _showAfter ? RaizTurTheme.forestGreen : Colors.transparent,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Depois',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: _showAfter ? Colors.white : Colors.white70),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // Métricas de Impacto em Estilo Cartão da Referência
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Orçamento Total', style: TextStyle(fontSize: 11, color: RaizTurTheme.textMuted)),
                          const SizedBox(height: 2),
                          Text(
                            'R\$ ${calculatedCost.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')} ★',
                            style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900, color: RaizTurTheme.darkForest),
                          ),
                          const Text('Dentro do seu teto', style: TextStyle(fontSize: 10, color: RaizTurTheme.forestGreen, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    Container(height: 32, width: 1, color: RaizTurTheme.borderLight),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Diária Projetada', style: TextStyle(fontSize: 11, color: RaizTurTheme.textMuted)),
                          const SizedBox(height: 2),
                          Row(
                            children: const [
                              Text('R\$ 390', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900, color: Color(0xFF15803D))),
                              SizedBox(width: 4),
                              Text('(+65% ★)', style: TextStyle(fontSize: 10.5, color: Color(0xFF15803D), fontWeight: FontWeight.w800)),
                            ],
                          ),
                          const Text('Antes: R\$ 230', style: TextStyle(fontSize: 10, color: RaizTurTheme.textMuted)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // Memorial Descritivo (3 itens principais limpos)
        const Text(
          'Memorial de Execução',
          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: RaizTurTheme.darkForest),
        ),
        const SizedBox(height: 8),

        _buildMaterialItem(
          icon: Icons.layers_outlined,
          title: 'Piso Vinílico Amadeirado',
          description: 'Acústico, térmico e lavável de alta durabilidade',
          cost: 'R\$ 13.800 ★',
        ),
        _buildMaterialItem(
          icon: Icons.bed_outlined,
          title: 'Cama King & Painel Ripado',
          description: 'Madeira certificada e mesas embutidas',
          cost: 'R\$ 26.200 ★',
        ),
        _buildMaterialItem(
          icon: Icons.lightbulb_outline,
          title: 'Iluminação Cênica LED 3000K',
          description: 'Fitas indiretas dimerizáveis e louças eco',
          cost: 'R\$ 18.000 ★',
        ),

        const SizedBox(height: 16),

        // Aviso Legal Obrigatório (Premissas e Responsável Técnico)
        Container(
          margin: const EdgeInsets.symmetric(vertical: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFEF3C7),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFFDE68A)),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.gavel_rounded, color: Color(0xFFD97706), size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Aviso de Conformidade: As estimativas de faturamento e ROI geradas pela IA são projeções baseadas no mercado turístico e não constituem promessa de ganho. A maquete e memorial descritivo são referências conceituais; a execução da obra exige arquiteto ou engenheiro habilitado.',
                  style: TextStyle(fontSize: 10.5, color: Color(0xFF92400E), height: 1.35),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 10),

        // Botão para Financiar Direto em Formato Pílula
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: () {
              SimulationBottomSheet.show(context, mockCreditOffers.first);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: RaizTurTheme.forestGreen,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.description_rounded, size: 18),
                const SizedBox(width: 8),
                Text(
                  'Gerar Dossiê & Pedir Crédito (R\$ ${calculatedCost.toStringAsFixed(0)})',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_forward_rounded, size: 16),
              ],
            ),
          ),
        ),

        const SizedBox(height: 8),

        OutlinedButton(
          onPressed: _resetFlow,
          style: OutlinedButton.styleFrom(
            foregroundColor: RaizTurTheme.forestGreen,
            side: const BorderSide(color: Color(0xFFCDEBD6)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          ),
          child: const Text('Fazer Outro Diagnóstico com IA', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        ),
      ],
    );
  }

  Widget _buildMaterialItem({
    required IconData icon,
    required String title,
    required String description,
    required String cost,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 7),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RaizTurTheme.borderLight),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: RaizTurTheme.mintLight,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: RaizTurTheme.forestGreen, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: RaizTurTheme.textDark)),
                Text(description, style: const TextStyle(fontSize: 11, color: RaizTurTheme.textMuted)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(cost, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: RaizTurTheme.darkForest)),
        ],
      ),
    );
  }
}

class _SpatialGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF16A34A).withValues(alpha: 0.12)
      ..strokeWidth = 1.0;

    const step = 28.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
