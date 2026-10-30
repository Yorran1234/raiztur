import 'package:flutter/material.dart';
import '../models/credit_offer.dart';

class CreditCardItem extends StatelessWidget {
  final CreditOffer offer;
  final VoidCallback onRequestCredit;
  final VoidCallback onDetails;

  const CreditCardItem({
    super.key,
    required this.offer,
    required this.onRequestCredit,
    required this.onDetails,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSicredi = offer.bankName.contains('Sicredi');

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: const Color(0xFFE2EBE5),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            // Marca d'água sutil de folhas no canto superior direito
            Positioned(
              top: -10,
              right: -10,
              child: Opacity(
                opacity: 0.06,
                child: Icon(
                  Icons.eco_rounded,
                  size: 130,
                  color: isSicredi ? const Color(0xFF007A33) : offer.brandColor,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badge Superior: "★ Mais procurado"
                  if (offer.isPreApproved || isSicredi)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF042D1C),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star_rounded, color: Color(0xFFF5A623), size: 14),
                          SizedBox(width: 4),
                          Text(
                            'Mais procurado',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Linha Superior: Cartão Físico + Informações do Banco + Taxa
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Cartão Físico Realista (Verde Escuro Sicredi / Cor do Banco + Chip + Mastercard)
                      _RealisticBankCard(offer: offer, isSicredi: isSicredi),

                      const SizedBox(width: 12),

                      // Informações do Banco
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Logo e Nome do Banco + Badge de Taxa
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Row(
                                  children: [
                                    if (isSicredi)
                                      const _SicrediPinwheelLogo(size: 16)
                                    else
                                      Icon(offer.bankIcon, color: offer.brandColor, size: 16),
                                    const SizedBox(width: 5),
                                    Text(
                                      isSicredi ? 'Sicredi' : offer.bankName.split(' ').first,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                        color: isSicredi ? const Color(0xFF007A33) : offer.brandColor,
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                  ],
                                ),

                                // Badge de Taxa: "5% a.a. + INPC (i)"
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDCFCE7),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        offer.interestRate,
                                        style: const TextStyle(
                                          color: Color(0xFF166534),
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(width: 3),
                                      const Icon(
                                        Icons.info_outline_rounded,
                                        color: Color(0xFF166534),
                                        size: 11,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 4),

                            // Nome da Linha / Cooperativa
                            Text(
                              isSicredi ? 'Sicredi Cooper...' : offer.bankName,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF0F172A),
                                letterSpacing: -0.2,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),

                            Text(
                              offer.lineName,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF64748B),
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),

                            const SizedBox(height: 5),

                            // Badge de Aprovação: "Alta aprovação"
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEDF7EE),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                offer.approvalChance,
                                style: const TextStyle(
                                  color: Color(0xFF15803D),
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Linha do Valor Disponível + Chips de Prazo e Carência
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Disponível',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF64748B),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            offer.maxAmount,
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF062E1F),
                              letterSpacing: -0.4,
                            ),
                          ),
                        ],
                      ),

                      // Chips estilizados: Calendário e Relógio
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_month_rounded,
                                  color: Color(0xFF2563EB),
                                  size: 13,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  offer.maxTerm,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: Color(0xFF334155),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.schedule_rounded,
                                  color: Color(0xFF2563EB),
                                  size: 13,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  offer.gracePeriod,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: Color(0xFF334155),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Botões de Ação: "Pedir crédito →" e "Simular"
                  Row(
                    children: [
                      // Botão Principal: Pedir crédito
                      Expanded(
                        flex: 3,
                        child: SizedBox(
                          height: 44,
                          child: ElevatedButton(
                            onPressed: onRequestCredit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF053221),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Pedir crédito',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                SizedBox(width: 6),
                                Icon(Icons.arrow_forward_rounded, size: 15),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 8),

                      // Botão Secundário: Simular
                      Expanded(
                        flex: 2,
                        child: SizedBox(
                          height: 44,
                          child: OutlinedButton(
                            onPressed: onDetails,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF053221),
                              backgroundColor: Colors.white,
                              side: const BorderSide(color: Color(0xFFCDEBD6), width: 1.4),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            child: const Text(
                              'Simular',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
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
}

// Visual do Cartão Físico com chip dourado, contactless, logotipo e bandeira Mastercard
class _RealisticBankCard extends StatelessWidget {
  final CreditOffer offer;
  final bool isSicredi;

  const _RealisticBankCard({
    required this.offer,
    required this.isSicredi,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 104,
      height: 66,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: LinearGradient(
          colors: isSicredi
              ? const [Color(0xFF003820), Color(0xFF001F12)]
              : [offer.cardGradientStart, offer.cardGradientEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
      child: Stack(
        children: [
          // Marca d'água de folha no fundo do cartão
          Positioned(
            bottom: -6,
            left: -4,
            child: Opacity(
              opacity: 0.18,
              child: Icon(
                Icons.eco_rounded,
                size: 40,
                color: isSicredi ? const Color(0xFF4ADE80) : Colors.white,
              ),
            ),
          ),

          Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Topo do cartão: Chip metálico + Contactless + Nome do Banco
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Chip dourado
                  Container(
                    width: 12,
                    height: 9,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5C158),
                      borderRadius: BorderRadius.circular(2),
                      border: Border.all(color: const Color(0xFFFFF2B2), width: 0.3),
                    ),
                  ),
                  const SizedBox(width: 4),
                  // Ondas de aproximação contactless
                  const Icon(
                    Icons.wifi_rounded,
                    color: Colors.white60,
                    size: 9,
                  ),
                  const Spacer(),
                  // Logotipo em miniatura
                  Row(
                    children: [
                      if (isSicredi) ...[
                        const _SicrediPinwheelLogo(size: 8),
                        const SizedBox(width: 2),
                      ],
                      Text(
                        isSicredi ? 'SICREDI' : offer.bankName.split(' ').first.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 6.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // Base do cartão: Dígitos e Bandeira Mastercard
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '••${offer.cardLastDigits}',
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 6.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  // Círculos vermelho e amarelo da Mastercard
                  _MastercardLogoVisual(flag: offer.cardFlag),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Logo autêntico em cata-vento / pinwheel verde da Sicredi
class _SicrediPinwheelLogo extends StatelessWidget {
  final double size;
  const _SicrediPinwheelLogo({this.size = 18});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _SicrediPinwheelPainter(),
      ),
    );
  }
}

class _SicrediPinwheelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF007A33)
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.44;

    for (int i = 0; i < 4; i++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(i * 3.14159 / 2);

      final path = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(r * 0.6, -r * 0.8, r, -r * 0.2)
        ..quadraticBezierTo(r * 0.8, r * 0.4, 0, 0)
        ..close();

      canvas.drawPath(path, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Logotipo em miniatura da bandeira (Mastercard círculos intersecionados)
class _MastercardLogoVisual extends StatelessWidget {
  final String flag;

  const _MastercardLogoVisual({required this.flag});

  @override
  Widget build(BuildContext context) {
    if (flag.contains('Mastercard')) {
      return SizedBox(
        width: 17,
        height: 10,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              child: Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: Color(0xFFEB001B),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: const Color(0xFFF79E1B).withValues(alpha: 0.92),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      );
    } else if (flag.contains('Visa')) {
      return const Text(
        'VISA',
        style: TextStyle(
          color: Colors.white,
          fontSize: 7,
          fontWeight: FontWeight.w900,
          fontStyle: FontStyle.italic,
        ),
      );
    } else {
      return const Text(
        'ELO',
        style: TextStyle(
          color: Colors.white,
          fontSize: 7,
          fontWeight: FontWeight.w900,
        ),
      );
    }
  }
}
