import 'package:material_ui/material_ui.dart';

import 'game_state.dart';

class RankMedalBadge extends StatelessWidget {
  const RankMedalBadge({
    super.key,
    required this.tier,
    this.size = 58.0,
  });

  final MedalTier tier;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: RankMedalPainter(tier: tier),
      ),
    );
  }
}

class RankMedalPainter extends CustomPainter {
  const RankMedalPainter({required this.tier});

  final MedalTier tier;

  @override
  void paint(Canvas canvas, Size size) {
    final double sx = size.width / 36.0;
    final double sy = size.height / 36.0;
    Offset p(double x, double y) => Offset(x * sx, y * sy);

    if (tier == MedalTier.none) {
      final Paint fill = Paint()..color = const Color(0xFFF1F5F9);
      final Paint rim = Paint()
        ..color = const Color(0xFFCBD5E1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = (1.6 * sx).clamp(1.0, 2.6);
      canvas.drawCircle(p(18, 19), 11.5 * sx, fill);
      canvas.drawCircle(p(18, 19), 11.5 * sx, rim);
      canvas.drawLine(
        p(13.5, 19),
        p(22.5, 19),
        Paint()
          ..color = const Color(0xFF94A3B8)
          ..strokeWidth = (2.2 * sx).clamp(1.2, 3.0)
          ..strokeCap = StrokeCap.round,
      );
      return;
    }

    final Color ribbonL;
    final Color ribbonR;
    final Color ribbonStripe;
    final Color rimHi;
    final Color rimMid;
    final Color rimLo;
    final Color faceHi;
    final Color faceMid;
    final Color faceLo;
    final Color strokeCol;

    switch (tier) {
      case MedalTier.platinum:
        ribbonL = const Color(0xFF0F172A);
        ribbonR = const Color(0xFF1E293B);
        ribbonStripe = const Color(0xFF38BDF8);
        rimHi = Colors.white;
        rimMid = const Color(0xFFCBD5E1);
        rimLo = const Color(0xFF64748B);
        faceHi = Colors.white;
        faceMid = const Color(0xFFE2E8F0);
        faceLo = const Color(0xFF94A3B8);
        strokeCol = const Color(0xFF334155);
      case MedalTier.diamond:
        ribbonL = const Color(0xFF1E3A8A);
        ribbonR = const Color(0xFF1D4ED8);
        ribbonStripe = const Color(0xFF7DD3FC);
        rimHi = const Color(0xFFE0F2FE);
        rimMid = const Color(0xFF38BDF8);
        rimLo = const Color(0xFF0369A1);
        faceHi = const Color(0xFFE0F2FE);
        faceMid = const Color(0xFF0EA5E9);
        faceLo = const Color(0xFF075985);
        strokeCol = const Color(0xFF0C4A6E);
      case MedalTier.gold:
        ribbonL = const Color(0xFFB91C1C);
        ribbonR = const Color(0xFF991B1B);
        ribbonStripe = const Color(0xFFFDE68A);
        rimHi = const Color(0xFFFEF3C7);
        rimMid = const Color(0xFFF59E0B);
        rimLo = const Color(0xFFB45309);
        faceHi = const Color(0xFFFEF9C3);
        faceMid = const Color(0xFFFBBF24);
        faceLo = const Color(0xFFD97706);
        strokeCol = const Color(0xFF78350F);
      case MedalTier.silver:
        ribbonL = const Color(0xFF334155);
        ribbonR = const Color(0xFF1E293B);
        ribbonStripe = const Color(0xFFE2E8F0);
        rimHi = Colors.white;
        rimMid = const Color(0xFFCBD5E1);
        rimLo = const Color(0xFF64748B);
        faceHi = const Color(0xFFF8FAFC);
        faceMid = const Color(0xFFCBD5E1);
        faceLo = const Color(0xFF94A3B8);
        strokeCol = const Color(0xFF475569);
      case MedalTier.bronze:
        ribbonL = const Color(0xFF7C2D12);
        ribbonR = const Color(0xFF9A3412);
        ribbonStripe = const Color(0xFFFED7AA);
        rimHi = const Color(0xFFFFEDD5);
        rimMid = const Color(0xFFEA9B56);
        rimLo = const Color(0xFF9A3412);
        faceHi = const Color(0xFFFED7AA);
        faceMid = const Color(0xFFCD7F32);
        faceLo = const Color(0xFF9A3412);
        strokeCol = const Color(0xFF7C2D12);
      case MedalTier.none:
        return;
    }

    // Ribbon
    final Path leftRibbon = Path()
      ..moveTo(10 * sx, 2 * sy)
      ..lineTo(16 * sx, 2 * sy)
      ..lineTo(18 * sx, 10 * sy)
      ..lineTo(13 * sx, 10 * sy)
      ..close();
    canvas.drawPath(leftRibbon, Paint()..color = ribbonL);

    final Path rightRibbon = Path()
      ..moveTo(20 * sx, 2 * sy)
      ..lineTo(26 * sx, 2 * sy)
      ..lineTo(23 * sx, 10 * sy)
      ..lineTo(18 * sx, 10 * sy)
      ..close();
    canvas.drawPath(rightRibbon, Paint()..color = ribbonR);

    final Paint stripePaint = Paint()
      ..color = ribbonStripe.withValues(alpha: 0.85);
    canvas.drawPath(
      Path()
        ..moveTo(12.5 * sx, 2 * sy)
        ..lineTo(14.3 * sx, 2 * sy)
        ..lineTo(16.3 * sx, 10 * sy)
        ..lineTo(14.8 * sx, 10 * sy)
        ..close(),
      stripePaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(21.7 * sx, 2 * sy)
        ..lineTo(23.5 * sx, 2 * sy)
        ..lineTo(21.2 * sx, 10 * sy)
        ..lineTo(19.7 * sx, 10 * sy)
        ..close(),
      stripePaint,
    );

    // Outer metallic rim
    final Rect medalRect = Rect.fromCircle(center: p(18, 21), radius: 12 * sx);
    canvas.drawCircle(
      p(18, 22),
      12 * sx,
      Paint()..color = const Color(0x330F2744),
    );
    canvas.drawCircle(
      p(18, 21),
      12 * sx,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[rimHi, rimMid, rimLo],
        ).createShader(medalRect),
    );
    canvas.drawCircle(
      p(18, 21),
      12 * sx,
      Paint()
        ..color = strokeCol
        ..style = PaintingStyle.stroke
        ..strokeWidth = (1.4 * sx).clamp(0.9, 2.2),
    );

    // Inner medallion face
    final Rect faceRect = Rect.fromCircle(center: p(18, 21), radius: 9.2 * sx);
    canvas.drawCircle(
      p(18, 21),
      9.2 * sx,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[faceHi, faceMid, faceLo],
        ).createShader(faceRect),
    );

