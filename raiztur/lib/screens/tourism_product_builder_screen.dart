import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/journey.dart';
import '../services/api_service.dart';
import '../navigation/flow_controller.dart';
import '../theme/raiztur_theme.dart';
import '../widgets/flow_ui.dart';
import 'credit_request_page.dart';

/// Produto IA — formatador de produto turístico, uma pergunta por tela:
/// o que produz → visitantes → tempo → investimento → cidade →
/// fotos e vídeos por área → ideias da IA → como fica + investimento.
enum _Step { produce, visitors, time, invest, city, area, capture, analyzing, concepts, visualizing, result }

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
  _Step _step = _Step.produce;
  bool _forward = true;

  // Seu negócio
  final Set<String> _produces = {};
  final TextEditingController _otherCtrl = TextEditingController();
  final TextEditingController _cityCtrl = TextEditingController();
  String _visitors = '';
  String _time = '';
  String _invest = '';

  // Mostre a propriedade
  final ImagePicker _picker = ImagePicker();
  String _area = '';
  final List<_MediaItem> _media = [];

  // Resultado
  Map<String, dynamic>? _product;
  String? _error;
  _Step? _errorRetryStep;
  String? _lastConceptId;
  Timer? _tipTimer;
  int _tipIndex = 0;

  static const _totalSteps = 8;

  static const _produceOptions = [
    ('Queijo', Icons.local_pizza_outlined),
    ('Doce caseiro', Icons.cake_outlined),
    ('Café', Icons.coffee_outlined),
    ('Cachaça', Icons.liquor_outlined),
    ('Rapadura / farinha', Icons.grain_outlined),
    ('Horta e pomar', Icons.yard_outlined),
    ('Gado / ordenha', Icons.agriculture_outlined),
    ('Artesanato', Icons.palette_outlined),
    ('Comida caseira', Icons.restaurant_outlined),
    ('Cavalos', Icons.bedroom_baby_outlined),
    ('Trilha / mata', Icons.forest_outlined),
    ('Rio / cachoeira', Icons.water_outlined),
  ];
  static const _visitorOptions = [
    ('Ainda não', 'Nunca recebi visitantes', Icons.do_not_disturb_on_outlined),
    ('Às vezes, conhecidos', 'Parentes e amigos de vez em quando', Icons.people_outline_rounded),
    ('Já recebo turistas', 'Já cobro de quem vem visitar', Icons.luggage_outlined),
  ];
  static const _timeOptions = [
    ('Fins de semana', 'Sábado e domingo', Icons.weekend_outlined),
    ('Alguns dias da semana', 'Dois ou três dias', Icons.date_range_outlined),
    ('Todos os dias', 'Posso receber sempre', Icons.calendar_month_outlined),
  ];
  static const _investOptions = [
    ('Até R\$ 10 mil', 'Começar com pouco', Icons.savings_outlined),
    ('R\$ 10 a 50 mil', 'Algumas melhorias', Icons.payments_outlined),
    ('R\$ 50 a 150 mil', 'Uma estrutura mais completa', Icons.account_balance_wallet_outlined),
    ('Preciso de crédito', 'Ainda não tenho o dinheiro', Icons.credit_card_rounded),
  ];
  static const _areaOptions = [
    ('Varanda', Icons.deck_outlined),
    ('Cozinha', Icons.kitchen_outlined),
    ('Quintal', Icons.grass_outlined),
    ('Pomar / horta', Icons.yard_outlined),
    ('Curral', Icons.agriculture_outlined),
    ('Galpão', Icons.warehouse_outlined),
    ('Quarto', Icons.bed_outlined),
    ('Mata / trilha', Icons.forest_outlined),
    ('Rio / cachoeira', Icons.water_outlined),
    ('Entrada', Icons.signpost_outlined),
  ];
  static const _analyzeTips = [
    'Olhando cada foto e vídeo da propriedade...',
    'Achando os lugares que podem receber visitantes...',
    'Vendo o que você produz e que vira passeio...',
    'Montando ideias de produto com a cara do Cerrado...',
  ];
  static const _visualizeTips = [
    'Imaginando como cada lugar fica pronto...',
    'Separando o que é essencial para começar...',
    'Calculando os custos com materiais da região...',
    'Preparando o antes e depois...',
  ];

  @override
  void initState() {
    super.initState();
    final p = widget.initialProduct;
    if (p != null && p['analysis'] != null) {
      _product = p;
      _step = p['visualization'] != null ? _Step.result : _Step.concepts;
      if (p['visualization'] != null) JourneyStore.complete('produto');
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
  // Navegação
  // -----------------------------------------------------------

  void _go(_Step s, {bool forward = true}) => setState(() {
        _forward = forward;
        _step = s;
        _error = null;
      });

  void _back() {
    const order = [_Step.produce, _Step.visitors, _Step.time, _Step.invest, _Step.city, _Step.area, _Step.capture];
    if (_step == _Step.concepts) return _go(_Step.capture, forward: false);
    if (_step == _Step.result) return _go(_Step.concepts, forward: false);
    final i = order.indexOf(_step);
    if (i > 0) {
      _go(order[i - 1], forward: false);
    } else {
      FlowNav.close(context);
    }
  }

  List<FlowAnswer> _answersUntil(_Step s) {
    final produces = [..._produces, if (_otherCtrl.text.trim().isNotEmpty) _otherCtrl.text.trim()];
    return [
      if (s.index > _Step.produce.index && produces.isNotEmpty) FlowAnswer('Produz', produces.join(', '), onEdit: () => _go(_Step.produce, forward: false)),
      if (s.index > _Step.visitors.index && _visitors.isNotEmpty) FlowAnswer('Visitantes', _visitors, onEdit: () => _go(_Step.visitors, forward: false)),
      if (s.index > _Step.time.index && _time.isNotEmpty) FlowAnswer('Tempo', _time, onEdit: () => _go(_Step.time, forward: false)),
      if (s.index > _Step.invest.index && _invest.isNotEmpty) FlowAnswer('Investimento', _invest, onEdit: () => _go(_Step.invest, forward: false)),
      if (s.index > _Step.city.index && _cityCtrl.text.trim().isNotEmpty) FlowAnswer('Cidade', _cityCtrl.text.trim(), onEdit: () => _go(_Step.city, forward: false)),
    ];
  }

  // -----------------------------------------------------------
  // Ações
  // -----------------------------------------------------------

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
    // no navegador o tipo pode vir vazio ou genérico: descobre pelo nome ou pelos bytes
    final declared = (file.mimeType ?? '').toLowerCase();
    final mime = RegExp(r'^(image|video)/').hasMatch(declared) ? declared : (_sniffMime(bytes) ?? _guessMime(file.name, video));
    final item = _MediaItem(area: _area, isVideo: video || mime.startsWith('video/'), previewBytes: video ? null : bytes);
    setState(() => _media.add(item));
    await _upload(item, bytes, mime);
  }

  Future<void> _upload(_MediaItem item, Uint8List bytes, String mime) async {
    try {
      final res = await ApiService.uploadMedia(bytes, mime);
      if (!mounted) return;
      setState(() {
        item.mediaId = res['id'];
        item.uploading = false;
        item.error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        item.error = e is ApiException ? e.message : 'Não enviou. Confira a internet e tente de novo.';
        item.uploading = false;
      });
    }
  }


  /// Tipo do arquivo pelos primeiros bytes (JPG, PNG, WEBP, HEIC, MP4, MOV).
  static String? _sniffMime(Uint8List b) {
    if (b.length < 12) return null;
    String ascii(int s, int e) => String.fromCharCodes(b.sublist(s, e));
    if (b[0] == 0xFF && b[1] == 0xD8 && b[2] == 0xFF) return 'image/jpeg';
    if (b[0] == 0x89 && b[1] == 0x50 && b[2] == 0x4E && b[3] == 0x47) return 'image/png';
    if (ascii(0, 4) == 'RIFF' && ascii(8, 12) == 'WEBP') return 'image/webp';
    if (ascii(4, 8) == 'ftyp') {
      final brand = ascii(8, 12);
      if (RegExp('heic|heix|mif1|msf1').hasMatch(brand)) return 'image/heic';
      return brand.startsWith('qt') ? 'video/quicktime' : 'video/mp4';
    }
    return null;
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
    _go(_Step.analyzing);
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
      if (!mounted) return;
      setState(() => _product = analyzed);
      _go(_Step.concepts);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _errorRetryStep = _Step.analyzing;
      });
    } finally {
      _tipTimer?.cancel();
    }
  }

  Future<void> _visualize(String conceptId) async {
    _lastConceptId = conceptId;
    _go(_Step.visualizing);
    _startTips();
    try {
      final res = await ApiService.visualizeTourismProduct(_product!['id'], conceptId);
      if (!mounted) return;
      setState(() => _product = res);
      // produto montado: conclui a etapa "Produto turístico" da trilha
      JourneyStore.complete('produto');
      _go(_Step.result);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _errorRetryStep = _Step.visualizing;
      });
    } finally {
      _tipTimer?.cancel();
    }
  }

  Future<void> _simulateCredit(double amount) async {
    final offers = await ApiService.fetchCreditOffers();
    if (!mounted || offers.isEmpty) return;
    CreditRequestPage.open(context, offers.first, initialAmount: amount);
  }

  void _restart() {
    setState(() {
      _media.clear();
      _product = null;
      _area = '';
    });
    _go(_Step.produce, forward: false);
  }

  void _toast(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg, style: const TextStyle(fontSize: 15))));

  // -----------------------------------------------------------
  // Layout
  // -----------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    FlowNav.onBack(context, () {
      if (_step == _Step.produce) return false;
      if (_step == _Step.analyzing || _step == _Step.visualizing) return true;
      _back();
      return true;
    });
    const numbers = {
      _Step.produce: 1, _Step.visitors: 2, _Step.time: 3, _Step.invest: 4, _Step.city: 5,
      _Step.area: 6, _Step.capture: 6, _Step.concepts: 7, _Step.result: 8,
    };
    final n = numbers[_step];
    FlowNav.reportStatus(context, n == null || (n == 1 && _produces.isEmpty) ? null : 'Passo $n de $_totalSteps');
    return Scaffold(
      backgroundColor: RaizTurTheme.background,
      body: SafeArea(bottom: false, child: FlowSwitcher(stepKey: '$_step${_error != null}', forward: _forward, child: _buildStep())),
    );
  }

  Widget _buildStep() {
    // Erro na IA: tela própria com tentar de novo / voltar
    if (_error != null && (_step == _Step.analyzing || _step == _Step.visualizing)) {
      return StatusView.error(
        message: _error!,
        onRetry: () => _errorRetryStep == _Step.visualizing ? _visualize(_lastConceptId!) : _analyze(),
        onBack: () => _go(_errorRetryStep == _Step.visualizing ? _Step.concepts : _Step.capture, forward: false),
      );
    }

    const activity = 'PRODUTO IA';
    switch (_step) {
      case _Step.produce:
        final hasAny = _produces.isNotEmpty || _otherCtrl.text.trim().isNotEmpty;
        return FlowStepView(
          activity: activity,
          step: 1,
          totalSteps: _totalSteps,
          title: 'O que você produz ou tem na propriedade?',
          subtitle: 'Pode marcar mais de um. A IA usa isso para criar passeios com a sua cara.',
          onBack: () => FlowNav.exit(context),
          primaryLabel: 'Continuar',
          onPrimary: hasAny ? () => _go(_Step.visitors) : null,
          children: [
            ..._produceOptions.map((o) => ChoiceCard(
                  icon: o.$2,
                  title: o.$1,
                  multi: true,
                  state: _produces.contains(o.$1) ? ChoiceState.selected : ChoiceState.normal,
                  onTap: () => setState(() => _produces.contains(o.$1) ? _produces.remove(o.$1) : _produces.add(o.$1)),
                )),
            const SizedBox(height: 4),
            const Text('Outra coisa?', style: FlowText.cardTitle),
            const SizedBox(height: 8),
            _BigInput(controller: _otherCtrl, hint: 'Ex.: festa de folia, pamonha', onChanged: (_) => setState(() {})),
          ],
        );

      case _Step.visitors:
        return _singleChoice(
          step: 2,
          title: 'Você já recebe visitantes?',
          options: _visitorOptions,
          value: _visitors,
          onSelect: (v) => _visitors = v,
          next: _Step.time,
        );

      case _Step.time:
        return _singleChoice(
          step: 3,
          title: 'Quando você pode receber visitantes?',
          options: _timeOptions,
          value: _time,
          onSelect: (v) => _time = v,
          next: _Step.invest,
        );

      case _Step.invest:
        return _singleChoice(
          step: 4,
          title: 'Quanto pode investir para começar?',
          subtitle: 'Se não tiver o dinheiro, o app mostra as linhas de crédito no final.',
          options: _investOptions,
          value: _invest,
          onSelect: (v) => _invest = v,
          next: _Step.city,
        );

      case _Step.city:
        return FlowStepView(
          activity: activity,
          step: 5,
          totalSteps: _totalSteps,
          title: 'Em que cidade fica a propriedade?',
          subtitle: 'Ajuda a IA a estimar preços da sua região. Se preferir, pule.',
          answers: _answersUntil(_Step.city),
          onBack: _back,
          primaryLabel: _cityCtrl.text.trim().isEmpty ? 'Pular esta pergunta' : 'Continuar',
          onPrimary: () => _go(_Step.area),
          children: [_BigInput(controller: _cityCtrl, hint: 'Ex.: Pirenópolis - GO', onChanged: (_) => setState(() {}))],
        );

      case _Step.area:
        final countByArea = <String, int>{};
        for (final m in _uploaded) {
          countByArea[m.area] = (countByArea[m.area] ?? 0) + 1;
        }
        return FlowStepView(
          activity: activity,
          step: 6,
          totalSteps: _totalSteps,
          title: _uploaded.isEmpty ? 'Qual lugar da propriedade você vai mostrar?' : 'Quer mostrar outro lugar?',
          subtitle: 'Escolha um lugar. Depois você tira foto ou grava um vídeo curto dele.',
          answers: _answersUntil(_Step.area),
          onBack: _back,
          primaryLabel: _uploaded.isEmpty ? null : 'Pronto, analisar com IA',
          primaryIcon: Icons.auto_awesome_rounded,
          onPrimary: _uploaded.isEmpty || _media.any((m) => m.uploading) ? null : _analyze,
          children: [
            ..._areaOptions.map((a) {
              final n = countByArea[a.$1] ?? 0;
              return ChoiceCard(
                icon: a.$2,
                title: a.$1,
                badge: n == 0 ? null : (n == 1 ? '1 enviado' : '$n enviados'),
                state: n > 0 ? ChoiceState.done : ChoiceState.normal,
                onTap: () {
                  setState(() => _area = a.$1);
                  _go(_Step.capture);
                },
              );
            }),
          ],
        );

      case _Step.capture:
        final areaItems = _media.where((m) => m.area == _area).toList();
        final uploading = _media.any((m) => m.uploading);
        return FlowStepView(
          activity: activity,
          step: 6,
          totalSteps: _totalSteps,
          title: 'Mostre: $_area',
          subtitle: 'Tire uma foto ou grave um vídeo de até 30 segundos. A imagem de como fica depois é feita só a partir de fotos.',
          answers: [
            ..._answersUntil(_Step.area),
            FlowAnswer('Lugar', _area, onEdit: () => _go(_Step.area, forward: false)),
          ],
          onBack: () => _go(_Step.area, forward: false),
          primaryLabel: uploading ? 'Enviando...' : (_uploaded.isEmpty ? 'Envie pelo menos 1 foto ou vídeo' : 'Pronto, analisar com IA'),
          primaryIcon: Icons.auto_awesome_rounded,
          onPrimary: uploading || _uploaded.isEmpty ? null : _analyze,
          children: [
            ChoiceCard(icon: Icons.photo_camera_rounded, title: 'Tirar foto', description: 'Abre a câmera do celular', onTap: () => _pick(video: false, source: ImageSource.camera)),
            ChoiceCard(icon: Icons.videocam_rounded, title: 'Gravar vídeo', description: 'Até 30 segundos', onTap: () => _pick(video: true, source: ImageSource.camera)),
            ChoiceCard(icon: Icons.photo_library_outlined, title: 'Escolher foto da galeria', onTap: () => _pick(video: false, source: ImageSource.gallery)),
            ChoiceCard(icon: Icons.video_library_outlined, title: 'Escolher vídeo da galeria', onTap: () => _pick(video: true, source: ImageSource.gallery)),
            if (areaItems.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text('Enviados deste lugar (${areaItems.where((m) => m.mediaId != null).length})', style: FlowText.cardTitle),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                children: areaItems.map(_buildMediaTile).toList(),
              ),
            ],
            const SizedBox(height: 8),
            SecondaryButton(label: 'Mostrar outro lugar', icon: Icons.add_location_alt_outlined, onPressed: () => _go(_Step.area, forward: false)),
            const SizedBox(height: 12),
            const HelpTip('Dica: mostre onde o visitante vai ficar e o que você produz. Fotos de dia, com boa luz, ajudam a IA.'),
          ],
        );

      case _Step.analyzing:
        return _buildLoading('Analisando sua propriedade', _analyzeTips);

      case _Step.concepts:
        return _buildConcepts();

      case _Step.visualizing:
        return _buildLoading('Montando o seu produto', _visualizeTips);

      case _Step.result:
        return _buildResult();
    }
  }

  Widget _singleChoice({
    required int step,
    required String title,
    String? subtitle,
    required List<(String, String, IconData)> options,
    required String value,
    required void Function(String) onSelect,
    required _Step next,
  }) {
    return FlowStepView(
      activity: 'PRODUTO IA',
      step: step,
      totalSteps: _totalSteps,
      title: title,
      subtitle: subtitle,
      answers: _answersUntil(_step),
      onBack: _back,
      children: options
          .map((o) => ChoiceCard(
                icon: o.$3,
                title: o.$1,
                description: o.$2,
                state: value == o.$1 ? ChoiceState.selected : ChoiceState.normal,
                onTap: () {
                  setState(() => onSelect(o.$1));
                  _go(next);
                },
              ))
          .toList(),
    );
  }

  Widget _buildMediaTile(_MediaItem m) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (m.previewBytes != null)
            Image.memory(m.previewBytes!, fit: BoxFit.cover)
          else
            Container(
              color: RaizTurTheme.cardDark,
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.play_circle_fill_rounded, color: Colors.white70, size: 40),
                  SizedBox(height: 4),
                  Text('Vídeo', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          if (m.uploading)
            Container(
              color: Colors.white70,
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(strokeWidth: 3),
                  SizedBox(height: 8),
                  Text('Enviando...', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          if (!m.uploading && m.mediaId != null)
            const Positioned(
              left: 6,
              top: 6,
              child: Chip(
                avatar: Icon(Icons.check_circle_rounded, color: RaizTurTheme.forestGreen, size: 18),
                label: Text('Enviado', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                visualDensity: VisualDensity.compact,
                backgroundColor: Colors.white,
              ),
            ),
          if (m.error != null)
            Container(
              color: const Color(0xEEB3261E),
              padding: const EdgeInsets.all(8),
              child: Center(child: Text(m.error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700))),
            ),
          Positioned(
            top: 4,
            right: 4,
            child: IconButton.filled(
              tooltip: 'Remover',
              onPressed: () => setState(() => _media.remove(m)),
              style: IconButton.styleFrom(backgroundColor: Colors.black54, minimumSize: const Size(44, 44)),
              icon: const Icon(Icons.delete_outline_rounded, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // Carregando ------------------------------------------------

  Widget _buildLoading(String title, List<String> tips) {
    return StatusView.loading(title: title, message: '${tips[_tipIndex % tips.length]}\n\nIsso pode levar até 1 minuto.');
  }

  // Ideias ----------------------------------------------------

  Widget _buildConcepts() {
    final a = (_product?['analysis'] as Map?)?.cast<String, dynamic>() ?? {};
    final maturity = (a['maturity'] as Map?)?.cast<String, dynamic>() ?? {};
    final spaces = (a['spaces'] as List?) ?? [];
    final production = (a['associatedProduction'] as List?) ?? [];
    final concepts = (a['concepts'] as List?) ?? [];

    return FlowStepView(
      activity: 'PRODUTO IA',
      step: 7,
      totalSteps: _totalSteps,
      title: 'Ideias de produto para você',
      subtitle: a['propertySummary']?.toString() ?? 'Veja o que a IA encontrou na sua propriedade.',
      onBack: _back,
      children: [
        if (concepts.isEmpty)
          StatusView(
            inline: true,
            icon: Icons.lightbulb_outline_rounded,
            color: RaizTurTheme.textMuted,
            title: 'A IA não achou ideias desta vez',
            message: 'Tente mostrar mais lugares da propriedade, com fotos de dia.',
            actions: [PrimaryButton(label: 'Mostrar mais lugares', icon: Icons.add_a_photo_outlined, onPressed: () => _go(_Step.area, forward: false))],
          )
        else ...[
          const Text('Escolha uma ideia para ver como fica', style: FlowText.cardTitle),
          const SizedBox(height: 10),
          ...concepts.map((c) => _ConceptCard(
                concept: (c as Map).cast<String, dynamic>(),
                spaces: spaces,
                photoIds: _media.where((m) => !m.isVideo && m.mediaId != null).map((m) => m.mediaId!).toSet(),
                onChoose: () => _visualize(c['id'].toString()),
              )),
        ],
        const SizedBox(height: 8),
        _MaturityCard(maturity: maturity),
        if (spaces.isNotEmpty || production.isNotEmpty) ...[
          const SizedBox(height: 12),
          PlainCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (spaces.isNotEmpty) ...[
                  const Text('Lugares que a IA encontrou', style: FlowText.cardTitle),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, runSpacing: 8, children: spaces.map((s) => _Tag(icon: Icons.place_outlined, label: (s as Map)['name'].toString())).toList()),
                  const SizedBox(height: 14),
                ],
                if (production.isNotEmpty) ...[
                  const Text('O que você produz e vira passeio', style: FlowText.cardTitle),
                  const SizedBox(height: 8),
                  ...production.map((p) {
                    final m = (p as Map).cast<String, dynamic>();
                    return _BulletRow(icon: Icons.eco_outlined, title: m['name']?.toString() ?? '', text: m['howToUse']?.toString() ?? '');
                  }),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  // Como fica -------------------------------------------------

  Widget _buildResult() {
    final a = (_product?['analysis'] as Map?)?.cast<String, dynamic>() ?? {};
    final vis = (_product?['visualization'] as Map?)?.cast<String, dynamic>() ?? {};
    final concept = ((a['concepts'] as List?) ?? []).cast<Map>().firstWhere((c) => c['id'] == vis['conceptId'], orElse: () => {}).cast<String, dynamic>();
    final spaces = ((vis['spaces'] as List?) ?? []).cast<Map>();
    final essMax = (vis['essentialMax'] as num?)?.toDouble() ?? 0;
    final missingImages = spaces.any((s) => s['afterMediaId'] == null);

    return FlowStepView(
      activity: 'PRODUTO IA',
      step: 8,
      totalSteps: _totalSteps,
      title: concept['title']?.toString() ?? 'Seu produto formatado',
      subtitle: concept['pitch']?.toString() ?? '',
      answers: [FlowAnswer('Ideia escolhida', concept['title']?.toString() ?? '-', onEdit: () => _go(_Step.concepts, forward: false))],
      onBack: _back,
      primaryLabel: essMax > 0 ? 'Simular crédito de ${_money(essMax)}' : 'Simular crédito',
      primaryIcon: Icons.account_balance_wallet_rounded,
      onPrimary: () => _simulateCredit(essMax > 0 ? essMax : 20000),
      children: [
        _InvestmentCard(vis: vis),
        if (missingImages) ...[
          const SizedBox(height: 4),
          const HelpTip('A imagem de "depois" não pôde ser gerada agora. Abaixo está a descrição de como cada lugar fica e o que investir.', icon: Icons.image_not_supported_outlined),
        ],
        const SizedBox(height: 14),
        ...spaces.map((s) => _SpaceResultCard(space: s.cast<String, dynamic>())),
        const SizedBox(height: 4),
        Text(vis['notes']?.toString() ?? '', style: FlowText.cardText),
        const SizedBox(height: 18),
        SecondaryButton(label: 'Formatar outro produto', icon: Icons.refresh_rounded, onPressed: _restart),
      ],
    );
  }
}

class _BigInput extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  const _BigInput({required this.controller, required this.hint, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: const TextStyle(fontSize: 17),
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFF6F9F7),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: RaizTurTheme.borderMedium)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: RaizTurTheme.borderMedium)),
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
          Icon(icon, size: 17, color: RaizTurTheme.forestGreen),
          const SizedBox(width: 4),
          Flexible(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: RaizTurTheme.forestGreen)),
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
              style: const TextStyle(fontSize: 15.5, height: 1.35),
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
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF5EE),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'SEU NEGÓCIO HOJE',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF105B2C)),
                ),
              ),
              const Spacer(),
              ...List.generate(3, (i) => Container(
                    width: 16,
                    height: 5,
                    margin: const EdgeInsets.only(left: 3),
                    decoration: BoxDecoration(
                      color: i < (steps[level] ?? 1) ? const Color(0xFF105B2C) : const Color(0xFFDFE8E0),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  )),
            ],
          ),
          const SizedBox(height: 8),
          Text(labels[level] ?? level, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF133625))),
          const SizedBox(height: 3),
          Text(maturity['summary']?.toString() ?? '', style: const TextStyle(fontSize: 13, height: 1.35, color: Color(0xFF718078))),
          if (strengths.isNotEmpty || gaps.isNotEmpty) const SizedBox(height: 10),
          ...strengths.map((s) => _check(Icons.check_circle_rounded, const Color(0xFF105B2C), s)),
          ...gaps.map((g) => _check(Icons.radio_button_unchecked_rounded, const Color(0xFFB07A00), g)),
        ],
      ),
    );
  }

  Widget _check(IconData icon, Color color, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 7),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 13, height: 1.3, color: Color(0xFF133625)))),
          ],
        ),
      );
}

