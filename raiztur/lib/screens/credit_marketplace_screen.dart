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

  final List<Map<String, dynamic>> _quickActions = [
    {'title': 'Linhas', 'icon': Icons.credit_card_rounded},
    {'title': 'Pré-Aprovado', 'icon': Icons.bolt_rounded},
    {'title': 'EcoCrédito', 'icon': Icons.eco_rounded},
    {'title': 'FUNGETUR', 'icon': Icons.account_balance_rounded},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF012015),
      body: Stack(
        children: [
          // Background com paisagem de vinhedo / pôr do sol e gradiente esmeralda
          Positioned.fill(
            child: CustomPaint(
              painter: _ScenicVineyardHeaderPainter(),
            ),
          ),

          SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Header Visual: Logo + Pousada Verde + Perfil + Título + Busca + Categorias
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Linha Superior: Logo Raiztur + Pill Localização + Avatar Perfil
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          RaizTurTheme.buildLogo(size: 24, isLight: true),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: const Color(0x55000000),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.white12),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(Icons.location_on, color: Color(0xFFF5A623), size: 13),
                                    SizedBox(width: 4),
                                    Text(
                                      'Pousada Verde',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(width: 2),
                                    Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white70, size: 16),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: () => AuthModal.show(context),
                                borderRadius: BorderRadius.circular(18),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: const Color(0x55000000),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white24, width: 1.2),
                                  ),
                                  child: const Icon(Icons.person_rounded, color: Colors.white, size: 18),
                                ),
                              ),
                              const SizedBox(width: 6),
                              InkWell(
                                onTap: () => CreditTrackingModal.show(context),
                                borderRadius: BorderRadius.circular(18),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: RaizTurTheme.amberGold.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: RaizTurTheme.amberGold.withValues(alpha: 0.5)),
                                  ),
                                  child: const Row(
                                    children: [
                                      Icon(Icons.assignment_turned_in_rounded, color: RaizTurTheme.amberGold, size: 14),
                                      SizedBox(width: 4),
                                      Text(
                                        'Propostas (1)',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // Título: "Crédito Turístico" + Badge "R$ 1k - 100k >"
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text.rich(
                                  const TextSpan(
                                    children: [
                                      TextSpan(
                                        text: 'Crédito ',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      TextSpan(
                                        text: 'Turístico',
                                        style: TextStyle(
                                          color: Color(0xFF34D399),
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ],
                                  ),
                                  semanticsLabel: 'Crédito Turístico',
                                  style: const TextStyle(
                                    fontSize: 23,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                const Text(
                                  'Seu projeto de turismo mais perto\nde se tornar realidade.',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                    height: 1.25,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5A623),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.payments_rounded, color: Color(0xFF1F1600), size: 15),
                                SizedBox(width: 5),
                                Text(
                                  'R\$ 1k - 100k',
                                  style: TextStyle(
                                    color: Color(0xFF1F1600),
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                SizedBox(width: 2),
                                Icon(Icons.chevron_right_rounded, color: Color(0xFF1F1600), size: 16),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // Barra de Busca com ícone de busca à esquerda e filtros à direita
                      Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0x40000000),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: const Row(
                          children: [
                            Icon(Icons.search_rounded, color: Colors.white70, size: 20),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Buscar banco ou linha de crédito...',
                                style: TextStyle(
                                  color: Colors.white54,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                            Icon(Icons.tune_rounded, color: Colors.white70, size: 20),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // 4 Categorias estilizadas lado a lado (Linhas, Pré-Aprovado, EcoCrédito, FUNGETUR)
                      Row(
                        children: _quickActions.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final item = entry.value;
                          final isSelected = _selectedCategoryIndex == idx;

                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                left: idx == 0 ? 0 : 3.5,
                                right: idx == 3 ? 0 : 3.5,
                              ),
                              child: GestureDetector(
                                onTap: () => setState(() => _selectedCategoryIndex = idx),
                                child: Container(
                                  height: 72,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? const Color(0xFF0C5A37)
                                        : const Color(0x45000000),
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: isSelected
                                          ? const Color(0xFF22C55E)
                                          : Colors.white.withValues(alpha: 0.08),
                                      width: isSelected ? 1.5 : 1,
                                    ),
                                  ),
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            item['icon'] as IconData,
                                            color: isSelected
                                                ? const Color(0xFFF5A623)
                                                : Colors.white70,
                                            size: 24,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            item['title'] as String,
                                            style: TextStyle(
                                              color: isSelected ? Colors.white : Colors.white70,
                                              fontSize: 10,
                                              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                      if (isSelected)
                                        Positioned(
                                          bottom: 3,
                                          child: Container(
                                            width: 28,
                                            height: 3,
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF5A623),
                                              borderRadius: BorderRadius.circular(2),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),

                // Folha Branca Arredondada (Radius 32) com os cards de crédito
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF4F7F4),
                      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                    ),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                        children: [
                          // Título da seção "MELHORES OFERTAS"
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'MELHORES OFERTAS',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w900,
                                  color: RaizTurTheme.darkForest,
                                  letterSpacing: 0.4,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDCFCE7),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${mockCreditOffers.length} Opções ★',
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF15803D),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          // Lista de Cartões de Bancos
                          ...mockCreditOffers.map((offer) {
                            return CreditCardItem(
                              offer: offer,
                              onRequestCredit: () => SimulationBottomSheet.show(context, offer),
                              onDetails: () => SimulationBottomSheet.show(context, offer),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Pintor da paisagem de vinhedo ao entardecer no cabeçalho
class _ScenicVineyardHeaderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // 1. Gradiente base verde escuro floresta
    final baseGradient = LinearGradient(
      colors: const [
        Color(0xFF011A11),
        Color(0xFF022B1C),
        Color(0xFF053B26),
      ],
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
    );
    canvas.drawRect(rect, Paint()..shader = baseGradient.createShader(rect));

    // 2. Brilho do sol poente / golden hour no canto superior direito
    final sunCenter = Offset(size.width * 0.88, size.height * 0.08);
    final sunGlowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFDE047).withValues(alpha: 0.5),
          const Color(0xFFF59E0B).withValues(alpha: 0.3),
          const Color(0xFFEA580C).withValues(alpha: 0.12),
          Colors.transparent,
        ],
        stops: const [0.0, 0.28, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: sunCenter, radius: size.width * 0.55));
    canvas.drawCircle(sunCenter, size.width * 0.55, sunGlowPaint);

    // 3. Colinas distantes com iluminação solar
    final hillPaint1 = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          const Color(0xFFB45309).withValues(alpha: 0.18),
          const Color(0xFF78350F).withValues(alpha: 0.3),
        ],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(rect);

    final path1 = Path()
      ..moveTo(size.width * 0.48, size.height * 0.18)
      ..quadraticBezierTo(size.width * 0.68, size.height * 0.11, size.width * 0.86, size.height * 0.14)
      ..quadraticBezierTo(size.width * 0.95, size.height * 0.16, size.width, size.height * 0.18)
      ..lineTo(size.width, size.height * 0.32)
      ..lineTo(size.width * 0.48, size.height * 0.32)
      ..close();
    canvas.drawPath(path1, hillPaint1);

    // 4. Curvas de vinhedo e montanhas de turismo rural
    final hillPaint2 = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          const Color(0xFF15803D).withValues(alpha: 0.22),
          const Color(0xFF14532D).withValues(alpha: 0.42),
        ],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(rect);

    final path2 = Path()
      ..moveTo(size.width * 0.42, size.height * 0.24)
      ..quadraticBezierTo(size.width * 0.65, size.height * 0.16, size.width * 0.85, size.height * 0.22)
      ..lineTo(size.width, size.height * 0.24)
      ..lineTo(size.width, size.height * 0.38)
      ..lineTo(size.width * 0.42, size.height * 0.38)
      ..close();
    canvas.drawPath(path2, hillPaint2);

    // 5. Silhueta de chalé / sede colonial da pousada
    final housePaint = Paint()
      ..color = const Color(0xFF451A03).withValues(alpha: 0.3);
    final housePath = Path()
      ..moveTo(size.width * 0.86, size.height * 0.20)
      ..lineTo(size.width * 0.90, size.height * 0.17)
      ..lineTo(size.width * 0.95, size.height * 0.20)
      ..lineTo(size.width * 0.94, size.height * 0.24)
      ..lineTo(size.width * 0.87, size.height * 0.24)
      ..close();
    canvas.drawPath(housePath, housePaint);

    // 6. Camada de fusão verde esmeralda no lado esquerdo para legibilidade máxima
    final blendPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0xFF012015),
          const Color(0xFF012015).withValues(alpha: 0.92),
          const Color(0xFF012015).withValues(alpha: 0.3),
          Colors.transparent,
        ],
        stops: const [0.0, 0.42, 0.72, 1.0],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(rect);
    canvas.drawRect(rect, blendPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
