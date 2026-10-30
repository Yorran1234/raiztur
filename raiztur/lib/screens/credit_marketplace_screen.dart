import 'package:flutter/material.dart';
import '../models/credit_offer.dart';
import '../theme/raiztur_theme.dart';
import '../widgets/auth_modal.dart';
import '../widgets/credit_card_item.dart';
import '../widgets/credit_tracking_modal.dart';
import '../widgets/simulation_bottom_sheet.dart';

class CreditMarketplaceScreen extends StatefulWidget {
  const CreditMarketplaceScreen({super.key});

  @override
  State<CreditMarketplaceScreen> createState() => _CreditMarketplaceScreenState();
}

class _CreditMarketplaceScreenState extends State<CreditMarketplaceScreen> {
  int _selectedCategoryIndex = 0;
  String _searchQuery = '';

  final List<Map<String, dynamic>> _categories = [
    {
      'title': 'Linhas',
      'icon': Icons.credit_card_rounded,
      'categoryKey': 'all',
    },
    {
      'title': 'Pré-Aprovado',
      'icon': Icons.bolt_rounded,
      'categoryKey': 'pre_approved',
    },
    {
      'title': 'EcoCrédito',
      'icon': Icons.eco_rounded,
      'categoryKey': 'Ecoturismo',
    },
    {
      'title': 'FUNGETUR',
      'icon': Icons.account_balance_rounded,
      'categoryKey': 'FUNGETUR',
    },
  ];