class _ConceptCard extends StatelessWidget {
  final Map<String, dynamic> concept;
  final List spaces;

  /// Fotos enviadas (vídeos não entram: o depois é feito só a partir de fotos)
  final Set<String> photoIds;
  final VoidCallback onChoose;
  const _ConceptCard({required this.concept, required this.spaces, required this.photoIds, required this.onChoose});

  @override
  Widget build(BuildContext context) {
    final wow = ((concept['wowMoments'] as List?) ?? []).map((e) => e.toString()).toList();
    final spaceNames = spaces
        .where((s) => ((concept['spaceIds'] as List?) ?? []).contains((s as Map)['id']))
        .map((s) => (s as Map)['name'].toString())
        .toList();
    // primeira foto dos lugares desta ideia: o "antes"
    final conceptSpaces = spaces.where((s) => ((concept['spaceIds'] as List?) ?? []).contains((s as Map)['id']));
    final beforeId = conceptSpaces
        .expand((s) => (((s as Map)['mediaIds'] as List?) ?? []).map((e) => e.toString()))
        .where(photoIds.contains)
        .firstOrNull;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // antes (sua foto) × depois (a IA cria ao escolher esta ideia)
          if (beforeId != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _BeforeAfter(beforeId: beforeId, afterId: null, pendingText: 'A IA cria como fica ao escolher esta ideia'),
            ),
            const SizedBox(height: 12),
          ],
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF5EE),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              (concept['segment'] ?? '').toString().toUpperCase(),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF105B2C)),
            ),
          ),
          const SizedBox(height: 6),
          Text(concept['title']?.toString() ?? '', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF133625))),
          const SizedBox(height: 4),
          Text(concept['pitch']?.toString() ?? '', style: const TextStyle(fontSize: 13, height: 1.35, color: Color(0xFF718078))),
          const SizedBox(height: 10),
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
            const SizedBox(height: 8),
            _BulletRow(icon: Icons.person_outline_rounded, title: 'Para quem', text: concept['audience'].toString()),
          ],
          if (spaceNames.isNotEmpty) _BulletRow(icon: Icons.place_outlined, title: 'Onde', text: spaceNames.join(', ')),
          ...wow.map((w) => _BulletRow(icon: Icons.auto_awesome_outlined, title: 'Momento uau', text: w)),
          const SizedBox(height: 8),
          PrimaryButton(label: 'Escolher esta ideia', icon: Icons.visibility_outlined, onPressed: onChoose),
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
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF5EE),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'PARA COMEÇAR A VENDER',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF105B2C)),
            ),
          ),
          const SizedBox(height: 6),
          Text(_range(vis['essentialMin'], vis['essentialMax']), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF105B2C))),
          const SizedBox(height: 4),
          Text('Com todas as melhorias: ${_range(vis['totalMin'], vis['totalMax'])}', style: const TextStyle(fontSize: 12.5, color: Color(0xFF718078))),
        ],
      ),
    );
  }
}

