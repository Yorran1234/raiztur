import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/api_service.dart';
import '../theme/raiztur_theme.dart';
import '../widgets/simulation_bottom_sheet.dart';

/// Formatador de Produto Turístico com IA.
///
/// O produtor conta sobre o negócio, mostra a propriedade em fotos e vídeos,
/// escolhe uma ideia de produto e vê como cada espaço ficaria, com a
/// infraestrutura a investir e o atalho para simular crédito.
enum _Step { profile, media, analyzing, concepts, visualizing, result }

class TourismProductBuilderScreen extends StatefulWidget {
  /// Abre direto num produto já analisado (ideias) ou visualizado (resultado).
  final Map<String, dynamic>? initialProduct;

  const TourismProductBuilderScreen({super.key, this.initialProduct});

  @override
  State<TourismProductBuilderScreen> createState() => _TourismProductBuilderScreenState();
}

class _MediaItem {
  final String area;
  final bool isVideo;
  final Uint8List? previewBytes; // só para fotos
  String? mediaId;
  String? error;
  bool uploading = true;

  _MediaItem({required this.area, required this.isVideo, this.previewBytes});
}

class _TourismProductBuilderScreenState extends State<TourismProductBuilderScreen> {
  _Step _step = _Step.profile;

  // Passo 1: Seu negócio
  final Set<String> _produces = {};
  final TextEditingController _otherCtrl = TextEditingController();
  final TextEditingController _cityCtrl = TextEditingController();
  String _visitors = '';
  String _time = '';
  String _invest = '';

  // Passo 2: Mostre a propriedade
  final ImagePicker _picker = ImagePicker();
  String _area = 'Varanda';
  final List<_MediaItem> _media = [];

  // Resultado
  Map<String, dynamic>? _product;
  String? _error;
  Timer? _tipTimer;
  int _tipIndex = 0;

  static const _produceOptions = [
    'Queijo', 'Doce caseiro', 'Café', 'Cachaça', 'Rapadura / farinha', 'Horta e pomar',
    'Gado / ordenha', 'Artesanato', 'Comida caseira', 'Cavalos', 'Trilha / mata', 'Rio / cachoeira',
  ];
  static const _areaOptions = [
    'Varanda', 'Cozinha', 'Quintal', 'Pomar / horta', 'Curral', 'Galpão',
    'Quarto', 'Mata / trilha', 'Rio / cachoeira', 'Entrada',
  ];
  static const _analyzeTips = [
    'Olhando cada foto e vídeo da propriedade...',
    'Identificando os espaços que podem receber visitantes...',
    'Procurando o que você produz e que vira experiência...',
    'Montando ideias de produto com a cara do Cerrado...',
  ];
  static const _visualizeTips = [
    'Imaginando como cada espaço fica pronto...',
    'Listando o que é essencial para começar a vender...',
    'Estimando os custos com materiais da região...',
    'Preparando o antes e depois...',
  ];

  @override
  void initState() {
    super.initState();
    final p = widget.initialProduct;
    if (p != null && p['analysis'] != null) {
      _product = p;
      _step = p['visualization'] != null ? _Step.result : _Step.concepts;
    }
  }