  List<CreditOffer> get _filteredOffers {
    return mockCreditOffers.where((offer) {
      // Filtro de categoria
      final currentKey = _categories[_selectedCategoryIndex]['categoryKey'] as String;
      if (currentKey == 'pre_approved' && !offer.isPreApproved) {
        return false;
      } else if (currentKey == 'Ecoturismo' && offer.category != 'Ecoturismo') {
        return false;
      } else if (currentKey == 'FUNGETUR' &&
          !offer.bankName.contains('BRDE') &&
          !offer.lineName.contains('Fungetur')) {
        return false;
      }

      // Filtro de busca textual
      if (_searchQuery.trim().isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchBank = offer.bankName.toLowerCase().contains(query);
        final matchLine = offer.lineName.toLowerCase().contains(query);
        final matchDesc = offer.description.toLowerCase().contains(query);
        if (!matchBank && !matchLine && !matchDesc) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredOffers;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          children: [
            // 1. Topo: Logo RaizTur + Pill de Localização + Avatar de Perfil
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Logo RaizTur dos assets
                RaizTurTheme.buildLogo(size: 52, radius: 14),

                // Pill de Localização Central
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: RaizTurTheme.mintLight,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: RaizTurTheme.borderLight,
                      width: 1,
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_on,
                        color: RaizTurTheme.forestGreen,
                        size: 14,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Pousada Recanto Verde',
                        style: TextStyle(
                          color: RaizTurTheme.darkForest,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 2),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: RaizTurTheme.darkForest,
                        size: 16,
                      ),
                    ],
                  ),
                ),

                // Botão de Perfil / Login
                InkWell(
                  onTap: () => AuthModal.show(context),
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: RaizTurTheme.mintLight,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: RaizTurTheme.borderLight,
                        width: 1.2,
                      ),
                    ),
                    child: const Icon(
                      Icons.person_outline_rounded,
                      color: RaizTurTheme.forestGreen,
                      size: 22,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // 2. Badges Superiores: "R$ 1k - 100k" e "4 propostas"
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Badge Dourado de Faixa de Valores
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
                        Icons.sell_outlined,
                        size: 13,
                        color: RaizTurTheme.forestGreen,
                      ),
                      SizedBox(width: 5),
                      Text(
                        'R\$ 1k - 100k',
                        style: TextStyle(
                          color: RaizTurTheme.forestGreen,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),

                // Badge de Propostas / Acompanhamento
                GestureDetector(
                  onTap: () => CreditTrackingModal.show(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: RaizTurTheme.mintLight,
                      borderRadius: BorderRadius.circular(12.5),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.assignment_turned_in_outlined,
                          size: 13,
                          color: RaizTurTheme.forestGreen,
                        ),
                        SizedBox(width: 5),
                        Text(
                          '4 propostas',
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
              ],
            ),

            const SizedBox(height: 18),

            // 3. Hero Section: Título "CRÉDITO TURÍSTICO", Descrição e Grafismo Botânico
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: const TextSpan(
                          children: [
                            TextSpan(
                              text: 'CRÉDITO\n',
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: 27,
                                fontWeight: FontWeight.w900,
                                color: RaizTurTheme.darkForest,
                                letterSpacing: -0.5,
                                height: 1.08,
                              ),
                            ),
                            TextSpan(
                              text: 'TURÍSTICO',
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: 27,
                                fontWeight: FontWeight.w900,
                                color: RaizTurTheme.forestGreen,
                                letterSpacing: -0.5,
                                height: 1.08,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Transforme sua propriedade rural em destino turístico com linhas subsidiadas pelo governo e cooperativas.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: RaizTurTheme.textMuted,
                          height: 1.35,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Grafismo botânico com folha estilizada e sol dourado
                SizedBox(
                  width: 82,
                  height: 96,
                  child: CustomPaint(
                    painter: const HeroBotanicalLeafPainter(),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // 4. Barra de Busca e Filtro
            Container(
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: RaizTurTheme.borderLight,
                  width: 1.2,
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  const Icon(
                    Icons.search_rounded,
                    color: RaizTurTheme.textMuted,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      onChanged: (val) => setState(() => _searchQuery = val),
                      style: const TextStyle(
                        fontSize: 13,
                        color: RaizTurTheme.darkForest,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Buscar linha de crédito ou banco...',
                        hintStyle: TextStyle(
                          color: RaizTurTheme.textMuted,
                          fontSize: 13,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.tune_rounded,
                    color: RaizTurTheme.textMuted,
                    size: 20,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // 5. 4 Botões de Categorias (Linhas, Pré-Aprovado, EcoCrédito, FUNGETUR)
            Row(
              children: _categories.asMap().entries.map((entry) {
                final idx = entry.key;
                final item = entry.value;
                final isSelected = _selectedCategoryIndex == idx;

                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: idx == 0 ? 0 : 4,
                      right: idx == _categories.length - 1 ? 0 : 4,
                    ),
                    child: InkWell(
                      onTap: () => setState(() => _selectedCategoryIndex = idx),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        height: 78,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? RaizTurTheme.forestGreen
                              : RaizTurTheme.mintLight,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? RaizTurTheme.forestGreen
                                : Colors.transparent,
                            width: 1.2,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              item['icon'] as IconData,
                              color: isSelected
                                  ? Colors.white
                                  : RaizTurTheme.forestGreen,
                              size: 24,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              item['title'] as String,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : RaizTurTheme.forestGreen,
                                fontSize: 10.5,
                                fontWeight: isSelected
                                    ? FontWeight.w800
                                    : FontWeight.w700,
                              ),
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
            ),

            const SizedBox(height: 24),

            // 6. Cabeçalho da Seção: "MELHORES OFERTAS" e Badge de Quantidade
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'MELHORES OFERTAS',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: RaizTurTheme.darkForest,
                    letterSpacing: 0.5,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: RaizTurTheme.mintLight,
                    borderRadius: BorderRadius.circular(12.5),
                  ),
                  child: Text(
                    '${filtered.length} ofertas',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: RaizTurTheme.forestGreen,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // 7. Lista de Cartões de Ofertas
            if (filtered.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 40),
                alignment: Alignment.center,
                child: const Column(
                  children: [
                    Icon(
                      Icons.search_off_rounded,
                      size: 48,
                      color: RaizTurTheme.textMuted,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Nenhuma linha de crédito encontrada para este filtro.',
                      style: TextStyle(
                        color: RaizTurTheme.textMuted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...filtered.map((offer) {
                return CreditCardItem(
                  offer: offer,
                  onRequestCredit: () => SimulationBottomSheet.show(context, offer),
                  onDetails: () => SimulationBottomSheet.show(context, offer),
                );
              }),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
