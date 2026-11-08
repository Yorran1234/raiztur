import 'package:flutter/material.dart';

import '../models/demo_persona.dart';
import '../models/property_profile.dart';
import '../navigation/flow_controller.dart';
import '../theme/raiztur_theme.dart';
import '../widgets/flow_ui.dart';
import 'fama_plan_screen.dart';

/// Aba Pousada: o que você quer fazer? → quartos, adicionar quarto,
/// números da pousada, atividades ou trocar de propriedade.
class PropertyManagementScreen extends StatefulWidget {
  const PropertyManagementScreen({super.key});

  @override
  State<PropertyManagementScreen> createState() => _PropertyManagementScreenState();
}

enum _View { home, rooms, addType, addName, addPrice, addAvailable, addReview, addDone, numbers, activities, switchProperty }

class _PropertyManagementScreenState extends State<PropertyManagementScreen> {
  late final List<PropertyProfile> _properties = List.from(initialMockProperties);
  int get _selected => PropertySelection.index.value;
  set _selected(int v) => PropertySelection.index.value = v;
  _View _view = _View.home;
  bool _forward = true;

  /// Quartos de cada propriedade (mantidos ao trocar de propriedade)
  final Map<String, List<Map<String, dynamic>>> _roomsByProperty = {};

  // Novo quarto
  String _newType = '';
  final _newNameCtrl = TextEditingController();
  double? _newPrice;
  bool? _newAvailable;

  PropertyProfile get p => _properties[_selected];

  List<Map<String, dynamic>> get _rooms => _roomsByProperty.putIfAbsent(p.id, () => [
        // Chalés previstos no plano do EcoPark Fama (projeção, ainda não construídos)
        {
          'title': 'Chalé do Lago',
          'price': 280.0,
          'status': 'Previsto no plano',
          'isAvailable': false,
          'image': 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=600&q=80',
        },
        {
          'title': 'Chalé da Cachoeira',
          'price': 280.0,
          'status': 'Previsto no plano',
          'isAvailable': false,
          'image': 'https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=600&q=80',
        },
        {
          'title': 'Chalé Família',
          'price': 320.0,
          'status': 'Previsto no plano',
          'isAvailable': false,
          'image': 'https://images.unsplash.com/photo-1540518614846-7ede433c4550?auto=format&fit=crop&w=600&q=80',
        },
      ]);

  void _go(_View v, {bool forward = true}) => setState(() {
        _forward = forward;
        _view = v;
      });

  void _back() {
    switch (_view) {
      case _View.home:
        break;
      case _View.addType:
        _go(_View.home, forward: false);
      case _View.addName:
        _go(_View.addType, forward: false);
      case _View.addPrice:
        _go(_View.addName, forward: false);
      case _View.addAvailable:
        _go(_View.addPrice, forward: false);
      case _View.addReview:
        _go(_View.addAvailable, forward: false);
      default:
        _go(_View.home, forward: false);
    }
  }

  void _startAddRoom() {
    _newType = '';
    _newNameCtrl.clear();
    _newPrice = null;
    _newAvailable = null;
    _go(_View.addType);
  }

  void _saveRoom() {
    setState(() => _rooms.add({
          'title': _newNameCtrl.text.trim(),
          'price': _newPrice!,
          'status': 'Novo',
          'isAvailable': _newAvailable!,
          'image': null,
        }));
    _go(_View.addDone);
  }

  @override
  void initState() {
    super.initState();
    PropertySelection.index.addListener(_onPropertyChanged);
  }

