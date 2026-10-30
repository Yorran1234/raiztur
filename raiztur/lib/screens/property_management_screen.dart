import 'package:flutter/material.dart';
import '../models/property_profile.dart';
import '../theme/raiztur_theme.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RaizTurTheme.darkForest,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header com logo e perfil do produtor
            RaizTurTheme.buildCurvedHeader(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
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
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.verified_user_rounded, color: RaizTurTheme.mintLight, size: 14),
                              SizedBox(width: 4),
                              Text(
                                'Produtor Verificado',
                                style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Minha Propriedade Rural',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Produtor: ${currentProperty.producerName} • ${currentProperty.municipality}',
                      style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.85)),
                    ),
                  ],
                ),
              ),
            ),

            // Conteúdo Rolável
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: RaizTurTheme.background,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                    children: [
                      // Seletor de Propriedade (RF04 - Suporte a múltiplas propriedades)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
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
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Propriedade Ativa',
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: RaizTurTheme.textMuted),
                                ),
                                TextButton.icon(
                                  onPressed: _showEditPropertyDialog,
                                  icon: const Icon(Icons.edit, size: 14),
                                  label: const Text('Editar / Nova', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    minimumSize: const Size(50, 24),
                                    foregroundColor: RaizTurTheme.forestGreen,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: const BoxDecoration(
                                    color: RaizTurTheme.mintLight,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.cottage_rounded, color: RaizTurTheme.forestGreen, size: 26),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        currentProperty.name,
                                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: RaizTurTheme.textDark),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${currentProperty.areaHectares} hectares • ${currentProperty.currentRooms} acomodações',
                                        style: const TextStyle(fontSize: 11.5, color: RaizTurTheme.textMuted),
                                      ),
                                      Text(
                                        currentProperty.region,
                                        style: const TextStyle(fontSize: 11, color: RaizTurTheme.forestGreen, fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            if (_properties.length > 1) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: RaizTurTheme.background,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    const Text('Alternar:', style: TextStyle(fontSize: 11, color: Colors.grey)),
                                    const SizedBox(width: 8),
                                    ...List.generate(_properties.length, (i) {
                                      final isSelected = i == _selectedPropertyIndex;
                                      return Padding(
                                        padding: const EdgeInsets.only(right: 6),
                                        child: ChoiceChip(
                                          label: Text(_properties[i].name.split(' ').last),
                                          selected: isSelected,
                                          onSelected: (val) {
                                            if (val) setState(() => _selectedPropertyIndex = i);
                                          },
                                          labelStyle: TextStyle(
                                            fontSize: 10,
                                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                            color: isSelected ? Colors.white : RaizTurTheme.textDark,
                                          ),
                                          selectedColor: RaizTurTheme.forestGreen,
                                        ),
                                      );
                                    }),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Impacto Turístico Estimado
                      const Text(
                        'Impacto Econômico com Turismo',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: RaizTurTheme.darkForest),
                      ),
                      const SizedBox(height: 8),

                      Row(
                        children: [
                          Expanded(
                            child: _buildMetricCard(
                              title: 'Diária Média',
                              value: 'R\$ ${currentProperty.projectedDailyRate.toStringAsFixed(0)}',
                              subtitle: 'Atual: R\$ ${currentProperty.currentDailyRate.toStringAsFixed(0)}',
                              icon: Icons.monetization_on_rounded,
                              color: RaizTurTheme.forestGreen,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildMetricCard(
                              title: 'Ocupação Est.',
                              value: '${currentProperty.occupancyRate.toStringAsFixed(0)}% ★',
                              subtitle: '+65% turistas/mês',
                              icon: Icons.people_alt_rounded,
                              color: RaizTurTheme.amberGold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Botão Destaque: Meus Pedidos de Crédito (RF36 / RF37)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF003820), Color(0xFF005832)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.assignment_turned_in_rounded, color: Colors.white, size: 24),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Solicitações de Crédito',
                                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w900, color: Colors.white),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    '1 proposta em análise no Sicredi',
                                    style: TextStyle(fontSize: 11, color: RaizTurTheme.mintLight),
                                  ),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () => CreditTrackingModal.show(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: RaizTurTheme.amberGold,
                                foregroundColor: RaizTurTheme.darkForest,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              child: const Text('Ver Status', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Atividades Existentes na Roça (RF03)
                      const Text(
                        'Atividades & Atrativos Rurais (RF03)',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: RaizTurTheme.darkForest),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: currentProperty.ruralActivities.map((act) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFCBD5E1)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.eco_rounded, size: 14, color: RaizTurTheme.forestGreen),
                                const SizedBox(width: 4),
                                Text(act, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF334155))),
                              ],
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 18),

                      // Infraestrutura Atual (RF03)
                      const Text(
                        'Infraestrutura Instalada',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: RaizTurTheme.darkForest),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: currentProperty.infrastructure.map((inf) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.check_rounded, size: 14, color: Color(0xFF475569)),
                                const SizedBox(width: 4),
                                Text(inf, style: const TextStyle(fontSize: 11, color: Color(0xFF475569))),
                              ],
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 18),

                      // Consentimento e LGPD (RF05)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.security_rounded, color: RaizTurTheme.forestGreen, size: 20),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Privacidade & LGPD Ativa',
                                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: RaizTurTheme.textDark),
                                  ),
                                  Text(
                                    'Dados protegidos e compartilhados apenas com bancos conveniados autorizados.',
                                    style: TextStyle(fontSize: 10, color: RaizTurTheme.textMuted),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: currentProperty.lgpdConsent,
                              activeColor: RaizTurTheme.forestGreen,
                              onChanged: (val) {
                                setState(() {
                                  _properties[_selectedPropertyIndex] = currentProperty.copyWith(lgpdConsent: val);
                                });
                              },
                            ),
                          ],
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
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RaizTurTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 20),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(title, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 2),
          Text(subtitle, style: const TextStyle(fontSize: 10, color: RaizTurTheme.textMuted)),
        ],
      ),
    );
  }

  void _showEditPropertyDialog() {
    final nameCtrl = TextEditingController(text: currentProperty.name);
    final areaCtrl = TextEditingController(text: currentProperty.areaHectares.toString());
    final cityCtrl = TextEditingController(text: currentProperty.municipality);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Cadastrar / Editar Propriedade', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nome da Propriedade (ex: Sítio / Pousada)'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: cityCtrl,
                decoration: const InputDecoration(labelText: 'Município - UF (ex: Rio Verde - GO)'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: areaCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Área Total em Hectares'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _properties[_selectedPropertyIndex] = currentProperty.copyWith(
                  name: nameCtrl.text.isNotEmpty ? nameCtrl.text : currentProperty.name,
                  municipality: cityCtrl.text.isNotEmpty ? cityCtrl.text : currentProperty.municipality,
                  areaHectares: double.tryParse(areaCtrl.text) ?? currentProperty.areaHectares,
                );
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Propriedade atualizada com sucesso!'), backgroundColor: RaizTurTheme.forestGreen),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: RaizTurTheme.forestGreen, foregroundColor: Colors.white),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }
}

