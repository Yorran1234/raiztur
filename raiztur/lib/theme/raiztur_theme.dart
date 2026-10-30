import 'package:flutter/material.dart';

class RaizTurTheme {
  // Cores inspiradas na identidade visual raiztur
  static const Color forestGreen = Color(0xFF0E5928);
  static const Color darkForest = Color(0xFF083816);
  static const Color emerald = Color(0xFF16A34A);
  static const Color mintLight = Color(0xFFEAF5EE);
  static const Color amberGold = Color(0xFFF5A623);
  static const Color warmAmber = Color(0xFFD97706);
  static const Color amberLight = Color(0xFFFEF3C7);
  static const Color background = Color(0xFFF7FAF7);
  static const Color cardBg = Colors.white;
  static const Color textDark = Color(0xFF0F172A);
  static const Color textMuted = Color(0xFF64748B);
  static const Color borderLight = Color(0xFFE2E8F0);

  // Widget do Logo estilizado raiztur
  static Widget buildLogo({double size = 26, bool isLight = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Símbolo com gradiente e formato suave
        Container(
          width: size + 6,
          height: size + 6,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0E5928), Color(0xFF157337)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular((size + 6) * 0.28),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0E5928).withValues(alpha: 0.25),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'r',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: size * 0.9,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: -1,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: (size + 6) * 0.16,
                right: (size + 6) * 0.18,
                child: Container(
                  width: (size + 6) * 0.32,
                  height: (size + 6) * 0.18,
                  decoration: BoxDecoration(
                    color: amberGold,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'raiz',
                style: TextStyle(
                  fontSize: size * 0.88,
                  fontWeight: FontWeight.w900,
                  color: isLight ? Colors.white : darkForest,
                  letterSpacing: -0.6,
                ),
              ),
              TextSpan(
                text: 'tur',
                style: TextStyle(
                  fontSize: size * 0.88,
                  fontWeight: FontWeight.w900,
                  color: amberGold,
                  letterSpacing: -0.6,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Header Curvo com grafismos geométricos vetoriais (círculos e arcos)
  static Widget buildCurvedHeader({
    required Widget child,
    double height = 180,
  }) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [darkForest, forestGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          // Grafismos geométricos em linha (estilo referência)
          Positioned.fill(
            child: CustomPaint(
              painter: GeometricHeaderArtPainter(),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

// Pintor de grafismos em linha (círculos, curvas e arcos da referência)
class GeometricHeaderArtPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final goldLinePaint = Paint()
      ..color = RaizTurTheme.amberGold.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    // Círculo grande superior direito
    canvas.drawCircle(Offset(size.width * 0.88, size.height * 0.2), 65, linePaint);
    // Círculo concêntrico dourado
    canvas.drawCircle(Offset(size.width * 0.88, size.height * 0.2), 40, goldLinePaint);

    // Círculo parcial à esquerda
    canvas.drawCircle(Offset(size.width * 0.05, size.height * 0.8), 50, linePaint);

    // Arco orgânico sutil
    final wavePath = Path();
    wavePath.moveTo(size.width * 0.3, 0);
    wavePath.quadraticBezierTo(
      size.width * 0.6,
      size.height * 0.6,
      size.width,
      size.height * 0.45,
    );
    canvas.drawPath(wavePath, linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