  void _onPropertyChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    PropertySelection.index.removeListener(_onPropertyChanged);
    _newNameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    FlowNav.onBack(context, () {
      if (_view == _View.home) return false;
      _back();
      return true;
    });
    FlowNav.reportStatus(context, switch (_view) {
      _View.addType || _View.addName || _View.addPrice || _View.addAvailable || _View.addReview => 'Novo quarto (passo ${_view.index - _View.addType.index + 1} de 5)',
      _ => null,
    });
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(bottom: false, child: FlowSwitcher(stepKey: '$_view$_selected', forward: _forward, child: _build())),
    );
  }

  List<FlowAnswer> get _newAnswers => [
        if (_newType.isNotEmpty && _view.index > _View.addType.index) FlowAnswer('Tipo', _newType, onEdit: () => _go(_View.addType, forward: false)),
        if (_newNameCtrl.text.trim().isNotEmpty && _view.index > _View.addName.index) FlowAnswer('Nome', _newNameCtrl.text.trim(), onEdit: () => _go(_View.addName, forward: false)),
        if (_newPrice != null && _view.index > _View.addPrice.index) FlowAnswer('Diária', formatReais(_newPrice!), onEdit: () => _go(_View.addPrice, forward: false)),
        if (_newAvailable != null && _view.index > _View.addAvailable.index)
          FlowAnswer('Situação', _newAvailable! ? 'Recebendo hóspedes' : 'Fechado por enquanto', onEdit: () => _go(_View.addAvailable, forward: false)),
      ];

  Widget _build() {
    switch (_view) {
      case _View.home:
        return _buildHome();
      case _View.rooms:
        return _buildRooms();
      case _View.numbers:
        return _buildNumbers();
      case _View.activities:
        return _buildActivities();
      case _View.switchProperty:
        return _buildSwitch();
      case _View.addType:
        return FlowStepView(
          activity: 'NOVO QUARTO',
          step: 1,
          totalSteps: 5,
          title: 'Que tipo de acomodação é?',
          onBack: _back,
          children: [
            for (final t in const [('Quarto', Icons.bed_outlined), ('Chalé', Icons.cottage_outlined), ('Suíte', Icons.king_bed_outlined), ('Barraca / camping', Icons.holiday_village_outlined)])
              ChoiceCard(
                icon: t.$2,
                title: t.$1,
                state: _newType == t.$1 ? ChoiceState.selected : ChoiceState.normal,
                onTap: () {
                  setState(() {
                    _newType = t.$1;
                    if (_newNameCtrl.text.trim().isEmpty) _newNameCtrl.text = '${t.$1} ${_rooms.length + 1}';
                  });
                  _go(_View.addName);
                },
              ),
          ],
        );
      case _View.addName:
        return FlowStepView(
          activity: 'NOVO QUARTO',
          step: 2,
          totalSteps: 5,
          title: 'Que nome o hóspede vai ver?',
          subtitle: 'Um nome simples e bonito. Ex.: Chalé do Pequi.',
          answers: _newAnswers,
          onBack: _back,
          primaryLabel: 'Continuar',
          onPrimary: _newNameCtrl.text.trim().isEmpty ? null : () => _go(_View.addPrice),
          children: [
            TextField(
              controller: _newNameCtrl,
              autofocus: true,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(fontSize: 18),
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFFF6F9F7),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: RaizTurTheme.borderMedium)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: RaizTurTheme.borderMedium)),
              ),
            ),
          ],
        );
      case _View.addPrice:
        final today = (p.currentDailyRate / 10).round() * 10.0;
        final projected = (p.projectedDailyRate / 10).round() * 10.0;
        final middle = ((p.currentDailyRate + p.projectedDailyRate) / 20).round() * 10.0;
        final prices = <double>{today, middle, projected}.toList();
        return FlowStepView(
          activity: 'NOVO QUARTO',
          step: 3,
          totalSteps: 5,
          title: 'Quanto vai cobrar por noite?',
          subtitle: 'Valores com base nas diárias da sua pousada.',
          answers: _newAnswers,
          onBack: _back,
          children: [
            for (final v in prices)
              ChoiceCard(
                icon: Icons.sell_outlined,
                title: '${formatReais(v)} por noite',
                description: v == today ? 'Igual à sua diária de hoje' : (v == projected ? 'Diária projetada com melhorias' : 'Meio-termo'),
                state: _newPrice == v ? ChoiceState.selected : ChoiceState.normal,
                onTap: () {
                  setState(() => _newPrice = v);
                  _go(_View.addAvailable);
                },
              ),
          ],
        );
      case _View.addAvailable:
        return FlowStepView(
          activity: 'NOVO QUARTO',
          step: 4,
          totalSteps: 5,
          title: 'Já pode receber hóspedes?',
          answers: _newAnswers,
          onBack: _back,
          children: [
            ChoiceCard(
              icon: Icons.check_circle_outline_rounded,
              title: 'Sim, já está pronto',
              description: 'Aparece como aberto para hóspedes',
              state: _newAvailable == true ? ChoiceState.selected : ChoiceState.normal,
              onTap: () {
                setState(() => _newAvailable = true);
                _go(_View.addReview);
              },
            ),
            ChoiceCard(
              icon: Icons.construction_rounded,
              title: 'Ainda não',
              description: 'Fica fechado até você abrir',
              state: _newAvailable == false ? ChoiceState.selected : ChoiceState.normal,
              onTap: () {
                setState(() => _newAvailable = false);
                _go(_View.addReview);
              },
            ),
          ],
        );
      case _View.addReview:
        return FlowStepView(
          activity: 'NOVO QUARTO',
          step: 5,
          totalSteps: 5,
          title: 'Confira o novo quarto',
          subtitle: 'Toque em "Alterar" para corrigir alguma coisa.',
          answers: _newAnswers,
          onBack: _back,
          primaryLabel: 'Adicionar quarto',
          primaryIcon: Icons.check_rounded,
          onPrimary: _saveRoom,
        );
      case _View.addDone:
        return StatusView(
          icon: Icons.check_circle_rounded,
          title: 'Quarto adicionado!',
          message: '${_newNameCtrl.text.trim()} já aparece na lista de quartos de ${p.name}.',
          actions: [
            PrimaryButton(label: 'Ver meus quartos', icon: Icons.bed_outlined, onPressed: () => _go(_View.rooms)),
            const SizedBox(height: 10),
            SecondaryButton(label: 'Voltar ao início', icon: Icons.home_outlined, onPressed: () => _go(_View.home, forward: false)),
          ],
        );
    }
  }

  Widget _buildHome() {
    final open = _rooms.where((r) => r['isAvailable'] == true).length;
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Bom dia' : (hour < 18 ? 'Boa tarde' : 'Boa noite');
    return FlowStepView(
      activity: 'MINHA POUSADA',
      title: '$greeting, ${p.producerName.split(' ').first}',
      onBack: () => FlowNav.exit(context),
      backLabel: 'Início',
      children: [
              _propertyCard(),
              const SizedBox(height: 6),
              const Text('O que você quer fazer?', style: FlowText.subtitle),
              const SizedBox(height: 12),
              ChoiceCard(
                icon: Icons.auto_awesome_rounded,
                title: 'Meu plano: hoje × projeção',
                description: 'Fotos, vídeos e o caminho até o ${DemoPersona.businessPlan}',
                badge: 'R\$ 150 mil pré-aprovado',
                onTap: () => FamaPlanScreen.open(context),
              ),
              ChoiceCard(
                icon: Icons.bed_outlined,
                title: 'Ver meus quartos',
                description: 'Preço e se está recebendo hóspedes',
                badge: '$open de ${_rooms.length} abertos',
                onTap: () => _go(_View.rooms),
              ),
              ChoiceCard(icon: Icons.add_home_outlined, title: 'Adicionar um quarto', description: 'Quarto, chalé, suíte ou camping', onTap: _startAddRoom),
              ChoiceCard(icon: Icons.bar_chart_rounded, title: 'Ver como está a pousada', description: 'Ganhos, ocupação e diária', onTap: () => _go(_View.numbers)),
              ChoiceCard(icon: Icons.eco_outlined, title: 'Atividades da propriedade', description: p.tourismVocationalFocus, onTap: () => _go(_View.activities)),
              if (_properties.length > 1)
                ChoiceCard(icon: Icons.swap_horiz_rounded, title: 'Trocar de propriedade', description: 'Agora: ${p.name}', onTap: () => _go(_View.switchProperty)),
      ],
    );
  }

  Widget _propertyCard() {
    return PlainCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            child: SizedBox(
              height: 130,
              width: double.infinity,
              child: Image.network(
                'https://images.unsplash.com/photo-1500382017468-9049fed747ef?auto=format&fit=crop&w=700&q=80',
                fit: BoxFit.cover,
                errorBuilder: (c, e, s) => Container(color: RaizTurTheme.mintLight, child: const Icon(Icons.cottage_outlined, size: 48, color: RaizTurTheme.forestGreen)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.name, style: FlowText.cardTitle),
                const SizedBox(height: 2),
                Text('${p.municipality} • ${p.region}', style: FlowText.cardText),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: const ['Propriedade verificada', 'CAF', 'CAR', 'Cadastur']
                      .map((t) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(color: RaizTurTheme.mintLight, borderRadius: BorderRadius.circular(10)),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              const Icon(Icons.verified_outlined, size: 17, color: RaizTurTheme.forestGreen),
                              const SizedBox(width: 4),
                              Flexible(child: Text(t, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: RaizTurTheme.forestGreen))),
                            ]),
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRooms() {
    return FlowStepView(
      activity: 'MEUS QUARTOS',
      title: 'Seus quartos',
      subtitle: 'Use o botão de cada quarto para abrir ou fechar para hóspedes.',
      onBack: _back,
      primaryLabel: 'Adicionar um quarto',
      primaryIcon: Icons.add_rounded,
      onPrimary: _startAddRoom,
      children: _rooms.isEmpty
          ? [
              const StatusView(
                inline: true,
                icon: Icons.bed_outlined,
                color: RaizTurTheme.textMuted,
                title: 'Nenhum quarto cadastrado',
                message: 'Adicione o primeiro quarto no botão abaixo.',
              ),
            ]
          : _rooms.map(_roomCard).toList(),
    );
  }

  Widget _roomCard(Map<String, dynamic> room) {
    final available = room['isAvailable'] as bool;
    final image = room['image'] as String?;
    final status = room['status'] as String;
    return PlainCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            child: SizedBox(
              height: 140,
              width: double.infinity,
              child: image == null
                  ? Container(color: RaizTurTheme.mintLight, child: const Icon(Icons.bed_outlined, size: 48, color: RaizTurTheme.forestGreen))
                  : Image.network(image, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(color: RaizTurTheme.mintLight)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(room['title'] as String, style: FlowText.cardTitle)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: status == 'Pendente' ? RaizTurTheme.amberLight : RaizTurTheme.mintLight, borderRadius: BorderRadius.circular(8)),
                      child: Text(status, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: status == 'Pendente' ? const Color(0xFF6B4E00) : RaizTurTheme.forestGreen)),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text('${formatReais(room['price'] as num)} por noite', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: RaizTurTheme.forestGreen)),
              ],
            ),
          ),
          // Material próprio: o efeito do toque aparece por cima do fundo do cartão
          Material(
            type: MaterialType.transparency,
            child: SwitchListTile(
              value: available,
              onChanged: (v) => setState(() => room['isAvailable'] = v),
              contentPadding: const EdgeInsets.fromLTRB(16, 0, 8, 6),
              secondary: Icon(available ? Icons.door_front_door_outlined : Icons.lock_outline_rounded, color: available ? RaizTurTheme.forestGreen : RaizTurTheme.textMuted),
              title: Text(available ? 'Recebendo hóspedes' : 'Fechado',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: available ? RaizTurTheme.forestGreen : RaizTurTheme.textMuted)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNumbers() {
    final revenue = p.projectedDailyRate * 30 * (p.occupancyRate / 100);
    return FlowStepView(
      activity: 'MINHA POUSADA',
      title: 'Como está a pousada',
      subtitle: 'Estimativas com base nos dados da propriedade.',
      onBack: _back,
      children: [
        PlainCard(
          child: Column(
            children: [
              InfoRow(icon: Icons.payments_outlined, label: 'Ganho estimado por mês', value: formatReais(revenue)),
              _hint('+${formatReais(p.projectedDailyRate - p.currentDailyRate)} por diária com as melhorias'),
              const Divider(height: 20),
              InfoRow(icon: Icons.bar_chart_rounded, label: 'Ocupação estimada', value: '${p.occupancyRate.toStringAsFixed(0)}% dos dias'),
              _hint('+65% de turistas na região'),
              const Divider(height: 20),
              InfoRow(icon: Icons.bed_outlined, label: 'Acomodações ativas', value: '${p.currentRooms} quartos'),
              _hint('${p.areaHectares} hectares cadastrados'),
              const Divider(height: 20),
              InfoRow(icon: Icons.star_border_rounded, label: 'Diária média projetada', value: formatReais(p.projectedDailyRate)),
              _hint('Hoje: ${formatReais(p.currentDailyRate)}'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _hint(String t) => Padding(
        padding: const EdgeInsets.only(left: 34),
        child: Align(alignment: Alignment.centerLeft, child: Text(t, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: RaizTurTheme.forestGreen))),
      );

  Widget _buildActivities() {
    return FlowStepView(
      activity: 'MINHA POUSADA',
      title: 'Atividades da propriedade',
      subtitle: p.tourismVocationalFocus,
      onBack: _back,
      children: p.ruralActivities.isEmpty
          ? [const StatusView(inline: true, icon: Icons.eco_outlined, color: RaizTurTheme.textMuted, title: 'Nenhuma atividade cadastrada')]
          : [
              PlainCard(
                child: Column(
                  children: p.ruralActivities
                      .map((a) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(children: [
                              const Icon(Icons.eco_rounded, color: RaizTurTheme.forestGreen, size: 22),
                              const SizedBox(width: 12),
                              Expanded(child: Text(a, style: FlowText.body)),
                            ]),
                          ))
                      .toList(),
                ),
              ),
            ],
    );
  }

  Widget _buildSwitch() {
    return FlowStepView(
      activity: 'MINHA POUSADA',
      title: 'Qual propriedade você quer ver?',
      onBack: _back,
      children: List.generate(_properties.length, (i) {
        final x = _properties[i];
        return ChoiceCard(
          icon: Icons.cottage_outlined,
          title: x.name,
          description: '${x.municipality} • ${x.areaHectares} ha',
          state: i == _selected ? ChoiceState.selected : ChoiceState.normal,
          onTap: () {
            setState(() => _selected = i);
            _go(_View.home, forward: false);
          },
        );
      }),
    );
  }
}
