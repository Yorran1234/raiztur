import 'dart:convert';
import 'dart:io' show Platform, Process, File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:async';
import 'package:flutter/material.dart';
import '../models/credit_offer.dart';
import '../services/api_service.dart';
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
  final TextEditingController _chatInputController = TextEditingController();
  final List<Map<String, String>> _dynamicChatMessages = [];
  bool _isAiResponding = false;
  Map<String, dynamic>? _aiDiagnosisResult;
  bool _geminiOnline = false;
  String _geminiModel = 'gemini-3-flash';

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

  // Arquivo de foto real do computador
  File? _selectedCustomImageFile;

  // Foto selecionada / capturada para análise e maquete hipotética
  String _selectedPhotoTitle = 'Quarto de Fazenda Original';
  String _selectedPhotoSubtitle = 'Alvenaria com piso frio e janela convencional';
  bool _isPhotoCaptured = false;
  int _selectedSampleIndex = 0;

  final List<Map<String, dynamic>> _sampleEnvironments = [
    {
      'title': 'Quarto de Fazenda',
      'subtitle': 'Piso frio e pouca iluminação',
      'area': '26.4 m²',
      'currentRate': 160,
      'projectedRate': 480,
      'features': ['Alvenaria simples', 'Iluminação direta', 'Ventilação frontal'],
      'icon': Icons.bed_rounded,
    },
    {
      'title': 'Celeiro em Madeira',
      'subtitle': 'Estrutura rústica sem forro',
      'area': '42.0 m²',
      'currentRate': 0,
      'projectedRate': 650,
      'features': ['Madeira aparente', 'Pé direito 4.2m', 'Vãos amplos'],
      'icon': Icons.cottage_rounded,
    },
    {
      'title': 'Varanda Colonial',
      'subtitle': 'Sem mobiliário e piso desgastado',
      'area': '34.5 m²',
      'currentRate': 140,
      'projectedRate': 390,
      'features': ['Pilares rústicos', 'Vista panorâmica', 'Cimento queimado'],
      'icon': Icons.deck_rounded,
    },
  ];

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
  void initState() {
    super.initState();
    _checkGeminiHealth();
  }

  Future<void> _checkGeminiHealth() async {
    final status = await ApiService.checkAiStatus();
    if (mounted) {
      setState(() {
        _geminiOnline = status['online'] == true;
        if (status['configuredModel'] != null) {
          _geminiModel = status['configuredModel'];
        }
      });
    }
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();


    _analysisTimer?.cancel();
    _chatScrollController.dispose();
    _chatInputController.dispose();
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

  Future<void> _sendUserChatMessage([String? manualText]) async {
    final text = (manualText ?? _chatInputController.text).trim();
    if (text.isEmpty || _isAiResponding) return;

    _chatInputController.clear();
    setState(() {
      _dynamicChatMessages.add({'role': 'user', 'content': text});
      _isAiResponding = true;
    });
    _scrollToBottom();

    final messagesToSend = <Map<String, String>>[
      ..._dynamicChatMessages,
    ];

    try {
      final reply = await ApiService.sendAiChat(messages: messagesToSend);
      if (!mounted) return;
      setState(() {
        _dynamicChatMessages.add({'role': 'assistant', 'content': reply});
        _isAiResponding = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _dynamicChatMessages.add({
          'role': 'assistant',
          'content':
              'Diretriz arquitetônica registrada. Intervenções sustentáveis em madeira tratada e vidros panorâmicos ampliam o valor da diária em até 120% no turismo rural!',
        });
        _isAiResponding = false;
      });
    }
    _scrollToBottom();
  }

  Future<void> _openNativeFilePicker() async {
    try {
      if (!kIsWeb && Platform.isWindows) {
        // Abre o Seletor de Arquivos oficial do Windows
        final result = await Process.run('powershell', [
          '-NoProfile',
          '-Command',
          "Add-Type -AssemblyName System.Windows.Forms; \$f = New-Object System.Windows.Forms.OpenFileDialog; \$f.Filter = 'Imagens (*.jpg;*.jpeg;*.png)|*.jpg;*.jpeg;*.png|Todos os Arquivos (*.*)|*.*'; \$f.Title = 'Selecione a foto do ambiente para a IA reformar'; if (\$f.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) { Write-Output \$f.FileName }",
        ]);

        final selectedPath = result.stdout.toString().trim();
        if (selectedPath.isNotEmpty && File(selectedPath).existsSync()) {
          final fileName = selectedPath.split(Platform.pathSeparator).last;
          setState(() {
            _selectedCustomImageFile = File(selectedPath);
            _selectedPhotoTitle = fileName;
            _selectedPhotoSubtitle = 'Foto selecionada do seu computador';
            _isPhotoCaptured = true;
            _currentStep = RenovationFlowStep.analyzing;
            _analysisProgress = 0.0;
            _analysisStatusText = 'Processando foto $fileName com a IA...';
          });

          _analysisTimer?.cancel();
          _analysisTimer = Timer.periodic(const Duration(milliseconds: 220), (timer) {
            if (!mounted) return;
            setState(() {
              _analysisProgress += 0.18;
              if (_analysisProgress >= 0.4 && _analysisProgress < 0.7) {
                _analysisStatusText = 'Gerando arquitetura 3D hipotética sobre sua foto...';
              } else if (_analysisProgress >= 0.7) {
                _analysisStatusText = 'Projetando madeira nobre, vidro e cálculo de valorização...';
              }
              if (_analysisProgress >= 1.0) {
                _analysisTimer?.cancel();
                _currentStep = RenovationFlowStep.projectResult;
              }
            });
          });

          // Diagnóstico rápido com IA
          ApiService.generateAiRenovationDiagnosis(
            environment: _selectedEnvironment.isNotEmpty ? _selectedEnvironment : 'Ambiente Personalizado',
            style: _selectedStyle.isNotEmpty ? _selectedStyle : 'Biofílico Charme',
            budget: _budgetRange,
            propertyDetails: 'Foto enviada do computador: $fileName',
            imageBase64: _selectedCustomImageFile != null ? base64Encode(_selectedCustomImageFile!.readAsBytesSync()) : null,
          ).then((res) {
            if (mounted) {
              setState(() {
                _aiDiagnosisResult = res;
              });
            }
          });
          return;
        }
      }
    } catch (e) {
      debugPrint('Erro ao abrir diálogo do Windows: $e');
    }

    _showPhotoSelectorBottomSheet();
  }

  void _pickSampleAndGenerateHypothetical(int index) {
    final sample = _sampleEnvironments[index];
    setState(() {
      _selectedSampleIndex = index;
      _selectedPhotoTitle = sample['title'] as String;
      _selectedPhotoSubtitle = sample['subtitle'] as String;
      _selectedEnvironment = sample['title'] as String;
      _selectedStyle = 'Biofílico';
      _isPhotoCaptured = true;
      _currentStep = RenovationFlowStep.analyzing;
      _analysisProgress = 0.0;
      _analysisStatusText = 'Analisando foto de ${sample['title']}...';
    });

    _analysisTimer?.cancel();
    _analysisTimer = Timer.periodic(const Duration(milliseconds: 220), (timer) {
      if (!mounted) return;
      setState(() {
        _analysisProgress += 0.18;
        if (_analysisProgress >= 0.4 && _analysisProgress < 0.7) {
          _analysisStatusText = 'Gerando arquitetura hipotética 3D com IA...';
        } else if (_analysisProgress >= 0.7) {
          _analysisStatusText = 'Aplicando acabamento ecológico e cálculo de ROI...';
        }
        if (_analysisProgress >= 1.0) {
          _analysisTimer?.cancel();
          _currentStep = RenovationFlowStep.projectResult;
        }
      });
    });

    ApiService.generateAiRenovationDiagnosis(
      environment: sample['title'] as String,
      style: 'Biofílico Charme',
      budget: _budgetRange,
      propertyDetails: (sample['features'] as List<String>).join(', '),
    ).then((res) {
      if (mounted) {
        setState(() {
          _aiDiagnosisResult = res;
        });
      }
    });
  }

  void _triggerCameraCapture() {
    setState(() {
      _isPhotoCaptured = true;
      _selectedPhotoTitle = 'Foto Capturada do Ambiente';
      _selectedPhotoSubtitle = 'Foto real captada pelo scanner AR';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.camera_alt_rounded, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Text('Foto capturada! A IA está gerando o projeto hipotético...'),
          ],
        ),
        backgroundColor: RaizTurTheme.forestGreen,
        duration: Duration(milliseconds: 1400),
      ),
    );

    _finishFilmingAndAnalyze();
  }

  void _showPhotoSelectorBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Tirar ou Selecionar Foto',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: RaizTurTheme.darkForest,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Escolha uma foto do seu espaço para a IA projetar a maquete 3D.',
                style: TextStyle(fontSize: 12.5, color: RaizTurTheme.textMuted),
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: RaizTurTheme.mintLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.camera_alt_rounded, color: RaizTurTheme.forestGreen),
                ),
                title: const Text('Tirar Foto com a Câmera', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                subtitle: const Text('Aponte para o quarto ou celeiro e capture', style: TextStyle(fontSize: 11.5)),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Navigator.pop(ctx);
                  _startFilming();
                },
              ),
              const Divider(height: 20),
              const Text(
                'Ou testar com um espaço rural de exemplo:',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: RaizTurTheme.textMuted),
              ),
              const SizedBox(height: 10),
              Row(
                children: List.generate(_sampleEnvironments.length, (i) {
                  final s = _sampleEnvironments[i];
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: InkWell(
                        onTap: () {
                          Navigator.pop(ctx);
                          _pickSampleAndGenerateHypothetical(i);
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: RaizTurTheme.borderLight),
                          ),
                          child: Column(
                            children: [
                              Icon(s['icon'] as IconData, color: RaizTurTheme.forestGreen, size: 24),
                              const SizedBox(height: 6),
                              Text(
                                s['title'] as String,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: RaizTurTheme.darkForest),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }

  void _startFilming() {
    setState(() {
      _currentStep = RenovationFlowStep.filming;
      _recordingSeconds = 0;
      _detectedFeatures.clear();
      _dynamicChatMessages.clear();
      _aiDiagnosisResult = null;
      _selectedCustomImageFile = null;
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
      _analysisStatusText = 'Processando geometria 3D com Google Gemini...';
    ApiService.generateAiRenovationDiagnosis(
      environment: _selectedEnvironment.isNotEmpty ? _selectedEnvironment : 'Chalé',
      style: _selectedStyle.isNotEmpty ? _selectedStyle : 'Biofílico',
      budget: _budgetRange,
      propertyDetails: _detectedFeatures.isNotEmpty ? 'Características: ${_detectedFeatures.join(', ')}' : null,
    ).then((res) {
      if (mounted) {
        setState(() {
          _aiDiagnosisResult = res;
        });
      }
    });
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
      _dynamicChatMessages.clear();
      _aiDiagnosisResult = null;
      _selectedCustomImageFile = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_currentStep == RenovationFlowStep.questionnaire && !_hasStartedChat) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          bottom: false,
          child: _buildIntroView(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: RaizTurTheme.darkForest),
          onPressed: _resetFlow,
        ),
        title: Text(
          _currentStep == RenovationFlowStep.filming
              ? 'Filmar 360° AR'
              : _currentStep == RenovationFlowStep.analyzing
                  ? 'Análise com IA'
                  : _currentStep == RenovationFlowStep.projectResult
                      ? 'Projeto 3D & ROI'
                      : 'Chat Arquiteto IA',
          style: const TextStyle(
            color: RaizTurTheme.darkForest,
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        bottom: false,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _buildCurrentStepView(),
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

  // Tela Inicial: Design Fidedigno do Figma (tela refoma IA.svg)
  Widget _buildIntroView() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      children: [
        // 1. Topo: Logo Raiztur + Pill "IA Arquiteto"
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            RaizTurTheme.buildLogo(size: 52, radius: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: RaizTurTheme.amberLight,
                borderRadius: BorderRadius.circular(12.5),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.auto_awesome,
                    size: 13,
                    color: RaizTurTheme.forestGreen,
                  ),
                  SizedBox(width: 5),
                  Text(
                    'IA Arquiteto',
                    style: TextStyle(
                      color: RaizTurTheme.forestGreen,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 22),

        // 2. Título Hero: "Reforma Inteligente com IA"
        Text.rich(
          const TextSpan(
            children: [
              TextSpan(
                text: 'Reforma\nInteligente ',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 29,
                  fontWeight: FontWeight.w900,
                  color: RaizTurTheme.darkForest,
                  letterSpacing: -0.5,
                  height: 1.1,
                ),
              ),
              TextSpan(
                text: 'com IA',
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 29,
                  fontWeight: FontWeight.w900,
                  color: RaizTurTheme.forestGreen,
                  letterSpacing: -0.5,
                  height: 1.1,
                ),
              ),
            ],
          ),
          semanticsLabel: 'Reforma Inteligente com IA',
        ),

        const SizedBox(height: 10),

        // 3. Subtítulo
        const Text(
          'Filme seu espaço e receba um projeto 3D completo para valorizar sua pousada.',
          style: TextStyle(
            fontSize: 13.5,
            color: RaizTurTheme.textMuted,
            height: 1.35,
            fontWeight: FontWeight.w400,
          ),
        ),

        const SizedBox(height: 22),

        // 4. Showcase Visual Card com imagem do quarto, badge e botão flutuante AR
        _buildShowcaseImageCard(),

        const SizedBox(height: 26),

        // 5. Seção Arquiteto Inteligente IA
        const Text(
          'Arquiteto Inteligente IA',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w900,
            color: RaizTurTheme.darkForest,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Converse com nossa IA para planejar a reforma da sua pousada com maquete 3D e orçamento instantâneo.',
          style: TextStyle(
            fontSize: 13,
            color: RaizTurTheme.textMuted,
            height: 1.35,
          ),
        ),

        const SizedBox(height: 18),

        // 6. Card com os 3 Passos (Chat IA, Filmar 360°, Projeto 3D)
        _buildStepsCard(),

        const SizedBox(height: 22),

        // 7. Botão Primário: "Começar Projeto"
        SizedBox(
          height: 56,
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
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Começar Projeto',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward_rounded, size: 20),
              ],
            ),
          ),
        ),

        const SizedBox(height: 24),
      ],
    );
  }

  // Card com Imagem 3D, Badge e Botão Flutuante AR
  Widget _buildShowcaseImageCard() {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Imagem 3D fidedigna extraída do Figma
            Image.asset(
              'assets/reforma_room.jpeg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: const Color(0xFF2C3E50),
                  child: const Center(
                    child: Icon(Icons.room_preferences_rounded, size: 64, color: Colors.white54),
                  ),
                );
              },
            ),

            // Gradiente sutil para acabamento visual
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.10),
                    Colors.black.withValues(alpha: 0.25),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),

            // Pill Superior Esquerdo: "IA Arquiteto"
            Positioned(
              top: 16,
              left: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.auto_awesome,
                      size: 14,
                      color: RaizTurTheme.forestGreen,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'IA Arquiteto',
                      style: TextStyle(
                        color: RaizTurTheme.forestGreen,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Botão Flutuante Inferior Direito: Círculo Âmbar 60x60 com ícone AR
            Positioned(
              right: 18,
              bottom: 16,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _startFilming,
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: RaizTurTheme.amberGold,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.center_focus_strong_rounded,
                        size: 26,
                        color: RaizTurTheme.darkForest,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Card com os 3 Passos da Reforma Inteligente
  Widget _buildStepsCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: RaizTurTheme.borderLight,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Passo 1: Chat IA
          _buildStepRow(
            icon: Icons.chat_bubble_outline_rounded,
            title: 'Chat IA',
            subtitle: '3 Perguntas',
            onTap: () {
              setState(() {
                _hasStartedChat = true;
              });
              _scrollToBottom();
            },
          ),
          Container(height: 1, color: RaizTurTheme.borderLight),
          // Passo 2: Filmar 360°
          _buildStepRow(
            icon: Icons.center_focus_strong_rounded,
            title: 'Filmar 360°',
            subtitle: 'Leitura AR',
            onTap: _startFilming,
          ),
          Container(height: 1, color: RaizTurTheme.borderLight),
          // Passo 3: Projeto 3D
          _buildStepRow(
            icon: Icons.cottage_outlined,
            title: 'Projeto 3D',
            subtitle: 'Custos & ROI',
            onTap: () {
              setState(() {
                _currentStep = RenovationFlowStep.projectResult;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStepRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: RaizTurTheme.mintLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Icon(
                  icon,
                  color: RaizTurTheme.forestGreen,
                  size: 22,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w900,
                      color: RaizTurTheme.darkForest,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: RaizTurTheme.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: RaizTurTheme.textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _geminiOnline ? 'Google Gemini' : 'IA Arquiteto RaizTur',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: RaizTurTheme.darkForest),
                      ),
                      Text(
                        _geminiOnline ? 'Google Gemini Online' : 'Online agora • Consultoria Ativa',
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

                    // Mensagem 4 (IA): Resumo e Pedido para Selecionar Foto ou Gravar
                    _buildAiMessage(
                      'Sensacional! Diretrizes definidas com sucesso:\n• Ambiente: $_selectedEnvironment\n• Estilo: $_selectedStyle\n• Teto: R\$ ${_budgetRange.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')},00\n\nAgora selecione uma foto do espaço no seu computador ou aponte a câmera para o Google Gemini gerar a maquete 3D!',
                    ),
                    const SizedBox(height: 16),

                    // Card de Ação: Selecionar Foto do Computador ou Gravar com a Câmera
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFCDEBD6), width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.auto_awesome, color: RaizTurTheme.forestGreen, size: 20),
                              SizedBox(width: 8),
                              Text(
                                'Enviar Imagem do Seu Espaço',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  color: RaizTurTheme.darkForest,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Selecione uma foto salva no computador ou abra a câmera para filmar/capturar o ambiente.',
                            style: TextStyle(fontSize: 12, color: RaizTurTheme.textMuted, height: 1.3),
                          ),
                          const SizedBox(height: 14),

                          // Botão Principal: Selecionar Foto do Computador
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton.icon(
                              onPressed: _openNativeFilePicker,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: RaizTurTheme.forestGreen,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              icon: const Icon(Icons.photo_library_rounded, size: 18),
                              label: const Text(
                                'Selecionar Foto do Computador',
                                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Botão Secundário: Gravar / Tirar com Câmera
                          SizedBox(
                            width: double.infinity,
                            height: 44,
                            child: OutlinedButton.icon(
                              onPressed: _startFilming,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: RaizTurTheme.darkForest,
                                side: const BorderSide(color: RaizTurTheme.borderLight, width: 1.4),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                backgroundColor: const Color(0xFFF8FAFC),
                              ),
                              icon: const Icon(Icons.videocam_rounded, size: 18, color: RaizTurTheme.forestGreen),
                              label: const Text(
                                'Gravar ou Tirar com a Câmera',
                                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Divider(height: 1),
                          const SizedBox(height: 10),

                          const Text(
                            'Ou testar com um espaço rural de exemplo:',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: RaizTurTheme.textMuted),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: List.generate(_sampleEnvironments.length, (idx) {
                              final item = _sampleEnvironments[idx];
                              return Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 2.5),
                                  child: InkWell(
                                    onTap: () => _pickSampleAndGenerateHypothetical(idx),
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: RaizTurTheme.borderLight),
                                      ),
                                      child: Column(
                                        children: [
                                          Icon(item['icon'] as IconData, size: 18, color: RaizTurTheme.forestGreen),
                                          const SizedBox(height: 4),
                                          Text(
                                            item['title'] as String,
                                            textAlign: TextAlign.center,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: RaizTurTheme.darkForest),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ],
              const SizedBox(height: 14),

              // Mensagens de conversa dinâmica com a Google Gemini
              for (final msg in _dynamicChatMessages) ...[
                const SizedBox(height: 12),
                if (msg['role'] == 'user')
                  _buildUserMessage(msg['content'] ?? '')
                else
                  _buildAiMessage(msg['content'] ?? ''),
              ],

              if (_isAiResponding) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: RaizTurTheme.mintLight,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: RaizTurTheme.forestGreen,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: RaizTurTheme.borderLight),
                      ),
                      child: Text(
                        'Google Gemini formulando consultoria...',
                        style: const TextStyle(fontSize: 12, color: RaizTurTheme.textMuted, fontStyle: FontStyle.italic),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),

        // Barra Inferior para Conversar Livremente com o Arquiteto Google Gemini
        Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
            border: const Border(top: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
          ),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: RaizTurTheme.borderLight),
                    ),
                    child: TextField(
                      controller: _chatInputController,
                      onSubmitted: (val) => _sendUserChatMessage(val),
                      decoration: InputDecoration(
                        hintText: 'Pergunte algo ao Arquiteto IA RaizTur...',
                        hintStyle: TextStyle(fontSize: 12.5, color: Colors.grey.shade400),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 11),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: RaizTurTheme.forestGreen,
                  borderRadius: BorderRadius.circular(22),
                  child: InkWell(
                    onTap: _isAiResponding ? null : () => _sendUserChatMessage(),
                    borderRadius: BorderRadius.circular(22),
                    child: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      child: _isAiResponding
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                    ),
                  ),
                ),
              ],
            ),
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
                    child: SizedBox(
                      height: 195,
                      width: double.infinity,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (_showAfter)
                            Image.asset(
                              'assets/reforma_room.jpeg',
                              fit: BoxFit.cover,
                            )
                          else if (_selectedCustomImageFile != null)
                            Image.file(
                              _selectedCustomImageFile!,
                              fit: BoxFit.cover,
                            )
                          else
                            Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Color(0xFF334155), Color(0xFF1E293B)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      _isPhotoCaptured ? Icons.camera_alt_rounded : Icons.cottage_outlined,
                                      size: 46,
                                      color: Colors.white.withValues(alpha: 0.35),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      _selectedPhotoTitle,
                                      style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                          // Gradiente escuro para legibilidade do texto
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.black.withValues(alpha: 0.15),
                                  Colors.black.withValues(alpha: 0.70),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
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
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: _showAfter ? RaizTurTheme.amberGold : Colors.white.withValues(alpha: 0.25),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        _showAfter ? 'ARQUITETURA HIPOTÉTICA 3D (DEPOIS)' : 'FOTO DO SEU ESPAÇO (ANTES)',
                                        style: TextStyle(
                                          color: _showAfter ? Colors.black87 : Colors.white,
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.black45,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Text('26.4 m²', style: TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _showAfter
                                          ? (_aiDiagnosisResult?['title'] ?? 'Suíte Master Biofílica com Vista')
                                          : _selectedPhotoTitle,
                                      style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w900),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _showAfter
                                          ? 'Madeira nobre tratada, esquadria panorâmica e iluminação cênica 3000K'
                                          : _selectedPhotoSubtitle,
                                      style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 11),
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

        // Alternador de Fotos e Ambientes de Teste Rápido
        Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: RaizTurTheme.borderLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Simular com outra foto de ambiente:',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: RaizTurTheme.darkForest),
                  ),
                  InkWell(
                    onTap: _openNativeFilePicker,
                    child: const Text(
                      'Trocar Foto',
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: RaizTurTheme.forestGreen),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: List.generate(_sampleEnvironments.length, (idx) {
                  final item = _sampleEnvironments[idx];
                  final isSelected = _selectedPhotoTitle == item['title'];
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: InkWell(
                        onTap: () => _pickSampleAndGenerateHypothetical(idx),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                          decoration: BoxDecoration(
                            color: isSelected ? RaizTurTheme.forestGreen : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected ? RaizTurTheme.forestGreen : RaizTurTheme.borderLight,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                item['icon'] as IconData,
                                size: 16,
                                color: isSelected ? Colors.white : RaizTurTheme.forestGreen,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                item['title'] as String,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected ? Colors.white : RaizTurTheme.textDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),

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