  @override
  void dispose() {
    _tipTimer?.cancel();
    _otherCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  // -----------------------------------------------------------
  // Ações
  // -----------------------------------------------------------

  bool get _profileReady => (_produces.isNotEmpty || _otherCtrl.text.trim().isNotEmpty) && _visitors.isNotEmpty && _time.isNotEmpty && _invest.isNotEmpty;

  List<_MediaItem> get _uploaded => _media.where((m) => m.mediaId != null).toList();

  Future<void> _pick({required bool video, required ImageSource source}) async {
    if (_media.length >= 8) {
      _toast('Você já enviou 8 arquivos. Remova algum para enviar outro.');
      return;
    }
    XFile? file;
    try {
      file = video
          ? await _picker.pickVideo(source: source, maxDuration: const Duration(seconds: 30))
          : await _picker.pickImage(source: source, maxWidth: 1920, imageQuality: 85);
    } catch (_) {
      // Câmera indisponível (ex.: computador): abre a galeria
      if (source == ImageSource.camera) return _pick(video: video, source: ImageSource.gallery);
      _toast('Não foi possível abrir a câmera ou a galeria.');
      return;
    }
    if (file == null) return;

    final bytes = await file.readAsBytes();
    if (bytes.length > 80 * 1024 * 1024) {
      _toast('Arquivo muito grande. Grave um vídeo de até 30 segundos.');
      return;
    }
    final mime = file.mimeType ?? _guessMime(file.name, video);
    final item = _MediaItem(area: _area, isVideo: video || mime.startsWith('video/'), previewBytes: video ? null : bytes);
    setState(() => _media.add(item));

    try {
      final res = await ApiService.uploadMedia(bytes, mime);
      setState(() {
        item.mediaId = res['id'];
        item.uploading = false;
      });
    } catch (e) {
      setState(() {
        item.error = e.toString();
        item.uploading = false;
      });
    }
  }

  String _guessMime(String name, bool video) {
    final ext = name.split('.').last.toLowerCase();
    if (video) return ext == 'mov' ? 'video/quicktime' : (ext == 'webm' ? 'video/webm' : 'video/mp4');
    if (ext == 'png') return 'image/png';
    if (ext == 'webp') return 'image/webp';
    return 'image/jpeg';
  }

  void _startTips() {
    _tipIndex = 0;
    _tipTimer?.cancel();
    _tipTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted) setState(() => _tipIndex++);
    });
  }

  Future<void> _analyze() async {
    setState(() {
      _step = _Step.analyzing;
      _error = null;
    });
    _startTips();
    try {
      final profile = {
        'produz': [..._produces, if (_otherCtrl.text.trim().isNotEmpty) _otherCtrl.text.trim()],
        'recebeVisitantes': _visitors,
        'tempoDisponivel': _time,
        'investimento': _invest,
        if (_cityCtrl.text.trim().isNotEmpty) 'cidade': _cityCtrl.text.trim(),
      };
      final media = _uploaded.map((m) => {'mediaId': m.mediaId, 'area': m.area}).toList();
      final created = await ApiService.createTourismProduct(profile: profile, media: media);
      final analyzed = await ApiService.analyzeTourismProduct(created['id']);
      setState(() {
        _product = analyzed;
        _step = _Step.concepts;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _step = _Step.media;
      });
    } finally {
      _tipTimer?.cancel();
    }
  }

  Future<void> _visualize(String conceptId) async {
    setState(() {
      _step = _Step.visualizing;
      _error = null;
    });
    _startTips();
    try {
      final res = await ApiService.visualizeTourismProduct(_product!['id'], conceptId);
      setState(() {
        _product = res;
        _step = _Step.result;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _step = _Step.concepts;
      });
    } finally {
      _tipTimer?.cancel();
    }
  }

  Future<void> _simulateCredit(double amount) async {
    final offers = await ApiService.fetchCreditOffers();
    if (!mounted || offers.isEmpty) return;
    SimulationBottomSheet.show(context, offers.first, initialAmount: amount);
  }

  void _restart() {
    setState(() {
      _step = _Step.profile;
      _media.clear();
      _product = null;
      _error = null;
    });
  }

  void _toast(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  // -----------------------------------------------------------
  // Layout
  // -----------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RaizTurTheme.background,
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: KeyedSubtree(key: ValueKey(_step), child: _buildStep()),
        ),
      ),
    );
  }

  Widget _buildStep() {
    switch (_step) {
      case _Step.profile:
        return _buildProfile();
      case _Step.media:
        return _buildMedia();
      case _Step.analyzing:
        return _buildLoading('Analisando sua propriedade', _analyzeTips);
      case _Step.concepts:
        return _buildConcepts();
      case _Step.visualizing:
        return _buildLoading('Formatando o produto', _visualizeTips);
      case _Step.result:
        return _buildResult();
    }
  }

  Widget _page({required int stepNumber, required String title, required String subtitle, required List<Widget> children, Widget? bottom, VoidCallback? onBack}) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              Row(
                children: [
                  if (onBack != null)
                    IconButton(
                      onPressed: onBack,
                      icon: const Icon(Icons.arrow_back_rounded, color: RaizTurTheme.darkForest),
                      visualDensity: VisualDensity.compact,
                    ),
                  Flexible(
                    child: Text(
                      'PRODUTO IA • PASSO $stepNumber DE 4',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.8, color: RaizTurTheme.forestGreen),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(title, style: const TextStyle(fontSize: 24, height: 1.15, fontWeight: FontWeight.w800, color: RaizTurTheme.darkForest)),
              const SizedBox(height: 6),
              Text(subtitle, style: const TextStyle(fontSize: 13.5, height: 1.4, color: RaizTurTheme.textMuted)),
              const SizedBox(height: 14),
              _StepBar(current: stepNumber),
              const SizedBox(height: 18),
              if (_error != null) _ErrorBanner(message: _error!),
              ...children,
            ],
          ),
        ),
        if (bottom != null)
          Container(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
            decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: RaizTurTheme.borderLight))),
            child: bottom,
          ),
      ],
    );
  }

  // Passo 1 ---------------------------------------------------

  Widget _buildProfile() {
    return _page(
      stepNumber: 1,
      title: 'Vamos formatar seu produto turístico',
      subtitle: 'Conte um pouco do seu negócio. Depois você mostra a propriedade e a IA monta ideias de experiência com o que você já tem.',
      children: [
        const _Label('O que você produz ou tem na propriedade?'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _produceOptions
              .map((o) => _Choice(
                    label: o,
                    selected: _produces.contains(o),
                    onTap: () => setState(() => _produces.contains(o) ? _produces.remove(o) : _produces.add(o)),
                  ))
              .toList(),
        ),
        const SizedBox(height: 10),
        _Input(controller: _otherCtrl, hint: 'Outra coisa? (ex.: festa de folia, pamonha)', onChanged: (_) => setState(() {})),
        const SizedBox(height: 22),
        const _Label('Você já recebe visitantes?'),
        _singleChoice(['Ainda não', 'Às vezes, conhecidos', 'Já recebo turistas'], _visitors, (v) => _visitors = v),
        const SizedBox(height: 22),
        const _Label('Quanto tempo você tem para receber?'),
        _singleChoice(['Fins de semana', 'Alguns dias da semana', 'Todos os dias'], _time, (v) => _time = v),
        const SizedBox(height: 22),
        const _Label('Quanto pode investir para começar?'),
        _singleChoice(['Até R\$ 10 mil', 'R\$ 10 a 50 mil', 'R\$ 50 a 150 mil', 'Preciso de crédito'], _invest, (v) => _invest = v),
        const SizedBox(height: 22),
        const _Label('Cidade (opcional)'),
        _Input(controller: _cityCtrl, hint: 'ex.: Pirenópolis - GO'),
      ],
      bottom: _PrimaryButton(
        label: 'Continuar',
        icon: Icons.arrow_forward_rounded,
        onPressed: _profileReady ? () => setState(() => _step = _Step.media) : null,
      ),
    );
  }

  Widget _singleChoice(List<String> options, String value, void Function(String) onSelect) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((o) => _Choice(label: o, selected: value == o, onTap: () => setState(() => onSelect(o)))).toList(),
    );
  }

  // Passo 2 ---------------------------------------------------

  Widget _buildMedia() {
    final uploading = _media.any((m) => m.uploading);
    return _page(
      stepNumber: 2,
      title: 'Mostre sua propriedade',
      subtitle: 'Escolha a área e tire fotos ou grave vídeos curtos (até 30 s). Quanto mais espaços você mostrar, melhores as ideias.',
      onBack: () => setState(() => _step = _Step.profile),
      children: [
        const _Label('Qual área você vai mostrar agora?'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _areaOptions.map((a) => _Choice(label: a, selected: _area == a, onTap: () => setState(() => _area = a))).toList(),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _CaptureButton(icon: Icons.photo_camera_rounded, label: 'Tirar foto', onTap: () => _pick(video: false, source: ImageSource.camera))),
            const SizedBox(width: 10),
            Expanded(child: _CaptureButton(icon: Icons.videocam_rounded, label: 'Gravar vídeo', onTap: () => _pick(video: true, source: ImageSource.camera))),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _CaptureButton(icon: Icons.photo_library_outlined, label: 'Foto da galeria', outlined: true, onTap: () => _pick(video: false, source: ImageSource.gallery))),
            const SizedBox(width: 10),
            Expanded(child: _CaptureButton(icon: Icons.video_library_outlined, label: 'Vídeo da galeria', outlined: true, onTap: () => _pick(video: true, source: ImageSource.gallery))),
          ],
        ),
        const SizedBox(height: 20),
        if (_media.isEmpty)
          const _InfoCard(
            icon: Icons.tips_and_updates_outlined,
            text: 'Dica: mostre os lugares onde o visitante vai ficar (varanda, cozinha, quintal) e o que você produz (queijaria, horta, curral).',
          )
        else ...[
          _Label('Enviados (${_uploaded.length}/${_media.length})'),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: _media.map(_buildMediaTile).toList(),
          ),
        ],
      ],
      bottom: _PrimaryButton(
        label: uploading ? 'Enviando arquivos...' : 'Analisar com IA',
        icon: Icons.auto_awesome_rounded,
        onPressed: !uploading && _uploaded.isNotEmpty ? _analyze : null,
      ),
    );
  }

  Widget _buildMediaTile(_MediaItem m) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (m.previewBytes != null)
            Image.memory(m.previewBytes!, fit: BoxFit.cover)
          else
            Container(color: RaizTurTheme.cardDark, child: const Icon(Icons.play_circle_fill_rounded, color: Colors.white70, size: 34)),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              color: Colors.black54,
              child: Text(m.area, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700)),
            ),
          ),
          if (m.uploading) Container(color: Colors.white54, child: const Center(child: CircularProgressIndicator(strokeWidth: 2.5))),
          if (m.error != null)
            Container(
              color: Colors.red.withValues(alpha: 0.75),
              padding: const EdgeInsets.all(6),
              child: Center(child: Text(m.error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 10))),
            ),
          Positioned(
            top: 2,
            right: 2,
            child: InkWell(
              onTap: () => setState(() => _media.remove(m)),
              child: const CircleAvatar(radius: 11, backgroundColor: Colors.black54, child: Icon(Icons.close_rounded, size: 14, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  // Carregando ------------------------------------------------

  Widget _buildLoading(String title, List<String> tips) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: const BoxDecoration(color: RaizTurTheme.mintLight, shape: BoxShape.circle),
              child: const Icon(Icons.auto_awesome_rounded, color: RaizTurTheme.forestGreen, size: 36),
            ),
            const SizedBox(height: 22),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: RaizTurTheme.darkForest)),
            const SizedBox(height: 10),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Text(
                tips[_tipIndex % tips.length],
                key: ValueKey(_tipIndex),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13.5, color: RaizTurTheme.textMuted),
              ),
            ),
            const SizedBox(height: 22),
            const SizedBox(width: 180, child: LinearProgressIndicator(minHeight: 4, color: RaizTurTheme.forestGreen, backgroundColor: RaizTurTheme.mintLight)),
            const SizedBox(height: 14),
            const Text('Isso pode levar até 1 minuto.', style: TextStyle(fontSize: 12, color: RaizTurTheme.textMuted)),
          ],
        ),
      ),
    );
  }

  // Passo 3 ---------------------------------------------------

  Widget _buildConcepts() {
    final a = (_product?['analysis'] as Map?)?.cast<String, dynamic>() ?? {};
    final maturity = (a['maturity'] as Map?)?.cast<String, dynamic>() ?? {};
    final spaces = (a['spaces'] as List?) ?? [];
    final production = (a['associatedProduction'] as List?) ?? [];
    final concepts = (a['concepts'] as List?) ?? [];

    return _page(
      stepNumber: 3,
      title: 'Ideias de produto para você',
      subtitle: a['propertySummary']?.toString() ?? 'Veja o que a IA encontrou na sua propriedade.',
      onBack: () => setState(() => _step = _Step.media),
      children: [
        _MaturityCard(maturity: maturity),
        const SizedBox(height: 16),
        if (spaces.isNotEmpty) ...[
          const _Label('Espaços encontrados'),
          Wrap(spacing: 6, runSpacing: 6, children: spaces.map((s) => _Tag(icon: Icons.place_outlined, label: (s as Map)['name'].toString())).toList()),
          const SizedBox(height: 14),
        ],
        if (production.isNotEmpty) ...[
          const _Label('Produção que vira experiência'),
          ...production.map((p) {
            final m = (p as Map).cast<String, dynamic>();
            return _BulletRow(icon: Icons.eco_outlined, title: m['name']?.toString() ?? '', text: m['howToUse']?.toString() ?? '');
          }),
          const SizedBox(height: 14),
        ],
        const _Label('Escolha uma ideia para ver como ficaria'),
        ...concepts.map((c) => _ConceptCard(concept: (c as Map).cast<String, dynamic>(), spaces: spaces, onChoose: () => _visualize(c['id'].toString()))),
      ],
    );
  }

  // Passo 4 ---------------------------------------------------

  Widget _buildResult() {
    final a = (_product?['analysis'] as Map?)?.cast<String, dynamic>() ?? {};
    final vis = (_product?['visualization'] as Map?)?.cast<String, dynamic>() ?? {};
    final concept = ((a['concepts'] as List?) ?? []).cast<Map>().firstWhere((c) => c['id'] == vis['conceptId'], orElse: () => {}).cast<String, dynamic>();
    final spaces = ((vis['spaces'] as List?) ?? []).cast<Map>();
    final essMax = (vis['essentialMax'] as num?)?.toDouble() ?? 0;
    final missingImages = spaces.any((s) => s['afterMediaId'] == null);

    return _page(
      stepNumber: 4,
      title: concept['title']?.toString() ?? 'Seu produto formatado',
      subtitle: concept['pitch']?.toString() ?? '',
      onBack: () => setState(() => _step = _Step.concepts),
      children: [
        _InvestmentCard(vis: vis),
        if (missingImages) ...[
          const SizedBox(height: 12),
          const _InfoCard(
            icon: Icons.image_not_supported_outlined,
            text: 'A imagem do "depois" não pôde ser gerada agora. Veja abaixo a descrição de como o espaço fica e o que investir.',
          ),
        ],
        const SizedBox(height: 18),
        ...spaces.map((s) => _SpaceResultCard(space: s.cast<String, dynamic>())),
        const SizedBox(height: 4),
        Text(vis['notes']?.toString() ?? '', style: const TextStyle(fontSize: 12, height: 1.4, color: RaizTurTheme.textMuted)),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: _restart,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Formatar outro produto'),
          style: OutlinedButton.styleFrom(
            foregroundColor: RaizTurTheme.forestGreen,
            minimumSize: const Size.fromHeight(46),
            side: const BorderSide(color: RaizTurTheme.borderMedium),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ],
      bottom: _PrimaryButton(
        label: essMax > 0 ? 'Simular crédito de ${_money(essMax)}' : 'Simular crédito',
        icon: Icons.account_balance_wallet_rounded,
        onPressed: () => _simulateCredit(essMax > 0 ? essMax : 20000),
      ),
    );
  }
}

