import 'package:flutter/material.dart';

class RaizTurTheme {
  // Paleta de cores extraída fielmente do Figma (Page content.svg e Main navigation.svg)
  static const Color forestGreen = Color(0xFF105B2C); // Verde principal das ações e destaques
  static const Color darkForest = Color(0xFF123524);  // Verde escuro dos títulos principais
  static const Color cardDark = Color(0xFF063D26);    // Fundo do mini cartão de crédito
  static const Color mintLight = Color(0xFFEAF3EC);   // Fundo de pills, categorias e abas ativas
  static const Color amberGold = Color(0xFFFFB511);   // Dourado do sol, chips e estrelas
  static const Color amberLight = Color(0xFFFFF3CD);  // Fundo de tags de valor e mais procurado
  static const Color borderLight = Color(0xFFDFE8E0); // Bordas de cards, busca e divisores
  static const Color borderMedium = Color(0xFFCBDACD);// Bordas de botões secundários
  static const Color textMuted = Color(0xFF718078);   // Textos secundários e descrições
  static const Color textDark = Color(0xFF123524);    // Textos principais e cabeçalhos
  static const Color background = Color(0xFFFFFFFF);  // Fundo limpo e moderno da tela
  static const Color cardBg = Colors.white;
  static const Color redAccent = Color(0xFFE92D29);   // Círculo vermelho do Mastercard

  // Widget do Logo RaizTur com imagem dos assets e compatibilidade retroativa
  static Widget buildLogo({
    double size = 48,
    double radius = 14,
    bool isLight = false,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isLight ? Colors.white : const Color(0xFF0E5928),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.asset(
          'assets/logo_raiztur.jpeg',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Center(
              child: Text(
                'r',
                style: TextStyle(
                  fontSize: size * 0.75,
                  fontWeight: FontWeight.w900,
                  color: isLight ? darkForest : Colors.white,
                  fontFamily: 'Roboto',
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // Header Padrão Autêntico RaizTur (Logo + Nome + Sino Notificações + Perfil)
  static Widget buildStandardHeader(BuildContext context, {VoidCallback? onProfileTap}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Lado Esquerdo: Ícone da logo + texto "raiztur"
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFF0E5928),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    'assets/logo_raiztur.jpeg',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Center(
                      child: Text('r', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text.rich(
                const TextSpan(
                  children: [
                    TextSpan(
                      text: 'raiz',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF105B2C),
                        letterSpacing: -0.5,
                      ),
                    ),
                    TextSpan(
                      text: 'tur',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFFFB511),
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Lado Direito: Sino com indicador amarelo + Perfil com fundo verde suave
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFDFE8E0),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(
                      Icons.notifications_none_rounded,
                      color: Color(0xFF133625),
                      size: 21,
                    ),
                    Positioned(
                      top: 7,
                      right: 8,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFFB511),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              InkWell(
                onTap: onProfileTap,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEAF5EE),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_outline_rounded,
                    color: Color(0xFF105B2C),
                    size: 21,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Header Curvo para outras telas (compatibilidade total)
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
          Positioned.fill(
            child: CustomPaint(
              painter: const GeometricHeaderArtPainter(),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

// Pintor de grafismos em linha (círculos, curvas e arcos)
class GeometricHeaderArtPainter extends CustomPainter {
  const GeometricHeaderArtPainter();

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

    canvas.drawCircle(Offset(size.width * 0.88, size.height * 0.2), 65, linePaint);
    canvas.drawCircle(Offset(size.width * 0.88, size.height * 0.2), 40, goldLinePaint);
    canvas.drawCircle(Offset(size.width * 0.05, size.height * 0.8), 50, linePaint);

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

// Pintor do grafismo botânico (folha estilizada com sol dourado) do cabeçalho da Home
class HeroBotanicalLeafPainter extends CustomPainter {
  const HeroBotanicalLeafPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Sol dourado
    final sunPaint = Paint()
      ..color = RaizTurTheme.amberGold
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(size.width * 0.78, size.height * 0.22), 14, sunPaint);

    // 2. Contorno da folha curva botânica (estilo SVG original)
    final leafPaint = Paint()
      ..color = RaizTurTheme.borderMedium
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final leafFillPaint = Paint()
      ..color = RaizTurTheme.mintLight.withValues(alpha: 0.45)
      ..style = PaintingStyle.fill;

    final leafPath = Path();
    leafPath.moveTo(size.width * 0.15, size.height * 0.95);
    leafPath.quadraticBezierTo(
      size.width * 0.15,
      size.height * 0.10,
      size.width * 0.95,
      size.height * 0.05,
    );
    leafPath.quadraticBezierTo(
      size.width * 0.85,
      size.height * 0.95,
      size.width * 0.15,
      size.height * 0.95,
    );
    leafPath.close();

    canvas.drawPath(leafPath, leafFillPaint);
    canvas.drawPath(leafPath, leafPaint);

    // 3. Nervura central da folha
    final veinPaint = Paint()
      ..color = RaizTurTheme.forestGreen.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    final mainVein = Path();
    mainVein.moveTo(size.width * 0.15, size.height * 0.95);
    mainVein.quadraticBezierTo(
      size.width * 0.50,
      size.height * 0.55,
      size.width * 0.95,
      size.height * 0.05,
    );
    canvas.drawPath(mainVein, veinPaint);

    // 4. Nervuras laterais
    final ribPaint = Paint()
      ..color = RaizTurTheme.forestGreen.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(size.width * 0.42, size.height * 0.68),
      Offset(size.width * 0.42, size.height * 0.38),
      ribPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.62, size.height * 0.44),
      Offset(size.width * 0.88, size.height * 0.44),
      ribPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
