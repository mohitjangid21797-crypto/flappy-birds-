import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Metallic 3D Golden Coin icon with beveled rim, center star emblem,
/// and specular highlight matching the in-game 3D collectible coin.
class CoinIcon extends StatelessWidget {
  const CoinIcon({
    super.key,
    this.size = 15.0,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: const _GoldenCoinIconPainter(),
      ),
    );
  }
}

class _GoldenCoinIconPainter extends CustomPainter {
  const _GoldenCoinIconPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double s = math.min(size.width, size.height);
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double r = s * 0.42;

    // Beveled depth shadow rim
    canvas.drawCircle(
      center + Offset(s * 0.03, s * 0.045),
      r,
      Paint()..color = const Color(0xFF92400E),
    );

    // Outer gold coin rim
    final Rect outerRect = Rect.fromCircle(center: center, radius: r);
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFFFEF08A),
            Color(0xFFF59E0B),
            Color(0xFFB45309),
          ],
        ).createShader(outerRect),
    );
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..color = const Color(0xFF78350F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = (s * 0.045).clamp(0.8, 1.8),
    );

    // Inner coin face
    final double innerR = r * 0.74;
    canvas.drawCircle(
      center,
      innerR,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFFFEF9C3),
            Color(0xFFFBBF24),
            Color(0xFFD97706),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: innerR)),
    );
    canvas.drawCircle(
      center,
      innerR,
      Paint()
        ..color = const Color(0xFFB45309)
        ..style = PaintingStyle.stroke
        ..strokeWidth = (s * 0.032).clamp(0.6, 1.3),
    );

    // Center 5-point star
    final Path star = Path();
    for (int i = 0; i < 10; i++) {
      final double sr = i.isEven ? innerR * 0.64 : innerR * 0.28;
      final double a = -math.pi / 2 + i * (math.pi / 5);
      final double px = center.dx + math.cos(a) * sr;
      final double py = center.dy + math.sin(a) * sr;
      if (i == 0) {
        star.moveTo(px, py);
      } else {
        star.lineTo(px, py);
      }
    }
    star.close();
    canvas.drawPath(star, Paint()..color = const Color(0xFFFFFBEB));
    canvas.drawPath(
      star,
      Paint()
        ..color = const Color(0xFFB45309)
        ..style = PaintingStyle.stroke
        ..strokeWidth = (s * 0.025).clamp(0.5, 1.1)
        ..strokeJoin = StrokeJoin.round,
    );

    // Specular shine
    canvas.save();
    canvas.translate(center.dx - r * 0.34, center.dy - r * 0.42);
    canvas.rotate(-0.55);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: r * 0.42, height: r * 0.2),
      Paint()..color = Colors.white.withValues(alpha: 0.65),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GoldenCoinIconPainter oldDelegate) => false;
}