// -------------------------------------------------------------
// Componentes
// -------------------------------------------------------------

String _money(num v) {
  final s = v.round().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return 'R\$ $buf';
}

String _range(num? min, num? max) {
  if (min == null && max == null) return '-';
  if (min == max || max == null) return _money(min ?? 0);
  return '${_money(min ?? 0)} a ${_money(max)}';
}

class _StepBar extends StatelessWidget {
  final int current;
  const _StepBar({required this.current});

  @override
  Widget build(BuildContext context) {
    const labels = ['Negócio', 'Propriedade', 'Ideias', 'Como fica'];
    return Row(
      children: List.generate(4, (i) {
        final active = i + 1 <= current;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i < 3 ? 6 : 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(height: 4, decoration: BoxDecoration(color: active ? RaizTurTheme.forestGreen : RaizTurTheme.borderLight, borderRadius: BorderRadius.circular(2))),
                const SizedBox(height: 4),
                Text(labels[i], style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: active ? RaizTurTheme.forestGreen : RaizTurTheme.textMuted)),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(text, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: RaizTurTheme.textDark)),
      );
}

class _Choice extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _Choice({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? RaizTurTheme.forestGreen : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: selected ? RaizTurTheme.forestGreen : RaizTurTheme.borderMedium),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: selected ? Colors.white : RaizTurTheme.textDark)),
        ),
      ),
    );
  }
}

