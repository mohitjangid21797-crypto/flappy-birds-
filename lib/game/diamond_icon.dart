import 'package:material_ui/material_ui.dart';

/// Multi-faceted sapphire/aqua crystal diamond icon matching Free Fire-style
/// rare currency gems (table facet, bezel triangles, pavilion facets, and
/// specular twinkle highlight).
class DiamondIcon extends StatelessWidget {
  const DiamondIcon({
    super.key,
    this.size = 14.0,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: const _DiamondGemPainter(),
      ),
    );
  }
}

class _DiamondGemPainter extends CustomPainter {
  const _DiamondGemPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double sx = size.width / 32.0;
    final double sy = size.height / 32.0;

    Offset p(double x, double y) => Offset(x * sx, y * sy);

    final Path outer = Path()
      ..moveTo(8 * sx, 5 * sy)
      ..lineTo(24 * sx, 5 * sy)
      ..lineTo(30 * sx, 13 * sy)
      ..lineTo(16 * sx, 29 * sy)
      ..lineTo(2 * sx, 13 * sy)
      ..close();

    // Soft crystal drop shadow
    canvas.drawPath(
      outer.shift(Offset(0, 1.0 * sy)),
      Paint()..color = const Color(0x450284C7),
    );

    // Crown left bevel
    final Path crownLeft = Path()
      ..moveTo(8 * sx, 5 * sy)
      ..lineTo(11 * sx, 13 * sy)
      ..lineTo(2 * sx, 13 * sy)
      ..close();
    canvas.drawPath(
      crownLeft,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: const <Color>[Color(0xFFE0F2FE), Color(0xFF38BDF8)],
        ).createShader(Rect.fromPoints(p(2, 5), p(11, 13))),
    );

    // Crown inner-left bright highlight facet
    final Path crownInnerLeft = Path()
      ..moveTo(8 * sx, 5 * sy)
      ..lineTo(16 * sx, 5 * sy)
      ..lineTo(11 * sx, 13 * sy)
      ..close();
    canvas.drawPath(crownInnerLeft, Paint()..color = const Color(0xFFF0F9FF));

    // Crown center table facet
    final Path crownTable = Path()
      ..moveTo(16 * sx, 5 * sy)
      ..lineTo(24 * sx, 5 * sy)
      ..lineTo(21 * sx, 13 * sy)
      ..lineTo(11 * sx, 13 * sy)
      ..close();
    canvas.drawPath(
      crownTable,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: const <Color>[
            Color(0xFFFFFFFF),
            Color(0xFFBAE6FD),
            Color(0xFF38BDF8),
          ],
        ).createShader(Rect.fromPoints(p(11, 5), p(24, 13))),
    );

    // Crown right bevel
    final Path crownRight = Path()
      ..moveTo(24 * sx, 5 * sy)
      ..lineTo(30 * sx, 13 * sy)
      ..lineTo(21 * sx, 13 * sy)
      ..close();
    canvas.drawPath(
      crownRight,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: const <Color>[Color(0xFF7DD3FC), Color(0xFF0284C7)],
        ).createShader(Rect.fromPoints(p(21, 5), p(30, 13))),
    );

    // Pavilion left
    final Path pavLeft = Path()
      ..moveTo(2 * sx, 13 * sy)
      ..lineTo(11 * sx, 13 * sy)
      ..lineTo(16 * sx, 29 * sy)
      ..close();
    canvas.drawPath(
      pavLeft,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const <Color>[Color(0xFF38BDF8), Color(0xFF0369A1)],
        ).createShader(Rect.fromPoints(p(2, 13), p(16, 29))),
    );

    // Pavilion center core
    final Path pavCenter = Path()
      ..moveTo(11 * sx, 13 * sy)
      ..lineTo(21 * sx, 13 * sy)
      ..lineTo(16 * sx, 29 * sy)
      ..close();
    canvas.drawPath(
      pavCenter,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const <Color>[
            Color(0xFF7DD3FC),
            Color(0xFF0EA5E9),
            Color(0xFF075985),
          ],
        ).createShader(Rect.fromPoints(p(11, 13), p(21, 29))),
    );

    // Pavilion right shadow
    final Path pavRight = Path()
      ..moveTo(21 * sx, 13 * sy)
      ..lineTo(30 * sx, 13 * sy)
      ..lineTo(16 * sx, 29 * sy)
      ..close();
    canvas.drawPath(
      pavRight,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const <Color>[Color(0xFF0284C7), Color(0xFF0C4A6E)],
        ).createShader(Rect.fromPoints(p(21, 13), p(30, 29))),
    );

    // Crisp internal facet edges
    final Paint seamPaint = Paint()
      ..color = const Color(0xADE0F2FE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (0.9 * sx).clamp(0.6, 1.8)
      ..strokeJoin = StrokeJoin.round;
    canvas.drawLine(p(2, 13), p(30, 13), seamPaint);
    canvas.drawLine(p(8, 5), p(11, 13), seamPaint);
    canvas.drawLine(p(11, 13), p(16, 29), seamPaint);
    canvas.drawLine(p(21, 13), p(16, 29), seamPaint);
    canvas.drawLine(p(24, 5), p(21, 13), seamPaint);
    canvas.drawLine(p(16, 5), p(11, 13), seamPaint);
    canvas.drawLine(p(16, 5), p(21, 13), seamPaint);

    // Outer deep sapphire rim outline
    canvas.drawPath(
      outer,
      Paint()
        ..color = const Color(0xFF0C4A6E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = (1.45 * sx).clamp(0.9, 2.4)
        ..strokeJoin = StrokeJoin.round,
    );

    // 4-point specular glint star
    final Path glint = Path()
      ..moveTo(11 * sx, 4.2 * sy)
      ..lineTo(11.7 * sx, 6.3 * sy)
      ..lineTo(13.8 * sx, 7 * sy)
      ..lineTo(11.7 * sx, 7.7 * sy)
      ..lineTo(11 * sx, 9.8 * sy)
      ..lineTo(10.3 * sx, 7.7 * sy)
      ..lineTo(8.2 * sx, 7 * sy)
      ..lineTo(10.3 * sx, 6.3 * sy)
      ..close();
    canvas.drawPath(glint, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _DiamondGemPainter oldDelegate) => false;
}
