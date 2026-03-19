import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

class SafeNetLogo extends StatelessWidget {
  const SafeNetLogo({
    super.key,
    this.markSize = 148,
    this.showWordmark = true,
    this.showTagline = true,
    this.center = true,
    this.textColor,
  });

  final double markSize;
  final bool showWordmark;
  final bool showTagline;
  final bool center;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final alignment =
        center ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignment,
      children: [
        SafeNetLogoMark(size: markSize),
        if (showWordmark) ...[
          const SizedBox(height: 18),
          RichText(
            textAlign: center ? TextAlign.center : TextAlign.start,
            text: TextSpan(
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: textColor ?? AppTheme.textPrimary,
                  ),
              children: const [
                TextSpan(
                  text: 'SafeNet ',
                  style: TextStyle(color: Color(0xFF219C7A)),
                ),
                TextSpan(
                  text: 'AI',
                  style: TextStyle(color: Color(0xFF2FA7E5)),
                ),
              ],
            ),
          ),
        ],
        if (showTagline) ...[
          const SizedBox(height: 8),
          Text(
            'Smart Cybersecurity Assistant',
            textAlign: center ? TextAlign.center : TextAlign.start,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppTheme.textMuted,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ],
    );
  }
}

class SafeNetLogoMark extends StatelessWidget {
  const SafeNetLogoMark({
    super.key,
    this.size = 148,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _SafeNetLogoPainter(),
      ),
    );
  }
}

class _SafeNetLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final shield = Path()
      ..moveTo(size.width * 0.18, size.height * 0.14)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.04,
        size.width * 0.82,
        size.height * 0.14,
      )
      ..lineTo(size.width * 0.82, size.height * 0.5)
      ..quadraticBezierTo(
        size.width * 0.8,
        size.height * 0.77,
        size.width * 0.5,
        size.height * 0.94,
      )
      ..quadraticBezierTo(
        size.width * 0.2,
        size.height * 0.77,
        size.width * 0.18,
        size.height * 0.5,
      )
      ..close();

    final shadowPaint = Paint()
      ..color = const Color(0xFF3E9880).withOpacity(0.18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    canvas.drawPath(
      shield.shift(Offset(0, size.height * 0.03)),
      shadowPaint,
    );

    canvas.save();
    canvas.clipPath(shield);

    final leftRect = Rect.fromLTWH(0, 0, size.width * 0.5, size.height);
    final rightRect =
        Rect.fromLTWH(size.width * 0.5, 0, size.width * 0.5, size.height);

    final leftPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF2FC06E),
          Color(0xFF049B6D),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(leftRect);
    final rightPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF56C4F2),
          Color(0xFF249FE0),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(rightRect);

    canvas.drawRect(leftRect, leftPaint);
    canvas.drawRect(rightRect, rightPaint);

    final glossPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withOpacity(0.28),
          Colors.white.withOpacity(0),
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.4, size.height * 0.25),
          radius: size.width * 0.45,
        ),
      );
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), glossPaint);
    canvas.restore();

    final seamPaint = Paint()
      ..color = Colors.white.withOpacity(0.18)
      ..strokeWidth = size.width * 0.012
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(size.width * 0.5, size.height * 0.12),
      Offset(size.width * 0.5, size.height * 0.93),
      seamPaint,
    );

    final checkPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.125
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final check = Path()
      ..moveTo(size.width * 0.25, size.height * 0.53)
      ..lineTo(size.width * 0.42, size.height * 0.7)
      ..lineTo(size.width * 0.78, size.height * 0.33);
    canvas.drawPath(check, checkPaint);

    final circuitPaint = Paint()
      ..color = const Color(0xFF6FC7E7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.04
      ..strokeCap = StrokeCap.round;
    final nodePaint = Paint()
      ..color = const Color(0xFF6FC7E7)
      ..style = PaintingStyle.fill;

    final nodes = [
      Offset(size.width * 0.82, size.height * 0.2),
      Offset(size.width * 0.94, size.height * 0.28),
      Offset(size.width * 0.88, size.height * 0.42),
    ];
    final stems = [
      [
        Offset(size.width * 0.66, size.height * 0.27),
        Offset(size.width * 0.76, size.height * 0.27),
        nodes[0],
      ],
      [
        Offset(size.width * 0.68, size.height * 0.37),
        Offset(size.width * 0.82, size.height * 0.37),
        nodes[1],
      ],
      [
        Offset(size.width * 0.62, size.height * 0.47),
        Offset(size.width * 0.8, size.height * 0.47),
        nodes[2],
      ],
    ];
    for (final stem in stems) {
      final path = Path()..moveTo(stem.first.dx, stem.first.dy);
      for (final point in stem.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, circuitPaint);
    }
    for (final node in nodes) {
      canvas.drawCircle(node, size.width * 0.055, nodePaint);
      canvas.drawCircle(
        node,
        size.width * 0.028,
        Paint()..color = Colors.white,
      );
    }

    final outlinePaint = Paint()
      ..color = Colors.white.withOpacity(0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.02;
    canvas.drawPath(shield, outlinePaint);

    final highlight = Paint()
      ..shader = SweepGradient(
        startAngle: -math.pi / 4,
        endAngle: math.pi,
        colors: [
          Colors.white.withOpacity(0.0),
          Colors.white.withOpacity(0.18),
          Colors.white.withOpacity(0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: size.width * 0.5));
    canvas.drawPath(shield, highlight);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