class _Input extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  const _Input({required this.controller, required this.hint, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        isDense: true,
        filled: true,
        fillColor: const Color(0xFFF7FAF8),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: RaizTurTheme.borderLight)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: RaizTurTheme.borderLight)),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  const _PrimaryButton({required this.label, required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 19),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
      style: FilledButton.styleFrom(
        backgroundColor: RaizTurTheme.forestGreen,
        disabledBackgroundColor: RaizTurTheme.borderLight,
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

class _CaptureButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool outlined;
  const _CaptureButton({required this.icon, required this.label, required this.onTap, this.outlined = false});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: outlined ? Colors.white : RaizTurTheme.mintLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: outlined ? RaizTurTheme.borderMedium : RaizTurTheme.mintLight),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: outlined ? 11 : 16),
          child: Column(
            children: [
              Icon(icon, color: RaizTurTheme.forestGreen, size: outlined ? 20 : 26),
              const SizedBox(height: 4),
              Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: RaizTurTheme.forestGreen)),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoCard({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: RaizTurTheme.amberLight, borderRadius: BorderRadius.circular(14)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: const Color(0xFF8A6500)),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12.5, height: 1.4, color: Color(0xFF5C4500)))),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFFFDECEA), borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: Color(0xFFB3261E), size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(message, style: const TextStyle(fontSize: 12.5, color: Color(0xFF8C1D18)))),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Tag({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: RaizTurTheme.mintLight, borderRadius: BorderRadius.circular(16)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: RaizTurTheme.forestGreen),
          const SizedBox(width: 4),
          Flexible(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: RaizTurTheme.forestGreen)),
          ),
        ],
      ),
    );
  }
}

