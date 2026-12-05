import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Glossy 3D Ruby Heart icon for the 3-heart lifeline HUD.
/// Renders a vibrant 3D beveled red heart when active, or a muted empty socket when lost.
class HeartIcon extends StatelessWidget {
  const HeartIcon({
    super.key,
    this.size = 15.0,
    this.filled = true,
  });

  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Opacity(
        opacity: filled ? 1.0 : 0.45,
        child: CustomPaint(
          painter: _Heart3DPainter(filled: filled),
        ),
      ),
    );
  }
}

class _Heart3DPainter extends CustomPainter {
  const _Heart3DPainter({required this.filled});

  final bool filled;

  Path _buildHeartPath(Size size, {Offset offset = Offset.zero}) {
    final double w = size.width;
    final double h = size.height;
    final Path p = Path();
    p.moveTo(w * 0.50 + offset.dx, h * 0.84 + offset.dy);
    p.cubicTo(
      w * 0.14 + offset.dx,
      h * 0.61 + offset.dy,
      w * 0.10 + offset.dx,
      h * 0.31 + offset.dy,
      w * 0.25 + offset.dx,
      h * 0.20 + offset.dy,
    );
    p.cubicTo(
      w * 0.36 + offset.dx,
      h * 0.12 + offset.dy,
      w * 0.46 + offset.dx,
      h * 0.18 + offset.dy,
      w * 0.50 + offset.dx,
      h * 0.26 + offset.dy,
    );
    p.cubicTo(
      w * 0.54 + offset.dx,
      h * 0.18 + offset.dy,
      w * 0.64 + offset.dx,
      h * 0.12 + offset.dy,
      w * 0.75 + offset.dx,
      h * 0.20 + offset.dy,
    );
    p.cubicTo(
      w * 0.90 + offset.dx,
      h * 0.31 + offset.dy,
      w * 0.86 + offset.dx,
      h * 0.61 + offset.dy,
      w * 0.50 + offset.dx,
      h * 0.84 + offset.dy,
    );
    p.close();
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double s = math.min(size.width, size.height);
    final Path shadowPath = _buildHeartPath(
      size,
      offset: Offset(s * 0.025, s * 0.045),
    );
    canvas.drawPath(
      shadowPath,
      Paint()
        ..color = (filled ? const Color(0xFF881337) : const Color(0xFF64748B))
            .withValues(alpha: filled ? 0.52 : 0.28),
    );

    final Path bodyPath = _buildHeartPath(size);
    final Rect bounds = Offset.zero & size;
    canvas.drawPath(
      bodyPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: filled
              ? const <Color>[
                  Color(0xFFFDA4AF),
                  Color(0xFFF43F5E),
                  Color(0xFFE11D48),
                  Color(0xFF9F1239),
                ]
              : const <Color>[
                  Color(0xFFE2E8F0),
                  Color(0xFF94A3B8),
                ],
        ).createShader(bounds),
    );

    canvas.drawPath(
      bodyPath,
      Paint()
        ..color = filled ? const Color(0xFF881337) : const Color(0xFF64748B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = (s * 0.055).clamp(0.8, 1.8)
        ..strokeJoin = StrokeJoin.round,
    );

    if (filled) {
      canvas.save();
      canvas.translate(size.width * 0.32, size.height * 0.30);
      canvas.rotate(-0.48);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: s * 0.18,
          height: s * 0.09,
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.7),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _Heart3DPainter oldDelegate) {
    return oldDelegate.filled != filled;
  }
}
