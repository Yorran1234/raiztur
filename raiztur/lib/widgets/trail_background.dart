import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'flow_ui.dart';

/// Fundo vivo da trilha da jornada, nos tons da logo: céu claro esverdeado,
/// sol dourado que respira, morros do Cerrado ao fundo, folhas e brilhos
/// subindo devagar. Fica atrás do conteúdo e não recebe toques.
class TrailBackground extends StatefulWidget {
  const TrailBackground({super.key});

  @override
  State<TrailBackground> createState() => _TrailBackgroundState();
}

class _TrailBackgroundState extends State<TrailBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 24));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Animação contínua só quando o aparelho não pede "reduzir movimento"
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => CustomPaint(painter: _TrailPainter(_c.value), size: Size.infinite),
        ),
      ),
    );
  }
}

class _TrailPainter extends CustomPainter {
  final double t;
  _TrailPainter(this.t);

  static const _leaves = [
    // (x relativo, início relativo, tamanho, velocidade, giro)
    (0.08, 0.05, 18.0, 1.0, 0.6),
    (0.92, 0.30, 22.0, 0.8, -0.5),
    (0.18, 0.55, 14.0, 1.2, 0.9),
    (0.80, 0.75, 16.0, 0.9, -0.8),
    (0.50, 0.15, 12.0, 1.1, 0.4),
    (0.04, 0.85, 20.0, 0.7, -0.3),
    (0.96, 0.60, 13.0, 1.3, 0.7),
  ];

  static const _sparks = [
    (0.25, 0.10), (0.70, 0.22), (0.12, 0.40), (0.88, 0.48),
    (0.40, 0.65), (0.62, 0.82), (0.30, 0.92), (0.78, 0.05),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final wave = math.sin(t * 2 * math.pi);

    // céu: verde bem claro em cima, creme dourado embaixo
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFEFF7F1), Color(0xFFF7FAF4), Color(0xFFFFF8E6)],
          stops: [0, 0.55, 1],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Offset.zero & size),
    );

    // sol dourado que respira no canto de cima
    final sunC = Offset(w * 0.86, h * 0.07);
    final sunR = 150.0 + wave * 14;
    canvas.drawCircle(
      sunC,
      sunR,
      Paint()
        ..shader = RadialGradient(colors: [HubColors.gold.withValues(alpha: 0.32), HubColors.gold.withValues(alpha: 0.0)])
            .createShader(Rect.fromCircle(center: sunC, radius: sunR)),
    );
    canvas.drawCircle(sunC, 26 + wave * 2, Paint()..color = HubColors.gold.withValues(alpha: 0.30));

    // brilho verde suave do outro lado
    final glowC = Offset(w * 0.08, h * 0.48);
    canvas.drawCircle(
      glowC,
      180,
      Paint()
        ..shader = RadialGradient(colors: [HubColors.green.withValues(alpha: 0.10), HubColors.green.withValues(alpha: 0.0)])
            .createShader(Rect.fromCircle(center: glowC, radius: 180)),
    );

    // morros do Cerrado ao fundo, em camadas, balançando de leve
    void hill(double baseY, double amp, double phase, Color color) {
      final path = Path()..moveTo(0, h);
      for (double x = 0; x <= w; x += 8) {
        final y = baseY + math.sin(x / w * 2 * math.pi + phase + t * 2 * math.pi) * amp + math.sin(x / w * 5 * math.pi + phase) * amp * 0.35;
        path.lineTo(x, y);
      }
      path
        ..lineTo(w, h)
        ..close();
      canvas.drawPath(path, Paint()..color = color);
    }

    hill(h * 0.80, 14, 0.0, HubColors.gold.withValues(alpha: 0.10));
    hill(h * 0.86, 12, 1.7, HubColors.green.withValues(alpha: 0.08));
    hill(h * 0.92, 10, 3.1, HubColors.green.withValues(alpha: 0.11));

    // folhas subindo devagar, girando um pouco
    for (final (lx, start, s, speed, spin) in _leaves) {
      final p = (start + t * speed) % 1;
      final y = h * (1.05 - p * 1.15);
      final x = w * lx + math.sin((p + lx) * 4 * math.pi) * 14;
      final alpha = math.sin(p * math.pi) * 0.22;
      _leaf(canvas, Offset(x, y), s, spin * math.sin(p * 2 * math.pi), (lx > 0.5 ? HubColors.green : HubColors.greenEnd).withValues(alpha: alpha));
    }

    // brilhos dourados piscando
    for (var i = 0; i < _sparks.length; i++) {
      final (sx, sy) = _sparks[i];
      final blink = (math.sin((t * 3 + i / _sparks.length) * 2 * math.pi) + 1) / 2;
      final c = Offset(w * sx, h * sy);
      final r = 2.0 + blink * 2.5;
      final paint = Paint()..color = HubColors.gold.withValues(alpha: 0.15 + blink * 0.35);
      canvas.drawCircle(c, r, paint);
      final line = Paint()
        ..color = HubColors.gold.withValues(alpha: 0.10 + blink * 0.25)
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(c.translate(-r * 2.2, 0), c.translate(r * 2.2, 0), line);
      canvas.drawLine(c.translate(0, -r * 2.2), c.translate(0, r * 2.2), line);
    }
  }

  /// Folha simples: duas curvas e uma nervura
  void _leaf(Canvas canvas, Offset c, double s, double angle, Color color) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle);
    final path = Path()
      ..moveTo(0, -s)
      ..quadraticBezierTo(s * 0.75, -s * 0.2, 0, s)
      ..quadraticBezierTo(-s * 0.75, -s * 0.2, 0, -s)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawLine(
      Offset(0, -s * 0.8),
      Offset(0, s * 0.85),
      Paint()
        ..color = Colors.white.withValues(alpha: color.a * 1.2)
        ..strokeWidth = 1,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TrailPainter old) => old.t != t;
}