class _BulletRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;
  const _BulletRow({required this.icon, required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: RaizTurTheme.forestGreen),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: '$title  ', style: const TextStyle(fontWeight: FontWeight.w800, color: RaizTurTheme.textDark)),
                TextSpan(text: text, style: const TextStyle(color: RaizTurTheme.textMuted)),
              ]),
              style: const TextStyle(fontSize: 13, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}

class _MaturityCard extends StatelessWidget {
  final Map<String, dynamic> maturity;
  const _MaturityCard({required this.maturity});

  @override
  Widget build(BuildContext context) {
    const labels = {'iniciante': 'Começando', 'em_estruturacao': 'Em estruturação', 'pronto': 'Pronto para vender'};
    const steps = {'iniciante': 1, 'em_estruturacao': 2, 'pronto': 3};
    final level = maturity['level']?.toString() ?? 'iniciante';
    final strengths = ((maturity['strengths'] as List?) ?? []).map((e) => e.toString()).toList();
    final gaps = ((maturity['gaps'] as List?) ?? []).map((e) => e.toString()).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: RaizTurTheme.borderLight)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('SEU NEGÓCIO HOJE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.6, color: RaizTurTheme.textMuted)),
              const Spacer(),
              ...List.generate(3, (i) => Container(
                    width: 18,
                    height: 6,
                    margin: const EdgeInsets.only(left: 3),
                    decoration: BoxDecoration(color: i < (steps[level] ?? 1) ? RaizTurTheme.amberGold : RaizTurTheme.borderLight, borderRadius: BorderRadius.circular(3)),
                  )),
            ],
          ),
          const SizedBox(height: 6),
          Text(labels[level] ?? level, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: RaizTurTheme.darkForest)),
          const SizedBox(height: 4),
          Text(maturity['summary']?.toString() ?? '', style: const TextStyle(fontSize: 13, height: 1.4, color: RaizTurTheme.textMuted)),
          if (strengths.isNotEmpty || gaps.isNotEmpty) const SizedBox(height: 12),
          ...strengths.map((s) => _check(Icons.check_circle_rounded, RaizTurTheme.forestGreen, s)),
          ...gaps.map((g) => _check(Icons.radio_button_unchecked_rounded, const Color(0xFFB07A00), g)),
        ],
      ),
    );
  }

  Widget _check(IconData icon, Color color, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 8),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 12.5, height: 1.35, color: RaizTurTheme.textDark))),
          ],
        ),
      );
}

