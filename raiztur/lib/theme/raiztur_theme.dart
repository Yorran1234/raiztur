import 'package:flutter/material.dart';
import '../models/credit_application.dart';
import '../navigation/flow_controller.dart';
import '../screens/credit_tracking_page.dart';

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

          // Lado Direito: Sino com indicador amarelo/verde (propostas ou passos em andamento) + Perfil
          Row(
            children: [
              AnimatedBuilder(
                animation: Listenable.merge([
                  ProposalNotifier.proposals,
                  FlowController.instance,
                ]),
                builder: (ctx, _) {
                  final hasProposals = ProposalNotifier.proposals.value.isNotEmpty;
                  final inProgress = FlowController.instance.inProgress;
                  final hasAlerts = hasProposals || inProgress.isNotEmpty;

                  return InkWell(
                    onTap: () => showNotificationBalloon(context),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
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
                          Icon(
                            hasAlerts
                                ? Icons.notifications_active_rounded
                                : Icons.notifications_none_rounded,
                            color: const Color(0xFF133625),
                            size: 21,
                          ),
                          // Ponto amarelo se houver proposta solicitada ou passos para continuar
                          if (hasAlerts)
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
                  );
                },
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

  // Diálogo em Balão para exibir passos a continuar e status da proposta
  static void showNotificationBalloon(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.22),
      builder: (dialogCtx) {
        return AnimatedBuilder(
          animation: Listenable.merge([
            ProposalNotifier.proposals,
            FlowController.instance,
          ]),
          builder: (ctx, _) {
            final proposals = ProposalNotifier.proposals.value;
            final inProgress = FlowController.instance.inProgress;
            final hasProposal = proposals.isNotEmpty;
            final latestProposal = hasProposal ? proposals.first : null;
            final hasContent = hasProposal || inProgress.isNotEmpty;

            return SafeArea(
              child: Stack(
                children: [
                  Positioned(
                    top: 66,
                    right: 16,
                    left: 20,
                    child: Material(
                      color: Colors.transparent,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // Triângulo do balão apontando diretamente para o sino
                          Padding(
                            padding: const EdgeInsets.only(right: 68),
                            child: CustomPaint(
                              size: const Size(14, 8),
                              painter: _NotificationBubbleTrianglePainter(
                                color: Colors.white,
                              ),
                            ),
                          ),
                          // Corpo do Balão com sombra e acabamento premium
                          Container(
                            width: double.infinity,
                            constraints: const BoxConstraints(maxHeight: 520),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFFDFE8E0),
                                width: 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF133625).withValues(alpha: 0.12),
                                  blurRadius: 24,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (!hasContent)
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: const BoxDecoration(
                                            color: Color(0xFFF1F5F2),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.notifications_none_rounded,
                                            color: Color(0xFF718078),
                                            size: 22,
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        const Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                'Sem notificações',
                                                style: TextStyle(
                                                  fontSize: 14.5,
                                                  fontWeight: FontWeight.w800,
                                                  color: Color(0xFF133625),
                                                ),
                                              ),
                                              SizedBox(height: 3),
                                              Text(
                                                'Você não tem passos em andamento ou propostas pendentes.',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Color(0xFF718078),
                                                  height: 1.25,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),

                                  // Seção 1: Passos em andamento para continuar
                                  if (inProgress.isNotEmpty) ...[
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFEAF5EE),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.play_circle_fill_rounded, size: 12, color: Color(0xFF105B2C)),
                                              SizedBox(width: 4),
                                              Text(
                                                'CONTINUAR PASSOS',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w900,
                                                  color: Color(0xFF105B2C),
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    ...inProgress.map((session) {
                                      final top = session.stack.last;
                                      final where = [if (session.stack.length > 1) top.title, if (top.status.value != null) top.status.value!].join(' • ');
                                      return Padding(
                                        padding: const EdgeInsets.only(bottom: 8),
                                        child: Material(
                                          color: const Color(0xFFF7FAF8),
                                          borderRadius: BorderRadius.circular(14),
                                          child: InkWell(
                                            borderRadius: BorderRadius.circular(14),
                                            onTap: () {
                                              Navigator.of(dialogCtx).pop();
                                              FlowController.instance.openSession(
                                                id: session.id,
                                                title: session.title,
                                                icon: session.icon,
                                                color: session.color,
                                                root: () => session.stack.first,
                                              );
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.all(12),
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(14),
                                                border: Border.all(color: const Color(0xFFDFE8E0), width: 1.1),
                                              ),
                                              child: Row(
                                                children: [
                                                  Container(
                                                    width: 36,
                                                    height: 36,
                                                    decoration: BoxDecoration(
                                                      color: session.color.withValues(alpha: 0.15),
                                                      borderRadius: BorderRadius.circular(10),
                                                    ),
                                                    child: Icon(session.icon, color: session.color, size: 19),
                                                  ),
                                                  const SizedBox(width: 10),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          'Continuar: ${session.title}',
                                                          style: const TextStyle(
                                                            fontSize: 13.5,
                                                            fontWeight: FontWeight.w800,
                                                            color: Color(0xFF133625),
                                                          ),
                                                        ),
                                                        const SizedBox(height: 2),
                                                        Text(
                                                          where.isEmpty ? 'Toque para continuar de onde parou' : where,
                                                          style: const TextStyle(
                                                            fontSize: 11.5,
                                                            color: Color(0xFF718078),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  const Icon(Icons.arrow_forward_ios_rounded, size: 13, color: Color(0xFF105B2C)),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    }),
                                  ],

                                  if (inProgress.isNotEmpty && hasProposal) ...[
                                    const SizedBox(height: 8),
                                    const Divider(color: Color(0xFFDFE8E0), height: 16),
                                    const SizedBox(height: 4),
                                  ],

                                  // Seção 2: Status da Proposta
                                  if (hasProposal) ...[
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFEAF5EE),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.access_time_filled_rounded, size: 12, color: Color(0xFF105B2C)),
                                              SizedBox(width: 4),
                                              Text(
                                                'STATUS DA PROPOSTA',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w900,
                                                  color: Color(0xFF105B2C),
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Text(
                                          latestProposal!.protocol,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF718078),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      latestProposal.lineName,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xFF133625),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${latestProposal.bankName} • R\$ ${latestProposal.requestedAmount.toStringAsFixed(0)} (${latestProposal.installments}x)',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF105B2C),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF7FAF8),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: const Color(0xFFE5EDE8)),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.check_circle_rounded, size: 16, color: Color(0xFF105B2C)),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              '${latestProposal.statusLabel}: Dossiê enviado e em análise pelo banco parceiro.',
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                color: Color(0xFF133625),
                                                fontWeight: FontWeight.w600,
                                                height: 1.25,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        onPressed: () {
                                          Navigator.pop(dialogCtx);
                                          CreditTrackingPage.open(context);
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFF105B2C),
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(vertical: 10),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                          elevation: 0,
                                        ),
                                        icon: const Icon(Icons.timeline_rounded, size: 16),
                                        label: const Text(
                                          'Ver andamento completo',
                                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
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

// Pintor do triângulo superior que aponta para o ícone de notificações
class _NotificationBubbleTrianglePainter extends CustomPainter {
  final Color color;
  _NotificationBubbleTrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, size.height);
    path.lineTo(size.width / 2, 0);
    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