class _SpaceResultCard extends StatelessWidget {
  final Map<String, dynamic> space;
  const _SpaceResultCard({required this.space});

  @override
  Widget build(BuildContext context) {
    final s = space;
    final afterId = s['afterMediaId'] as String?;
    final beforeId = s['beforeMediaId'] as String?;
    final beforeIsPhoto = s['beforeKind'] == 'photo';
    final items = ((s['items'] as List?) ?? []).cast<Map>();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // antes (foto real) × depois (imagem criada pela IA), lado a lado
          _BeforeAfter(
            title: s['name']?.toString(),
            beforeId: beforeIsPhoto ? beforeId : null,
            afterId: afterId,
            pendingIsInfo: true,
            pendingText: beforeIsPhoto ? 'A imagem não ficou pronta desta vez' : 'A IA cria o depois só a partir de fotos',
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('COMO FICA', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, letterSpacing: 0.6, color: RaizTurTheme.forestGreen)),
                const SizedBox(height: 4),
                Text(s['afterDescription']?.toString() ?? '', style: const TextStyle(fontSize: 15.5, height: 1.4, color: RaizTurTheme.textDark)),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Text('O QUE INVESTIR', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, letterSpacing: 0.6, color: RaizTurTheme.forestGreen)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(_range(s['subtotalMin'], s['subtotalMax']), textAlign: TextAlign.right, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: RaizTurTheme.darkForest)),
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
                child: Text('${i['qty']} ${i['unit']} • ${i['name']}', style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: RaizTurTheme.textDark)),
              ),
              const SizedBox(width: 8),
              Text(_range(i['costMin'], i['costMax']), style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: RaizTurTheme.darkForest)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(color: essential ? RaizTurTheme.mintLight : RaizTurTheme.amberLight, borderRadius: BorderRadius.circular(6)),
                child: Text(essential ? 'Essencial' : 'Pode vir depois', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: essential ? RaizTurTheme.forestGreen : const Color(0xFF8A6500))),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(i['why']?.toString() ?? '', style: const TextStyle(fontSize: 14.5, height: 1.35, color: RaizTurTheme.textMuted))),
            ],
          ),
        ],
      ),
    );
  }
}