class _ConceptCard extends StatelessWidget {
  final Map<String, dynamic> concept;
  final List spaces;
  final VoidCallback onChoose;
  const _ConceptCard({required this.concept, required this.spaces, required this.onChoose});

  @override
  Widget build(BuildContext context) {
    final wow = ((concept['wowMoments'] as List?) ?? []).map((e) => e.toString()).toList();
    final spaceNames = spaces
        .where((s) => ((concept['spaceIds'] as List?) ?? []).contains((s as Map)['id']))
        .map((s) => (s as Map)['name'].toString())
        .toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: RaizTurTheme.borderLight)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text((concept['segment'] ?? '').toString().toUpperCase(), style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 0.6, color: RaizTurTheme.forestGreen)),
          const SizedBox(height: 4),
          Text(concept['title']?.toString() ?? '', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: RaizTurTheme.darkForest)),
          const SizedBox(height: 6),
          Text(concept['pitch']?.toString() ?? '', style: const TextStyle(fontSize: 13, height: 1.4, color: RaizTurTheme.textMuted)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (concept['durationHours'] != null) _Tag(icon: Icons.schedule_rounded, label: '${concept['durationHours']} h'),
              if (concept['groupMax'] != null) _Tag(icon: Icons.groups_rounded, label: '${concept['groupMin'] ?? 1} a ${concept['groupMax']} pessoas'),
              if (concept['ticketMin'] != null) _Tag(icon: Icons.sell_outlined, label: '${_range(concept['ticketMin'], concept['ticketMax'])} /pessoa'),
            ],
          ),
          if (concept['audience'] != null) ...[
            const SizedBox(height: 10),
            _BulletRow(icon: Icons.person_outline_rounded, title: 'Para quem', text: concept['audience'].toString()),
          ],
          if (spaceNames.isNotEmpty) _BulletRow(icon: Icons.place_outlined, title: 'Onde', text: spaceNames.join(', ')),
          ...wow.map((w) => _BulletRow(icon: Icons.auto_awesome_outlined, title: 'Momento uau', text: w)),
          const SizedBox(height: 4),
          _PrimaryButton(label: 'Ver como ficaria', icon: Icons.visibility_outlined, onPressed: onChoose),
        ],
      ),
    );
  }
}

