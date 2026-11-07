import 'package:flutter/material.dart';
import '../models/property_profile.dart';
import '../theme/raiztur_theme.dart';
import '../widgets/auth_modal.dart';
import '../widgets/credit_tracking_modal.dart';

class PropertyManagementScreen extends StatefulWidget {
  const PropertyManagementScreen({super.key});

  @override
  State<PropertyManagementScreen> createState() => _PropertyManagementScreenState();
}

class _PropertyManagementScreenState extends State<PropertyManagementScreen> {
  late List<PropertyProfile> _properties;
  late int _selectedPropertyIndex;

  @override
  void initState() {
    super.initState();
    _properties = List.from(initialMockProperties);
    _selectedPropertyIndex = 0;
  }

  PropertyProfile get currentProperty => _properties[_selectedPropertyIndex];

  // Mock de acomodações com dados reais vinculados à propriedade
  late List<Map<String, dynamic>> _rooms;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _rooms = [
      {
        'title': 'Quarto Ipê Amarelo',
        'price': 'R\$ ${currentProperty.projectedDailyRate.toStringAsFixed(0)}',
        'status': 'Reformado com IA',
        'isAvailable': true,
        'image': 'https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=600&q=80',
      },
      {
        'title': 'Chalé da Mata',
        'price': 'R\$ ${(currentProperty.currentDailyRate * 1.5).toStringAsFixed(0)}',
        'status': 'Pendente',
        'isAvailable': false,
        'image': 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=600&q=80',
      },
      {
        'title': 'Suíte do Cerrado',
        'price': 'R\$ ${currentProperty.currentDailyRate.toStringAsFixed(0)}',
        'status': 'Reformado com IA',
        'isAvailable': true,
        'image': 'https://images.unsplash.com/photo-1540518614846-7ede433c4550?auto=format&fit=crop&w=600&q=80',
      },
    ];
  }

  void _showSwitchPropertyModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Alternar Propriedade Rural',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF133625)),
                ),
                const SizedBox(height: 12),
                ...List.generate(_properties.length, (idx) {
                  final p = _properties[idx];
                  final isSelected = idx == _selectedPropertyIndex;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFFEAF5EE) : const Color(0xFFF1F5F2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.cottage_rounded, color: isSelected ? const Color(0xFF105B2C) : Colors.grey),
                    ),
                    title: Text(p.name, style: TextStyle(fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600)),
                    subtitle: Text('${p.municipality} • ${p.areaHectares} ha'),
                    trailing: isSelected ? const Icon(Icons.check_circle, color: Color(0xFF105B2C)) : null,
                    onTap: () {
                      setState(() => _selectedPropertyIndex = idx);
                      Navigator.pop(ctx);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final producerFirstName = currentProperty.producerName.split(' ').first;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          children: [
            // Topo: "MINHA POUSADA" + Seletor de Propriedade
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'MINHA POUSADA',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF105B2C),
                    letterSpacing: 0.8,
                  ),
                ),
                InkWell(
                  onTap: _showSwitchPropertyModal,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFDFE8E0), width: 1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.home_outlined, size: 14, color: Color(0xFF105B2C)),
                        const SizedBox(width: 4),
                        Text(
                          currentProperty.name,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF133625),
                          ),
                        ),
                        const SizedBox(width: 3),
                        const Icon(Icons.keyboard_arrow_down_rounded, size: 15, color: Color(0xFF133625)),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Saudação Personalizada com Nome Real do Produtor
            Text(
              'Bom dia, $producerFirstName',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: Color(0xFF133625),
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'Produtor(a): ${currentProperty.producerName} • ${currentProperty.municipality}',
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF718078),
              ),
            ),

            const SizedBox(height: 18),

            // Card Hero: Imagem Real + Selos Oficiais CAF, CAR, Cadastur
            _buildPropertyHeroCard(),

            const SizedBox(height: 16),

            // 4 Cards de Métricas com Dados Reais da Propriedade
            _buildMetricCard(
              icon: Icons.camera_alt_outlined,
              label: 'Faturamento estimado',
              value: 'R\$ ${(currentProperty.projectedDailyRate * 30 * (currentProperty.occupancyRate / 100)).toStringAsFixed(0).replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (m) => "${m[1]}.")}',
              trend: '+${(currentProperty.projectedDailyRate - currentProperty.currentDailyRate).toStringAsFixed(0)}/diária com IA',
            ),
            const SizedBox(height: 10),
            _buildMetricCard(
              icon: Icons.bar_chart_rounded,
              label: 'Taxa de ocupação estimada',
              value: '${currentProperty.occupancyRate.toStringAsFixed(0)}%',
              trend: '+65% de turistas na região',
            ),
            const SizedBox(height: 10),
            _buildMetricCard(
              icon: Icons.calendar_today_outlined,
              label: 'Acomodações ativas',
              value: '${currentProperty.currentRooms} quartos',
              trend: '${currentProperty.areaHectares} hectares cadastrados',
            ),
            const SizedBox(height: 10),
            _buildMetricCard(
              icon: Icons.star_border_rounded,
              label: 'Diária média projetada',
              value: 'R\$ ${currentProperty.projectedDailyRate.toStringAsFixed(0)}',
              trend: 'Atual: R\$ ${currentProperty.currentDailyRate.toStringAsFixed(0)}',
            ),

            const SizedBox(height: 24),

            // Seção: Ações Rápidas
            const Text(
              'Ações rápidas',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color: Color(0xFF133625),
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 3),
            const Text(
              'O que você deseja fazer hoje?',
              style: TextStyle(fontSize: 12, color: Color(0xFF718078)),
            ),

            const SizedBox(height: 12),

            _buildActionItem(
              icon: Icons.auto_awesome_rounded,
              title: 'Nova Reforma IA',
              subtitle: 'Visualize uma transformação',
              onTap: () {},
            ),
            const SizedBox(height: 10),
            _buildActionItem(
              icon: Icons.account_balance_wallet_outlined,
              title: 'Simular Crédito',
              subtitle: 'Encontre a melhor condição',
              onTap: () {},
            ),
            const SizedBox(height: 10),
            _buildActionItem(
              icon: Icons.bar_chart_rounded,
              title: 'Acompanhar Propostas',
              subtitle: 'Veja o andamento das solicitações bancárias',
              onTap: () => CreditTrackingModal.show(context),
            ),

            const SizedBox(height: 24),

            // Atividades Rurais & Vocação Turística (informação original integrada)
            const Text(
              'Atividades & Vocação Turística',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: Color(0xFF133625),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              currentProperty.tourismVocationalFocus,
              style: const TextStyle(fontSize: 12, color: Color(0xFF105B2C), fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: currentProperty.ruralActivities.map((act) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7FAF8),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFDFE8E0)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.eco_rounded, size: 13, color: Color(0xFF105B2C)),
                      const SizedBox(width: 4),
                      Text(
                        act,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF133625)),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 26),

            // Seção: Suas acomodações + Botão "+ Nova acomodação"
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Suas\nacomodações',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF133625),
                        letterSpacing: -0.4,
                        height: 1.15,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Gerencie preços e\ndisponibilidade',
                      style: TextStyle(fontSize: 11.5, color: Color(0xFF718078), height: 1.2),
                    ),
                  ],
                ),
                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.add, size: 16, color: Color(0xFF105B2C)),
                  label: const Text(
                    'Nova acomodação',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF105B2C)),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF105B2C), width: 1.2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Cards de cada Acomodação
            ..._rooms.map((room) => _buildRoomCard(room)),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // Card Hero da Propriedade (Foto + Tags CAF, CAR, Cadastur)
  Widget _buildPropertyHeroCard() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              'https://images.unsplash.com/photo-1500382017468-9049fed747ef?auto=format&fit=crop&w=700&q=80',
              fit: BoxFit.cover,
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF123524).withValues(alpha: 0.88),
                    const Color(0xFF123524).withValues(alpha: 0.45),
                    Colors.black.withValues(alpha: 0.70),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badge Dourado "✓ Propriedade verificada"
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFB511).withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFFB511), width: 1),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.shield_outlined, size: 12, color: Color(0xFFFFB511)),
                        SizedBox(width: 4),
                        Text(
                          'Propriedade verificada',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFFFFB511)),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  Text(
                    currentProperty.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(Icons.map_outlined, size: 13, color: Colors.white70),
                      const SizedBox(width: 4),
                      Text(
                        '${currentProperty.municipality} • ${currentProperty.region}',
                        style: const TextStyle(fontSize: 11.5, color: Colors.white70),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Pills CAF, CAR, Cadastur
                  Row(
                    children: [
                      _buildLegalBadge('CAF ✓'),
                      const SizedBox(width: 6),
                      _buildLegalBadge('CAR ✓'),
                      const SizedBox(width: 6),
                      _buildLegalBadge('Cadastur ✓'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegalBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _buildMetricCard({
    required IconData icon,
    required String label,
    required String value,
    required String trend,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5EDE8), width: 1.1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF5EE),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF105B2C), size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 11, color: Color(0xFF718078), fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF133625),
                    letterSpacing: -0.3,
                  ),
                ),
                Text(
                  trend,
                  style: const TextStyle(fontSize: 10.5, color: Color(0xFF105B2C), fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5EDE8), width: 1.1),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF5EE),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: const Color(0xFF105B2C), size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF133625),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11, color: Color(0xFF718078)),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Color(0xFFCBDACD)),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomCard(Map<String, dynamic> room) {
    final bool isAvailable = room['isAvailable'] as bool;
    final bool isRenovated = room['status'] == 'Reformado com IA';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5EDE8), width: 1.1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          // Foto do quarto
          Container(
            width: 115,
            height: 115,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.horizontal(left: Radius.circular(17)),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(17)),
              child: Image.network(
                room['image'] as String,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(color: const Color(0xFFEAF5EE)),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Informações
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Tag
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: isRenovated ? const Color(0xFFEAF5EE) : const Color(0xFFFFF3CD),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isRenovated) ...[
                          const Icon(Icons.auto_awesome, size: 10, color: Color(0xFF105B2C)),
                          const SizedBox(width: 3),
                        ],
                        Text(
                          room['status'] as String,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: isRenovated ? const Color(0xFF105B2C) : const Color(0xFF856404),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    room['title'] as String,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF133625),
                    ),
                  ),

                  const SizedBox(height: 2),

                  Row(
                    children: [
                      Text(
                        room['price'] as String,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF105B2C),
                        ),
                      ),
                      const Text(
                        ' / noite',
                        style: TextStyle(fontSize: 10.5, color: Color(0xFF718078)),
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  // Toggle de Disponibilidade
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: isAvailable ? const Color(0xFF105B2C) : Colors.grey,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isAvailable ? 'Disponível' : 'Indisponível',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: isAvailable ? const Color(0xFF105B2C) : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                      Transform.scale(
                        scale: 0.7,
                        child: Switch(
                          value: isAvailable,
                          activeColor: Colors.white,
                          activeTrackColor: const Color(0xFF105B2C),
                          inactiveThumbColor: Colors.white,
                          inactiveTrackColor: const Color(0xFFCBD5E1),
                          onChanged: (val) {
                            setState(() {
                              room['isAvailable'] = val;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
