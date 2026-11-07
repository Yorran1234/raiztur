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
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          children: [
            // 1. Header Autêntico Superior idêntico à imagem de referência
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: RaizTurTheme.buildStandardHeader(
                context,
                onProfileTap: () => AuthModal.show(context),
              ),
            ),

            const SizedBox(height: 12),

            // 2. Badges Superiores: "R$ 1k - 100k" e "4 propostas"
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Badge Dourado de Faixa de Valores
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4.5),
                  decoration: BoxDecoration(
                    color: RaizTurTheme.amberLight,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: RaizTurTheme.amberGold.withValues(alpha: 0.35),
                      width: 1,
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.sell_outlined,
                        size: 12.5,
                        color: RaizTurTheme.forestGreen,
                      ),
                      SizedBox(width: 5),
                      Text(
                        'R\$ 1k - 100k',
                        style: TextStyle(
                          color: RaizTurTheme.forestGreen,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ],
                  ),
                ),

                // Badge de Propostas / Acompanhamento
                GestureDetector(
                  onTap: () => CreditTrackingModal.show(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4.5),
                    decoration: BoxDecoration(
                      color: RaizTurTheme.mintLight,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: RaizTurTheme.borderLight,
                        width: 1,
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.assignment_turned_in_outlined,
                          size: 12.5,
                          color: RaizTurTheme.forestGreen,
                        ),
                        SizedBox(width: 5),
                        Text(
                          '4 propostas',
                          style: TextStyle(
                            color: RaizTurTheme.forestGreen,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // 3. Hero Section: Título "CRÉDITO TURÍSTICO"
            const Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'CRÉDITO\n',
                    style: TextStyle(
                      fontFamily: 'Segoe UI',
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: RaizTurTheme.darkForest,
                      letterSpacing: -0.5,
                      height: 1.05,
                    ),
                  ),
                  TextSpan(
                    text: 'TURÍSTICO',
                    style: TextStyle(
                      fontFamily: 'Segoe UI',
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: RaizTurTheme.forestGreen,
                      letterSpacing: -0.5,
                      height: 1.05,
                    ),
                  ),
                ],
              ),
              semanticsLabel: 'Crédito Turístico',
            ),

            const SizedBox(height: 12),

            // 4. Barra de Busca e Filtro Estilo Neumorphism Suave da Referência
            Container(
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFFBFDFB),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: RaizTurTheme.borderLight,
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.025),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: RaizTurTheme.mintLight,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.search_rounded,
                        color: RaizTurTheme.forestGreen,
                        size: 17,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      onChanged: (val) => setState(() => _searchQuery = val),
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: RaizTurTheme.darkForest,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Buscar linha de crédito ou banco...',
                        hintStyle: TextStyle(
                          color: RaizTurTheme.textMuted,
                          fontSize: 12.5,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                  // Botão de Filtro com formato de thumb e degradê
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0C5428), Color(0xFF14783B)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: RaizTurTheme.forestGreen.withValues(alpha: 0.28),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.tune_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // 5. 4 Botões de Categorias Dinâmicos no Estilo Squircle da Referência
            Row(
              children: _categories.asMap().entries.map((entry) {
                final idx = entry.key;
                final item = entry.value;
                final isSelected = _selectedCategoryIndex == idx;

                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: idx == 0 ? 0 : 3.5,
                      right: idx == _categories.length - 1 ? 0 : 3.5,
                    ),
                    child: InkWell(
                      onTap: () => setState(() => _selectedCategoryIndex = idx),
                      borderRadius: BorderRadius.circular(16),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        height: 64,
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF105B2C) : const Color(0xFFF7FAF8),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF105B2C)
                                : RaizTurTheme.borderLight,
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: isSelected
                                  ? RaizTurTheme.forestGreen.withValues(alpha: 0.25)
                                  : Colors.black.withValues(alpha: 0.02),
                              blurRadius: isSelected ? 8 : 4,
                              offset: isSelected ? const Offset(0, 3) : const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                item['icon'] as IconData,
                                color: isSelected
                                    ? Colors.white
                                    : RaizTurTheme.forestGreen,
                                size: 20,
                              ),
                              const SizedBox(height: 5),
                              Text(
                                item['title'] as String,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : RaizTurTheme.forestGreen,
                                  fontSize: 11,
                                  fontWeight: isSelected
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  letterSpacing: -0.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 18),

            // 6. Cabeçalho da Seção: "MELHORES OFERTAS" e Badge de Quantidade
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'MELHORES OFERTAS',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                    color: RaizTurTheme.darkForest,
                    letterSpacing: 0.5,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                  decoration: BoxDecoration(
                    color: RaizTurTheme.mintLight,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: RaizTurTheme.borderLight,
                      width: 1,
                    ),
                  ),
                  child: Text(
                    '${filtered.length} ofertas',
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: RaizTurTheme.forestGreen,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // 7. Lista de Cartões de Ofertas com o Novo Design Autêntico
            if (filtered.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 36),
                alignment: Alignment.center,
                child: const Column(
                  children: [
                    Icon(
                      Icons.search_off_rounded,
                      size: 44,
                      color: RaizTurTheme.textMuted,
                    ),
                    SizedBox(height: 10),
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

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