/// Antes × depois lado a lado, em molduras inclinadas com contorno lima
/// (como nas peças da Raiztur). O "depois" é a imagem criada pela IA a
/// partir da foto real; sem ela ainda, mostra o que vai acontecer.
class _BeforeAfter extends StatelessWidget {
  final String? beforeId;
  final String? afterId;
  final String? title;

  /// Texto do quadro do depois enquanto a IA ainda não criou a imagem
  final String pendingText;
  final bool pendingIsInfo;

  const _BeforeAfter({required this.beforeId, required this.afterId, this.title, required this.pendingText, this.pendingIsInfo = false});

  static const _lime = Color(0xFFC6EC2C);

  Widget _photo(String id) => Image.network(
        ApiService.mediaUrl(id),
        headers: ApiService.authHeaders,
        fit: BoxFit.cover,
        loadingBuilder: (c, child, p) => p == null ? child : const Center(child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white70)),
        errorBuilder: (c, e, st) => const Center(child: Icon(Icons.broken_image_outlined, color: Colors.white54)),
      );

  Widget _frame({required String label, required bool ai, required double angle, required Widget child}) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _lime, width: 3),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 14, offset: const Offset(0, 6))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                child,
                Positioned(
                  left: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(color: ai ? _lime : Colors.black.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(8)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      if (ai) ...[const Icon(Icons.auto_awesome_rounded, size: 11, color: Color(0xFF0B3D22)), const SizedBox(width: 3)],
                      Text(label, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, letterSpacing: 0.4, color: ai ? const Color(0xFF0B3D22) : Colors.white)),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final before = beforeId == null
        ? Container(color: const Color(0xFF1A3B2A), child: const Center(child: Icon(Icons.videocam_rounded, color: Colors.white54, size: 30)))
        : _photo(beforeId!);
    final after = afterId != null
        ? _photo(afterId!)
        : Container(
            color: const Color(0xFF1A3B2A),
            padding: const EdgeInsets.all(8),
            // encolhe o texto em telas estreitas em vez de estourar o quadro
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(pendingIsInfo ? Icons.info_outline_rounded : Icons.auto_awesome_rounded, color: _lime, size: 24),
                const SizedBox(height: 6),
                SizedBox(
                  width: 130,
                  child: Text(pendingText, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11.5, height: 1.25, fontWeight: FontWeight.w700, color: Colors.white)),
                ),
              ]),
            ),
          );

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [Color(0xFF0E4A2A), Color(0xFF062A17)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(title!, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white)),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(child: _frame(label: 'ANTES', ai: false, angle: -0.035, child: before)),
              const SizedBox(width: 12),
              Expanded(child: _frame(label: 'DEPOIS · IA', ai: true, angle: 0.035, child: after)),
            ],
          ),
        ],
      ),
    );
  }
}
