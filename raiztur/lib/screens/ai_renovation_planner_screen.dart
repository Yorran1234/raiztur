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
  bool _useOriginalPhotoWithStaging = true;
  double _stagingIntensity = 0.85;
  String? _selectedHotspot;

  // Objetos visuais reais inseridos e modificados no cenário original
  bool _enableStagedChair = true;
  bool _enableStagedHeadboard = true;
  bool _enableStagedLamp = true;
  bool _enableStagedPlant = true;
  bool _enableStagedFloor = true;

  Offset _chairPosition = const Offset(20, 85);
  Offset _plantPosition = const Offset(230, 80);
  Offset _lampPosition = const Offset(150, 0);
  Offset _headboardPosition = const Offset(35, 25);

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
      _selectedHotspot = null;
      _useOriginalPhotoWithStaging = true;
      _chairPosition = const Offset(20, 85);
      _plantPosition = const Offset(230, 80);
      _lampPosition = const Offset(150, 0);
      _headboardPosition = const Offset(35, 25);
      _enableStagedChair = true;
      _enableStagedHeadboard = true;
      _enableStagedLamp = true;
      _enableStagedPlant = true;
      _enableStagedFloor = true;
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
      _selectedHotspot = null;
      _chairPosition = const Offset(20, 85);
      _plantPosition = const Offset(230, 80);
      _lampPosition = const Offset(150, 0);
      _headboardPosition = const Offset(35, 25);
      _enableStagedChair = true;
      _enableStagedHeadboard = true;
      _enableStagedLamp = true;
      _enableStagedPlant = true;
      _enableStagedFloor = true;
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

  // Tela Inicial: Design Fidedigno e Autêntico RaizTur (Fiel à imagem enviada)
  Widget _buildIntroView() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      children: [
        // 1. Topo: Tag REFORMA IA + Botão de Câmera/Scanner no canto direito
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'REFORMA IA',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF105B2C),
                    letterSpacing: 0.8,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Enxergue o potencial de\ncada espaço',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF133625),
                    letterSpacing: -0.5,
                    height: 1.15,
                  ),
                ),
              ],
            ),
            // Botão Verde com Ícone de Câmera
            InkWell(
              onTap: _openNativeFilePicker,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFF105B2C),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF105B2C).withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.camera_alt_outlined,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        const Text(
          'Transforme ambientes autênticos, preserve suas raízes\ne descubra o retorno do investimento.',
          style: TextStyle(
            fontSize: 12.5,
            color: Color(0xFF718078),
            height: 1.35,
          ),
        ),

        const SizedBox(height: 20),

        // 2. Card Visual Principal com Foto + Badges Interativos + Antes/Depois
        _buildHeroVisualCardWithHotspots(),

        const SizedBox(height: 18),

        // 3. Card Diagnóstico IA (Inserções sugeridas + Modificações com checkboxes)
        _buildCleanDiagnosisCard(),

        const SizedBox(height: 18),

        // 4. Card Retorno Estimado ("Um investimento que se paga")
        _buildCleanRoiSummaryCard(),

        const SizedBox(height: 20),
      ],
    );
  }

  // Card Visual com Foto + Hotspots Flutuantes circulares (Estrelas & Folha) + Antes/Depois
  Widget _buildHeroVisualCardWithHotspots() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE5EDE8), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // Área da Imagem com AspectRatio
          Container(
            height: 310,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(23)),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(23)),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Imagem Real (Quarto Rústico / Foto do Computador)
                  if (_showAfter) ...[
                    if (_selectedCustomImageFile != null)
                      Image.file(_selectedCustomImageFile!, fit: BoxFit.cover)
                    else
                      Image.network(
                        'https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=700&q=80',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Image.asset('assets/reforma_room.jpeg', fit: BoxFit.cover),
                      ),
                    // Atmosfera Quente 2700K
                    Container(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: const Alignment(0.1, -0.2),
                          radius: 1.2,
                          colors: [
                            const Color(0xFFFDE68A).withValues(alpha: 0.22),
                            const Color(0xFFD97706).withValues(alpha: 0.08),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ] else ...[
                    if (_selectedCustomImageFile != null)
                      Image.file(_selectedCustomImageFile!, fit: BoxFit.cover)
                    else
                      Image.network(
                        'https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=700&q=80',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Image.asset('assets/reforma_room.jpeg', fit: BoxFit.cover),
                      ),
                  ],

                  // Badge Superior Esquerdo: "✦ Projeto IA • Suíte Ipê"
                  Positioned(
                    top: 14,
                    left: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF133625).withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.auto_awesome, size: 12, color: Color(0xFFFFB511)),
                          SizedBox(width: 5),
                          Text(
                            'Projeto IA • Suíte Ipê',
                            style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Botão Fullscreen no canto superior direito
                  Positioned(
                    top: 14,
                    right: 14,
                    child: InkWell(
                      onTap: _openFullscreenImageViewer,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: const Color(0xFF133625).withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.fullscreen_rounded, color: Colors.white, size: 18),
                      ),
                    ),
                  ),

                  // Hotspot 1: Círculo Branco com Borda Amarela (Luz / Estrelas)
                  Positioned(
                    top: 105,
                    left: 135,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFFFB511), width: 2),
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 2)),
                        ],
                      ),
                      child: const Center(
                        child: Icon(Icons.auto_awesome, color: Color(0xFF105B2C), size: 20),
                      ),
                    ),
                  ),

                  // Hotspot 2: Círculo Branco com Borda Amarela (Biofilia / Folha)
                  Positioned(
                    bottom: 75,
                    right: 75,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFFFB511), width: 2),
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 2)),
                        ],
                      ),
                      child: const Center(
                        child: Icon(Icons.eco_rounded, color: Color(0xFF105B2C), size: 20),
                      ),
                    ),
                  ),

                  // Alternador Antes / Depois Central Inferior
                  Positioned(
                    bottom: 14,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5EDE8),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GestureDetector(
                              onTap: () => setState(() => _showAfter = false),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                                decoration: BoxDecoration(
                                  color: !_showAfter ? Colors.white : Colors.transparent,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'Antes',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: !_showAfter ? const Color(0xFF133625) : const Color(0xFF718078),
                                  ),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => setState(() => _showAfter = true),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                                decoration: BoxDecoration(
                                  color: _showAfter ? const Color(0xFF105B2C) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'Depois',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: _showAfter ? Colors.white : const Color(0xFF718078),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Rodapé do Card: "Trocar foto" e "Ver comparação"
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: _openNativeFilePicker,
                  child: Row(
                    children: const [
                      Icon(Icons.file_upload_outlined, size: 18, color: Color(0xFF105B2C)),
                      SizedBox(width: 6),
                      Text(
                        'Trocar foto',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF105B2C),
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: _openFullscreenImageViewer,
                  child: Row(
                    children: const [
                      Icon(Icons.remove_red_eye_outlined, size: 18, color: Color(0xFF105B2C)),
                      SizedBox(width: 6),
                      Text(
                        'Ver comparação',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF105B2C),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCleanDiagnosisCard() {
    final modifications = (_aiDiagnosisResult?['modifications'] as List<dynamic>?)?.cast<String>() ?? [
      'Lixar piso de madeira',
      'Aplicar cera natural',
      'Pintura mineral nas paredes',
    ];
    final insertions = (_aiDiagnosisResult?['insertions'] as List<dynamic>?)?.cast<String>() ?? [
      'Poltrona de fibra natural',
      'Plantas nativas',
      'Roupa de cama em linho',
    ];
    final title = _aiDiagnosisResult?['title'] ?? 'Charme rural contemporâneo';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE5EDE8), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Topo: Ícone Menta + Título
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF5EE),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Icon(Icons.auto_awesome, color: Color(0xFF105B2C), size: 20),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'DIAGNÓSTICO IA',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF105B2C),
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF133625),
                        letterSpacing: -0.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFE5EDE8)),
          const SizedBox(height: 14),

          // Seção: Inserções sugeridas
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Inserções sugeridas',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF133625)),
              ),
              Text(
                '${insertions.length} itens',
                style: const TextStyle(fontSize: 11, color: Color(0xFF718078)),
              ),
            ],
          ),
          const SizedBox(height: 8),

          ...insertions.map((item) => _buildChecklistItem(icon: Icons.add, label: item, isChecked: true)),

          const SizedBox(height: 16),

          // Seção: Modificações
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Modificações',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF133625)),
              ),
              Text(
                '${modifications.length} itens',
                style: const TextStyle(fontSize: 11, color: Color(0xFF718078)),
              ),
            ],
          ),
          const SizedBox(height: 8),

          ...modifications.map((item) => _buildChecklistItem(icon: Icons.check, label: item, isChecked: true)),
        ],
      ),
    );
  }

  Widget _buildChecklistItem({required IconData icon, required String label, required bool isChecked}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: const Color(0xFF105B2C),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Center(
              child: Icon(Icons.check, size: 13, color: Colors.white),
            ),
          ),
          const SizedBox(width: 8),
          Icon(icon, size: 14, color: const Color(0xFF718078)),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF2C3E35),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCleanRoiSummaryCard() {
    final currentRate = _aiDiagnosisResult?['currentRate'] ?? 100;
    final projectedRate = _aiDiagnosisResult?['projectedRate'] ?? 420;
    final rateIncrease = ((projectedRate - currentRate) / (currentRate > 0 ? currentRate : 1) * 100).toInt();
    final paybackMonths = _aiDiagnosisResult?['paybackMonths'] ?? 7;
    final calculatedCost = (_aiDiagnosisResult?['estimatedCost'] as num?)?.toDouble() ?? (_budgetRange * 0.25);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE5EDE8), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Topo: Ícone Gráfico + Título
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF5EE),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Icon(Icons.bar_chart_rounded, color: Color(0xFF105B2C), size: 22),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'RETORNO ESTIMADO',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF105B2C),
                      letterSpacing: 0.8,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Um investimento que se paga',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF133625),
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Linha 1: Diária Atual vs Diária Projetada
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Diária atual', style: TextStyle(fontSize: 10.5, color: Color(0xFF718078))),
                    const SizedBox(height: 2),
                    Text(
                      'R\$ $currentRate',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF133625)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Diária projetada', style: TextStyle(fontSize: 10.5, color: Color(0xFF718078))),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text(
                          'R\$ $projectedRate',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF105B2C)),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF5EE),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '+$rateIncrease%',
                            style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: Color(0xFF105B2C)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Linha 2: Ocupação Prevista vs Orçamento
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Ocupação prevista', style: TextStyle(fontSize: 10.5, color: Color(0xFF718078))),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Text(
                          '68%',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF133625)),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                          decoration: const BoxDecoration(
                            color: Color(0xFFEAF5EE),
                            borderRadius: BorderRadius.all(Radius.circular(6)),
                          ),
                          child: const Text(
                            '+24 p.p.',
                            style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: Color(0xFF105B2C)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Orçamento', style: TextStyle(fontSize: 10.5, color: Color(0xFF718078))),
                    const SizedBox(height: 2),
                    Text(
                      'R\$ ${calculatedCost.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF133625)),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Retorno em meses
          const Text('Retorno em', style: TextStyle(fontSize: 10.5, color: Color(0xFF718078))),
          const SizedBox(height: 2),
          Text(
            '$paybackMonths meses',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF105B2C)),
          ),

          const SizedBox(height: 16),
          const Text(
            'Projeção baseada em pousadas similares na sua região e sazonalidade local.',
            style: TextStyle(fontSize: 11, color: Color(0xFF718078), height: 1.3),
          ),
          const SizedBox(height: 14),

          // Botão Exportar Dossiê para o Banco
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () {
                SimulationBottomSheet.show(context, mockCreditOffers.first);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF105B2C),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              icon: const Icon(Icons.download_rounded, size: 18),
              label: const Text(
                'Exportar dossiê para o banco',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Botão de Consultoria / Planejador com IA
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _hasStartedChat = true;
                });
                _scrollToBottom();
              },
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF105B2C), width: 1.2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.auto_awesome_rounded, size: 18, color: Color(0xFF105B2C)),
              label: const Text(
                'Iniciar Consultoria Personalizada com IA',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF105B2C)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Card com Imagem 3D, Badge e Botão Flutuante AR

  Widget _buildInterventionsSection() {
    final modifications = (_aiDiagnosisResult?['modifications'] as List<dynamic>?)?.cast<String>() ?? [
      'Substituição do piso cerâmico por piso amadeirado térmico',
      'Modernização da esquadria da janela atual para perfil preto fosco',
      'Pintura suave da parede de alvenaria em tom linho mineral',
    ];
    final insertions = (_aiDiagnosisResult?['insertions'] as List<dynamic>?)?.cast<String>() ?? [
      'Inserção de cabeceira ripada em peroba de demolição',
      'Inserção de luminária pendente artesanal com luz quente 2700K',
      'Inserção de plantas biofílicas nativas ao lado da janela',
      'Inserção de tapete de tear manual em algodão e juta',
    ];

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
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
          const Row(
            children: [
              Icon(Icons.auto_fix_high_rounded, color: RaizTurTheme.forestGreen, size: 20),
              SizedBox(width: 8),
              Text(
                'Alterações Feitas no Cenário pela IA',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w900,
                  color: RaizTurTheme.darkForest,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Grupo 1: Modificações no Espaço Existente
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.tune_rounded, size: 13, color: RaizTurTheme.forestGreen),
                SizedBox(width: 4),
                Text(
                  'MODIFICAÇÕES NO ESPAÇO',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: RaizTurTheme.forestGreen),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          ...modifications.map((mod) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.check_circle_rounded, size: 15, color: RaizTurTheme.forestGreen),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    mod,
                    style: const TextStyle(fontSize: 12, color: RaizTurTheme.darkForest, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          )),

          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 10),

          // Grupo 2: Inserções no Cenário
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add_circle_outline_rounded, size: 13, color: Color(0xFFB45309)),
                SizedBox(width: 4),
                Text(
                  'INSERÇÕES DE ITENS NO CENÁRIO',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Color(0xFFB45309)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          ...insertions.map((ins) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.stars_rounded, size: 15, color: Color(0xFFD97706)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    ins,
                    style: const TextStyle(fontSize: 12, color: RaizTurTheme.darkForest, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }


  Widget _buildStagingPin({
    required String id,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    final isSelected = _selectedHotspot == id;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedHotspot = isSelected ? null : id;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: isSelected ? 9 : 7, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.black.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.45),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: Colors.white),
            if (isSelected) ...[
              const SizedBox(width: 4),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getHotspotDescription(String id) {
    switch (id) {
      case 'cabeceira':
        return '🪵 Inserção de Cabeceira: Painel ripado de peroba de demolição com luz embutida.';
      case 'iluminacao':
        return '💡 Inserção de Luz Quente 2700K: Pendente artesanal com luz acolhedora dimerizável.';
      case 'janela':
        return '🪟 Modificação da Janela: Esquadria preta com vidro acústico e vista panorâmica.';
      case 'piso':
        return '🪵 Modificação do Piso: Piso amadeirado térmico de reflorestamento.';
      case 'plantas':
        return '🪴 Inserção Biofílica: Plantas nativas de sombra para conexão com a natureza.';
      default:
        return 'Intervenção pontual sustentável com acabamento nobre.';
    }
  }


  Widget _buildStagedChair() {
    return Positioned(
      left: _chairPosition.dx,
      top: _chairPosition.dy,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _chairPosition += details.delta;
          });
        },
        child: Container(
          width: 76,
          height: 84,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.38),
                blurRadius: 10,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Estrutura de madeira da cadeira
              Container(
                width: 66,
                height: 74,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF8D5B4C), Color(0xFF5A3629)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFB57D61), width: 1.5),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2C9A5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.chair_rounded, size: 44, color: Color(0xFF5A3629)),
                  ),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStagedHeadboard() {
    return Positioned(
      left: _headboardPosition.dx,
      top: _headboardPosition.dy,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _headboardPosition += details.delta;
          });
        },
        child: Container(
          width: 220,
          height: 68,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: const LinearGradient(
              colors: [Color(0xFF6B4226), Color(0xFF4A2E1B)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: const Color(0xFFFDE68A).withValues(alpha: 0.45),
                blurRadius: 16,
                spreadRadius: 2,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(
              18,
              (index) => Container(
                width: 6.5,
                height: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF8B5A2B),
                      index % 2 == 0 ? const Color(0xFF5C3A21) : const Color(0xFF704214),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStagedLamp() {
    return Positioned(
      left: _lampPosition.dx,
      top: _lampPosition.dy,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _lampPosition += details.delta;
          });
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 2, height: 24, color: Colors.black87),
            Container(
              width: 34,
              height: 24,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFD4A373), Color(0xFFA98467)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12), bottom: Radius.circular(4)),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.65),
                    blurRadius: 18,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: const Center(
                child: Icon(Icons.lightbulb_rounded, size: 15, color: Color(0xFFFEF3C7)),
              ),
            ),
            Container(
              width: 75,
              height: 35,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFFDE68A).withValues(alpha: 0.45),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStagedPlant() {
    return Positioned(
      left: _plantPosition.dx,
      top: _plantPosition.dy,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _plantPosition += details.delta;
          });
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Icons.eco_rounded, size: 48, color: Color(0xFF15803D)),
            ),
            Container(
              width: 30,
              height: 24,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFC86D51), Color(0xFF9E4730)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(8)),
                border: Border.all(color: const Color(0xFFE08D74), width: 1),
              ),
            ),

          ],
        ),
      ),
    );
  }

  Widget _buildStagedFloor() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      height: 60,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.transparent,
              const Color(0xFF8B5A2B).withValues(alpha: 0.45),
              const Color(0xFF5C3A21).withValues(alpha: 0.70),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Align(
          alignment: Alignment.bottomLeft,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                '🪵 Modificação: Piso Amadeirado Térmico',
                style: TextStyle(color: Color(0xFFFDE68A), fontSize: 8.5, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStagingToolbar() {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.touch_app_rounded, size: 15, color: RaizTurTheme.forestGreen),
              SizedBox(width: 6),
              Text(
                'Itens soltos para posicionar livremente no quarto:',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: RaizTurTheme.darkForest),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildStagingToggleChip(
                  label: '🪑 Cadeira Rústica',
                  isActive: _enableStagedChair,
                  onTap: () => setState(() => _enableStagedChair = !_enableStagedChair),
                ),
                const SizedBox(width: 8),
                _buildStagingToggleChip(
                  label: '🪵 Construção / Ripado',
                  isActive: _enableStagedHeadboard,
                  onTap: () => setState(() => _enableStagedHeadboard = !_enableStagedHeadboard),
                ),
                const SizedBox(width: 8),
                _buildStagingToggleChip(
                  label: '💡 Luz Quente 2700K',
                  isActive: _enableStagedLamp,
                  onTap: () => setState(() => _enableStagedLamp = !_enableStagedLamp),
                ),
                const SizedBox(width: 8),
                _buildStagingToggleChip(
                  label: '🪴 Planta Biofílica',
                  isActive: _enableStagedPlant,
                  onTap: () => setState(() => _enableStagedPlant = !_enableStagedPlant),
                ),
                const SizedBox(width: 8),
                _buildStagingToggleChip(
                  label: '🪵 Piso Amadeirado',
                  isActive: _enableStagedFloor,
                  onTap: () => setState(() => _enableStagedFloor = !_enableStagedFloor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStagingToggleChip({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? RaizTurTheme.forestGreen : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive ? RaizTurTheme.forestGreen : RaizTurTheme.borderLight,
            width: 1.2,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: RaizTurTheme.forestGreen.withValues(alpha: 0.25),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? Icons.check_circle_rounded : Icons.add_circle_outline_rounded,
              size: 13,
              color: isActive ? Colors.white : RaizTurTheme.darkForest,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.white : RaizTurTheme.darkForest,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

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
            // Imagem 3D do Projeto (gerada dinamicamente pela IA ou render base)
            if (_aiDiagnosisResult?['generatedImageUrl'] != null &&
                _aiDiagnosisResult!['generatedImageUrl'].toString().isNotEmpty)
              Image.network(
                _aiDiagnosisResult!['generatedImageUrl'],
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Image.asset(
                  'assets/reforma_room.jpeg',
                  fit: BoxFit.cover,
                ),
              )
            else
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

  void _openFullscreenImageViewer() {
    bool fullscreenAfter = _showAfter;

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.95),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Scaffold(
              backgroundColor: Colors.transparent,
              body: Stack(
                fit: StackFit.expand,
                children: [
                  // Imagem Interativa com Zoom e Pan livre
                  Center(
                    child: InteractiveViewer(
                      minScale: 0.6,
                      maxScale: 5.0,
                      child: AspectRatio(
                        aspectRatio: 16 / 10,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              if (fullscreenAfter) ...[
                                if (_selectedCustomImageFile != null)
                                  Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.file(
                                        _selectedCustomImageFile!,
                                        fit: BoxFit.contain,
                                      ),
                                      // Luz Quente 2700K
                                      Opacity(
                                        opacity: _stagingIntensity.clamp(0.0, 1.0),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            gradient: RadialGradient(
                                              center: const Alignment(0.15, -0.2),
                                              radius: 1.1,
                                              colors: [
                                                const Color(0xFFFDE68A).withValues(alpha: 0.28),
                                                const Color(0xFFD97706).withValues(alpha: 0.12),
                                                Colors.transparent,
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (_enableStagedHeadboard) _buildStagedHeadboard(),
                                      if (_enableStagedFloor) _buildStagedFloor(),
                                      if (_enableStagedLamp) _buildStagedLamp(),
                                      if (_enableStagedChair) _buildStagedChair(),
                                      if (_enableStagedPlant) _buildStagedPlant(),
                                    ],
                                  )
                                else if (_aiDiagnosisResult?['generatedImageUrl'] != null)
                                  Image.network(
                                    _aiDiagnosisResult!['generatedImageUrl'],
                                    fit: BoxFit.contain,
                                  )
                                else
                                  Image.asset('assets/reforma_room.jpeg', fit: BoxFit.contain),
                              ] else ...[
                                if (_selectedCustomImageFile != null)
                                  Image.file(_selectedCustomImageFile!, fit: BoxFit.contain)
                                else
                                  Image.asset('assets/reforma_room.jpeg', fit: BoxFit.contain),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Barra Superior: Título e Botão Fechar
                  Positioned(
                    top: 16,
                    left: 20,
                    right: 20,
                    child: SafeArea(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.75),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white24),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  fullscreenAfter ? Icons.auto_awesome : Icons.camera_alt_rounded,
                                  size: 14,
                                  color: fullscreenAfter ? RaizTurTheme.amberGold : Colors.white70,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  fullscreenAfter ? 'DEPOIS (Com Alterações)' : 'ANTES (Foto Original)',
                                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pop(ctx),
                            child: Container(
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.75),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white24),
                              ),
                              child: const Icon(Icons.close_rounded, color: Colors.white, size: 22),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Dica de Zoom
                  Positioned(
                    top: 75,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black45,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Pince ou use a roda do mouse para dar zoom',
                          style: TextStyle(color: Colors.white60, fontSize: 11),
                        ),
                      ),
                    ),
                  ),

                  // Barra Inferior: Alternador Antes / Depois
                  Positioned(
                    bottom: 24,
                    left: 0,
                    right: 0,
                    child: SafeArea(
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(color: Colors.white24),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              GestureDetector(
                                onTap: () => setDialogState(() => fullscreenAfter = false),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: !fullscreenAfter ? Colors.white : Colors.transparent,
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                  child: Text(
                                    'Foto Original (Antes)',
                                    style: TextStyle(
                                      color: !fullscreenAfter ? Colors.black : Colors.white70,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => setDialogState(() => fullscreenAfter = true),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: fullscreenAfter ? RaizTurTheme.forestGreen : Colors.transparent,
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                  child: Text(
                                    'Com Alterações (Depois)',
                                    style: TextStyle(
                                      color: fullscreenAfter ? Colors.white : Colors.white70,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildProjectResultView() {
    final calculatedCost = (_budgetRange * 0.94);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _aiDiagnosisResult?['title'] ?? 'Reforma & Valorização',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: RaizTurTheme.darkForest,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Toque na imagem para ver maior em tela cheia com zoom',
                    style: TextStyle(fontSize: 12, color: RaizTurTheme.textMuted),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Ver foto em tela cheia',
              onPressed: _openFullscreenImageViewer,
              icon: const Icon(Icons.fullscreen_rounded, color: RaizTurTheme.forestGreen, size: 28),
            ),
          ],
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
                      height: 230,
                      width: double.infinity,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (_showAfter) ...[
                            if (_selectedCustomImageFile != null && _useOriginalPhotoWithStaging)
                              // 1. FOTO REAL DO CLIENTE COM INSERÇÕES E MODIFICAÇÕES PONTUAIS (SEM DISTORÇÃO)
                              Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.file(
                                    _selectedCustomImageFile!,
                                    fit: BoxFit.cover,
                                  ),
                                  // Luz e Atmosfera Quente 2700K
                                  Opacity(
                                    opacity: _stagingIntensity.clamp(0.0, 1.0),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        gradient: RadialGradient(
                                          center: const Alignment(0.15, -0.2),
                                          radius: 1.1,
                                          colors: [
                                            const Color(0xFFFDE68A).withValues(alpha: 0.28),
                                            const Color(0xFFD97706).withValues(alpha: 0.12),
                                            Colors.transparent,
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  // 1. Construção: Painel Ripado de Parede
                                  if (_enableStagedHeadboard) _buildStagedHeadboard(),

                                  // 2. Modificação: Piso Amadeirado Térmico
                                  if (_enableStagedFloor) _buildStagedFloor(),

                                  // 3. Inserção: Luminária Pendente com Luz Quente
                                  if (_enableStagedLamp) _buildStagedLamp(),

                                  // 4. Inserção: Cadeira / Poltrona Rústica (Arrastável)
                                  if (_enableStagedChair) _buildStagedChair(),

                                  // 5. Inserção: Planta Biofílica com Vaso (Arrastável)
                                  if (_enableStagedPlant) _buildStagedPlant(),
                                ],
                              )
                            else if (_aiDiagnosisResult?['generatedImageUrl'] != null &&
                                _aiDiagnosisResult!['generatedImageUrl'].toString().isNotEmpty)
                              Image.network(
                                _aiDiagnosisResult!['generatedImageUrl'],
                                fit: BoxFit.cover,
                                loadingBuilder: (context, child, loadingProgress) {
                                  if (loadingProgress == null) return child;
                                  return Container(
                                    color: const Color(0xFF1E293B),
                                    child: Center(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          const SizedBox(
                                            width: 36,
                                            height: 36,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 3,
                                              color: RaizTurTheme.forestGreen,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          const Text(
                                            'Aplicando Mudanças Realistas na sua Foto...',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Estilo: ${_selectedStyle.isNotEmpty ? _selectedStyle : "Biofílico"} • Resolução 8K',
                                            style: const TextStyle(
                                              color: Colors.white60,
                                              fontSize: 10.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                                errorBuilder: (context, error, stackTrace) => Image.asset(
                                  'assets/reforma_room.jpeg',
                                  fit: BoxFit.cover,
                                ),
                              )
                            else
                              Container(
                                color: const Color(0xFF1E293B),
                                child: const Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 36,
                                        height: 36,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 3,
                                          color: RaizTurTheme.amberGold,
                                        ),
                                      ),
                                      SizedBox(height: 12),
                                      Text(
                                        'Inserindo Itens e Modificando Cenário...',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ] else if (_selectedCustomImageFile != null)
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
                                        _showAfter ? 'TRANSFORMAÇÃO REALISTA (DEPOIS)' : 'FOTO ORIGINAL DO ESPAÇO (ANTES)',
                                        style: TextStyle(
                                          color: _showAfter ? Colors.black87 : Colors.white,
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: _openFullscreenImageViewer,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(alpha: 0.65),
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(color: Colors.white24),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.zoom_in_rounded, size: 14, color: Colors.white),
                                            SizedBox(width: 4),
                                            Text(
                                              'Ver Maior',
                                              style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                            ),
                                          ],
                                        ),
                                      ),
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

              _buildInterventionsSection(),

              const SizedBox(height: 14),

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