class _InvestmentCard extends StatelessWidget {
  final Map<String, dynamic> vis;
  const _InvestmentCard({required this.vis});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: RaizTurTheme.cardDark, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('PARA COMEÇAR A VENDER', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.6, color: Colors.white70)),
          const SizedBox(height: 4),
          Text(_range(vis['essentialMin'], vis['essentialMax']), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 10),
          Text('Com todas as melhorias: ${_range(vis['totalMin'], vis['totalMax'])}', style: const TextStyle(fontSize: 12.5, color: Colors.white70)),
        ],
      ),
    );
  }
}

class _SpaceResultCard extends StatefulWidget {
  final Map<String, dynamic> space;
  const _SpaceResultCard({required this.space});

  @override
  State<_SpaceResultCard> createState() => _SpaceResultCardState();
}

class _SpaceResultCardState extends State<_SpaceResultCard> {
  bool _showAfter = true;

  @override
  Widget build(BuildContext context) {
    final s = widget.space;
    final afterId = s['afterMediaId'] as String?;
    final beforeId = s['beforeMediaId'] as String?;
    final beforeIsPhoto = s['beforeKind'] == 'photo';
    final items = ((s['items'] as List?) ?? []).cast<Map>();
    final showingAfter = _showAfter && afterId != null;
    final imageId = showingAfter ? afterId : (beforeIsPhoto ? beforeId : null);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: RaizTurTheme.borderLight)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 4 / 3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (imageId != null)
                  Image.network(
                    ApiService.mediaUrl(imageId),
                    fit: BoxFit.cover,
                    loadingBuilder: (c, child, p) => p == null ? child : const Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
                    errorBuilder: (c, e, st) => const Center(child: Icon(Icons.broken_image_outlined, color: RaizTurTheme.textMuted)),
                  )
                else
                  Container(
                    color: RaizTurTheme.cardDark,
                    child: const Center(child: Icon(Icons.videocam_rounded, color: Colors.white54, size: 40)),
                  ),
                Positioned(
                  left: 10,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12)),
                    child: Text(s['name']?.toString() ?? '', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
                  ),
                ),
                if (afterId != null)
                  Positioned(
                    bottom: 10,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [_toggle('Antes', !_showAfter, () => setState(() => _showAfter = false)), _toggle('Depois', _showAfter, () => setState(() => _showAfter = true))],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('COMO FICA', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.6, color: RaizTurTheme.forestGreen)),
                const SizedBox(height: 4),
                Text(s['afterDescription']?.toString() ?? '', style: const TextStyle(fontSize: 13, height: 1.4, color: RaizTurTheme.textDark)),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Text('O QUE INVESTIR', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.6, color: RaizTurTheme.forestGreen)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(_range(s['subtotalMin'], s['subtotalMax']), textAlign: TextAlign.right, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: RaizTurTheme.darkForest)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...items.map((i) => _itemRow(i.cast<String, dynamic>())),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _toggle(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(color: active ? RaizTurTheme.forestGreen : Colors.transparent, borderRadius: BorderRadius.circular(16)),
        child: Text(label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: active ? Colors.white : RaizTurTheme.textDark)),
      ),
    );
  }

  Widget _itemRow(Map<String, dynamic> i) {
    final essential = i['priority'] != 'depois';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFFF7FAF8), borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text('${i['qty']} ${i['unit']} • ${i['name']}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: RaizTurTheme.textDark)),
              ),
              const SizedBox(width: 8),
              Text(_range(i['costMin'], i['costMax']), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: RaizTurTheme.darkForest)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(color: essential ? RaizTurTheme.mintLight : RaizTurTheme.amberLight, borderRadius: BorderRadius.circular(6)),
                child: Text(essential ? 'Essencial' : 'Pode vir depois', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: essential ? RaizTurTheme.forestGreen : const Color(0xFF8A6500))),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(i['why']?.toString() ?? '', style: const TextStyle(fontSize: 12, height: 1.35, color: RaizTurTheme.textMuted))),
            ],
          ),
        ],
      ),
    );
  }
}
