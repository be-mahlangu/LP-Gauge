import 'package:flutter/material.dart';

enum LpgGaugeState {
  normal,
  caution,
  critical,
}

class LpgCylinderGauge extends StatelessWidget {
  const LpgCylinderGauge({
    super.key,
    required this.fillPercentage,
    this.width = 120,
    this.height = 170,
  });

  final double fillPercentage;
  final double width;
  final double height;

  static double clampFillPercentage(double value) {
    if (value < 0) {
      return 0;
    }
    if (value > 100) {
      return 100;
    }
    return value;
  }

  static LpgGaugeState stateForPercentage(double percentage) {
    final clampedPercentage = clampFillPercentage(percentage);

    if (clampedPercentage > 15.0) {
      return LpgGaugeState.normal;
    }
    if (clampedPercentage > 5.0) {
      return LpgGaugeState.caution;
    }
    return LpgGaugeState.critical;
  }

  static Color fillColorForState(LpgGaugeState state) {
    switch (state) {
      case LpgGaugeState.normal:
        return const Color(0xFFEEC033);
      case LpgGaugeState.caution:
        return const Color(0xFFF59E0B);
      case LpgGaugeState.critical:
        return const Color(0xFFDC2626);
    }
  }

  @override
  Widget build(BuildContext context) {
    final clampedValue = clampFillPercentage(fillPercentage);
    final gaugeState = stateForPercentage(clampedValue);
    final borderColor = const Color(0xFF0B2347);
    final emptyColor = const Color(0xFFF4F5F7);
    final fillColor = fillColorForState(gaugeState);

    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _LpgCylinderPainter(
          fillPercentage: clampedValue,
          borderColor: borderColor,
          emptyColor: emptyColor,
          fillColor: fillColor,
        ),
      ),
    );
  }
}

class _LpgCylinderPainter extends CustomPainter {
  _LpgCylinderPainter({
    required this.fillPercentage,
    required this.borderColor,
    required this.emptyColor,
    required this.fillColor,
  });

  final double fillPercentage;
  final Color borderColor;
  final Color emptyColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = 4.0;
    final bodyRect = Rect.fromLTWH(18, 18, size.width - 36, size.height - 36);
    final innerBodyRect = Rect.fromLTWH(
      bodyRect.left + 8,
      bodyRect.top + 8,
      bodyRect.width - 16,
      bodyRect.height - 16,
    );

    final outerPath = Path()
      ..moveTo(bodyRect.left + 18, bodyRect.top)
      ..lineTo(bodyRect.right - 18, bodyRect.top)
      ..quadraticBezierTo(bodyRect.right, bodyRect.top, bodyRect.right, bodyRect.top + 18)
      ..lineTo(bodyRect.right, bodyRect.bottom - 18)
      ..quadraticBezierTo(bodyRect.right, bodyRect.bottom, bodyRect.right - 18, bodyRect.bottom)
      ..lineTo(bodyRect.left + 18, bodyRect.bottom)
      ..quadraticBezierTo(bodyRect.left, bodyRect.bottom, bodyRect.left, bodyRect.bottom - 18)
      ..lineTo(bodyRect.left, bodyRect.top + 18)
      ..quadraticBezierTo(bodyRect.left, bodyRect.top, bodyRect.left + 18, bodyRect.top)
      ..close();

    final neckRect = Rect.fromLTWH(
      size.width / 2 - 18,
      0,
      36,
      22,
    );

    final neckPath = Path()..addRRect(
      RRect.fromRectAndRadius(
        neckRect,
        const Radius.circular(8),
      ),
    );

    final capPath = Path()..addRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width / 2 - 30, -2, 60, 18),
        const Radius.circular(10),
      ),
    );

    final emptyFillRect = Rect.fromLTWH(
      innerBodyRect.left,
      innerBodyRect.top,
      innerBodyRect.width,
      innerBodyRect.height,
    );

    final normalizedFill = fillPercentage.clamp(0.0, 100.0) / 100;
    final fillHeight = innerBodyRect.height * normalizedFill;
    final fillRect = Rect.fromLTWH(
      innerBodyRect.left,
      innerBodyRect.bottom - fillHeight,
      innerBodyRect.width,
      fillHeight,
    );

    final paintBackground = Paint()..color = emptyColor;
    final paintFill = Paint()..color = fillColor;
    final paintBorder = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawPath(capPath, paintBorder);
    canvas.drawPath(neckPath, paintBorder);
    canvas.drawPath(outerPath, paintBorder);
    canvas.drawRRect(RRect.fromRectAndRadius(emptyFillRect, const Radius.circular(18)), paintBackground);
    canvas.drawRRect(RRect.fromRectAndRadius(fillRect, const Radius.circular(18)), paintFill);

    final topPlate = RRect.fromRectAndRadius(
      Rect.fromLTWH(bodyRect.left + 12, bodyRect.top - 2, bodyRect.width - 24, 12),
      const Radius.circular(10),
    );
    canvas.drawRRect(topPlate, paintBorder);

    final topLip = RRect.fromRectAndRadius(
      Rect.fromLTWH(bodyRect.left + 6, bodyRect.top - 4, bodyRect.width - 12, 10),
      const Radius.circular(8),
    );
    canvas.drawRRect(topLip, Paint()..color = borderColor);
  }

  @override
  bool shouldRepaint(covariant _LpgCylinderPainter oldDelegate) {
    return oldDelegate.fillPercentage != fillPercentage || oldDelegate.fillColor != fillColor;
  }
}