    // Tier emblem centerpiece
    if (tier == MedalTier.diamond) {
      final Path gem = Path()
        ..moveTo(14 * sx, 16 * sy)
        ..lineTo(22 * sx, 16 * sy)
        ..lineTo(25 * sx, 19.8 * sy)
        ..lineTo(18 * sx, 27.2 * sy)
        ..lineTo(11 * sx, 19.8 * sy)
        ..close();
      canvas.drawPath(gem, Paint()..color = const Color(0xFFE0F2FE));
      canvas.drawPath(
        Path()
          ..moveTo(14 * sx, 16 * sy)
          ..lineTo(22 * sx, 16 * sy)
          ..lineTo(20.2 * sx, 19.8 * sy)
          ..lineTo(15.8 * sx, 19.8 * sy)
          ..close(),
        Paint()..color = Colors.white,
      );
      canvas.drawPath(
        Path()
          ..moveTo(15.8 * sx, 19.8 * sy)
          ..lineTo(20.2 * sx, 19.8 * sy)
          ..lineTo(18 * sx, 27.2 * sy)
          ..close(),
        Paint()..color = const Color(0xFF0284C7),
      );
      canvas.drawPath(
        gem,
        Paint()
          ..color = const Color(0xFF0C4A6E)
          ..style = PaintingStyle.stroke
          ..strokeWidth = (1.0 * sx).clamp(0.7, 1.6),
      );
    } else if (tier == MedalTier.silver) {
      final Path shield = Path()
        ..moveTo(18 * sx, 15.1 * sy)
        ..lineTo(22.2 * sx, 17 * sy)
        ..lineTo(21.4 * sx, 22.3 * sy)
        ..lineTo(18 * sx, 25.7 * sy)
        ..lineTo(14.6 * sx, 22.3 * sy)
        ..lineTo(13.8 * sx, 17 * sy)
        ..close();
      canvas.drawPath(shield, Paint()..color = Colors.white);
      canvas.drawPath(
        shield,
        Paint()
          ..color = const Color(0xFF475569)
          ..style = PaintingStyle.stroke
          ..strokeWidth = (1.1 * sx).clamp(0.7, 1.8),
      );
    } else {
      if (tier == MedalTier.platinum) {
        final Path crown = Path()
          ..moveTo(14 * sx, 14.3 * sy)
          ..lineTo(15.2 * sx, 12 * sy)
          ..lineTo(18 * sx, 13.7 * sy)
          ..lineTo(20.8 * sx, 12 * sy)
          ..lineTo(22 * sx, 14.3 * sy)
          ..close();
        canvas.drawPath(crown, Paint()..color = const Color(0xFF0284C7));
      }
      final Path star = Path()
        ..moveTo(18 * sx, 15.0 * sy)
        ..lineTo(19.6 * sx, 18.5 * sy)
        ..lineTo(23.5 * sx, 18.9 * sy)
        ..lineTo(20.6 * sx, 21.5 * sy)
        ..lineTo(21.4 * sx, 25.3 * sy)
        ..lineTo(18 * sx, 23.3 * sy)
        ..lineTo(14.6 * sx, 25.3 * sy)
        ..lineTo(15.4 * sx, 21.5 * sy)
        ..lineTo(12.5 * sx, 18.9 * sy)
        ..lineTo(16.4 * sx, 18.5 * sy)
        ..close();
      final Color starFill = switch (tier) {
        MedalTier.platinum => Colors.white,
        MedalTier.gold => const Color(0xFFFFFBEB),
        MedalTier.bronze => const Color(0xFFFFEDD5),
        _ => Colors.white,
      };
      final Color starBorder = switch (tier) {
        MedalTier.platinum => const Color(0xFF0284C7),
        MedalTier.gold => const Color(0xFF92400E),
        MedalTier.bronze => const Color(0xFF7C2D12),
        _ => strokeCol,
      };
      canvas.drawPath(star, Paint()..color = starFill);
      canvas.drawPath(
        star,
        Paint()
          ..color = starBorder
          ..style = PaintingStyle.stroke
          ..strokeWidth = (1.0 * sx).clamp(0.7, 1.6),
      );
    }
  }

  @override
  bool shouldRepaint(covariant RankMedalPainter oldDelegate) {
    return oldDelegate.tier != tier;
  }
}
