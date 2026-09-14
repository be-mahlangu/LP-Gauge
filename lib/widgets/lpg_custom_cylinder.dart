import 'package:flutter/material.dart';

/// Simplified vector-style LPG cylinder visualization.
/// 
/// Represents a recognizable CADAC-style 9kg household LPG cylinder with:
/// - Protective upper handle/collar
/// - Narrower upper/shoulder area
/// - Rounded LPG cylinder body
/// - Appropriate lower/base shape
/// 
/// Fill direction: bottom → top
/// Colors: Normal (gold), Caution (orange at 15%), Critical (red at 5%)
class LpgCustomCylinder extends StatefulWidget {
  const LpgCustomCylinder({
    super.key,
    required this.fillPercentage,
    this.width = 120,
    this.height = 170,
    this.animationDuration = const Duration(milliseconds: 700),
  });

  final double fillPercentage;
  final double width;
  final double height;
  final Duration animationDuration;

  static double clampFillPercentage(double value) {
    if (value < 0) return 0;
    if (value > 100) return 100;
    return value;
  }

  static Color fillColorForPercentage(double percentage) {
    final clamped = clampFillPercentage(percentage);
    if (clamped > 15.0) {
      return const Color(0xFFEEC033); // Gold - Normal
    }
    if (clamped > 5.0) {
      return const Color(0xFFF59E0B); // Orange - Caution
    }
    return const Color(0xFFDC2626); // Red - Critical
  }

  @override
  State<LpgCustomCylinder> createState() => _LpgCustomCylinderState();
}

class _LpgCustomCylinderState extends State<LpgCustomCylinder>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fillAnimation;
  double _previousFillPercentage = 0;

  @override
  void initState() {
    super.initState();
    _previousFillPercentage = widget.fillPercentage;
    
    _animationController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );

    _fillAnimation = Tween<double>(
      begin: 0,
      end: LpgCustomCylinder.clampFillPercentage(widget.fillPercentage),
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeInOutCubic));

    _animationController.forward();
  }

  @override
  void didUpdateWidget(LpgCustomCylinder oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (oldWidget.fillPercentage != widget.fillPercentage) {
      _previousFillPercentage = oldWidget.fillPercentage;
      
      _fillAnimation = Tween<double>(
        begin: LpgCustomCylinder.clampFillPercentage(_previousFillPercentage),
        end: LpgCustomCylinder.clampFillPercentage(widget.fillPercentage),
      ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeInOutCubic));

      _animationController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: AnimatedBuilder(
        animation: _fillAnimation,
        builder: (context, child) {
          return CustomPaint(
            painter: _LpgCylinderPainter(
              fillPercentage: _fillAnimation.value,
              fillColor: LpgCustomCylinder.fillColorForPercentage(widget.fillPercentage),
            ),
            size: Size(widget.width, widget.height),
          );
        },
      ),
    );
  }
}

class _LpgCylinderPainter extends CustomPainter {
  final double fillPercentage;
  final Color fillColor;

  _LpgCylinderPainter({
    required this.fillPercentage,
    required this.fillColor,
  });

  @override
void paint(Canvas canvas, Size size) {
  final width = size.width;
  final height = size.height;
  final centerX = width / 2;

  final percentage = fillPercentage.clamp(0.0, 100.0).toDouble();

  const navy = Color(0xFF0B2347);
  const softGrey = Color(0xFFF4F5F7);

  final navyPaint = Paint()
    ..color = navy
    ..style = PaintingStyle.fill
    ..isAntiAlias = true;

  final cavityPaint = Paint()
    ..color = softGrey
    ..style = PaintingStyle.fill
    ..isAntiAlias = true;

  final liquidPaint = Paint()
    ..color = fillColor
    ..style = PaintingStyle.fill
    ..isAntiAlias = true;

  final detailStroke = Paint()
    ..color = navy
    ..style = PaintingStyle.stroke
    ..strokeWidth = (width * 0.025).clamp(2.0, 4.0).toDouble()
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..isAntiAlias = true;

  // ------------------------------------------------------------
  // BASE / FOOT RING
  // Broad base associated with a standard 9 kg LPG cylinder.
  // ------------------------------------------------------------

  final basePath = Path()
    ..moveTo(width * 0.20, height * 0.83)
    ..lineTo(width * 0.80, height * 0.83)
    ..quadraticBezierTo(
      width * 0.84,
      height * 0.90,
      width * 0.79,
      height * 0.97,
    )
    ..quadraticBezierTo(
      centerX,
      height * 0.995,
      width * 0.21,
      height * 0.97,
    )
    ..quadraticBezierTo(
      width * 0.16,
      height * 0.90,
      width * 0.20,
      height * 0.83,
    )
    ..close();

  canvas.drawPath(basePath, navyPaint);

  final baseOpening = RRect.fromRectAndRadius(
    Rect.fromLTRB(
      width * 0.28,
      height * 0.895,
      width * 0.72,
      height * 0.95,
    ),
    Radius.circular(width * 0.035),
  );

  canvas.drawRRect(baseOpening, cavityPaint);

  // ------------------------------------------------------------
  // OUTER CYLINDER BODY
  // Wide body, broad shoulders and rounded lower corners.
  // ------------------------------------------------------------

  final outerBodyPath = Path()
    ..moveTo(
      width * 0.34,
      height * 0.27,
    )

    // Left shoulder
    ..cubicTo(
      width * 0.20,
      height * 0.28,
      width * 0.10,
      height * 0.35,
      width * 0.10,
      height * 0.43,
    )

    // Left wall
    ..lineTo(
      width * 0.10,
      height * 0.71,
    )

    // Rounded lower-left body
    ..cubicTo(
      width * 0.10,
      height * 0.81,
      width * 0.18,
      height * 0.86,
      width * 0.29,
      height * 0.87,
    )

    // Bottom body
    ..lineTo(
      width * 0.71,
      height * 0.87,
    )

    // Rounded lower-right body
    ..cubicTo(
      width * 0.82,
      height * 0.86,
      width * 0.90,
      height * 0.81,
      width * 0.90,
      height * 0.71,
    )

    // Right wall
    ..lineTo(
      width * 0.90,
      height * 0.43,
    )

    // Right shoulder
    ..cubicTo(
      width * 0.90,
      height * 0.35,
      width * 0.80,
      height * 0.28,
      width * 0.66,
      height * 0.27,
    )

    // Neck
    ..lineTo(
      width * 0.34,
      height * 0.27,
    )
    ..close();

  canvas.drawPath(outerBodyPath, navyPaint);

  // ------------------------------------------------------------
  // INNER LPG CHAMBER
  // Mirrors the outer body so the fill follows the cylinder shape.
  // ------------------------------------------------------------

  final chamberPath = Path()
    ..moveTo(
      width * 0.39,
      height * 0.315,
    )

    // Inner left shoulder
    ..cubicTo(
      width * 0.27,
      height * 0.32,
      width * 0.16,
      height * 0.38,
      width * 0.16,
      height * 0.45,
    )

    // Inner left wall
    ..lineTo(
      width * 0.16,
      height * 0.70,
    )

    // Inner lower-left curve
    ..cubicTo(
      width * 0.16,
      height * 0.78,
      width * 0.23,
      height * 0.81,
      width * 0.32,
      height * 0.815,
    )

    // Inner bottom
    ..lineTo(
      width * 0.68,
      height * 0.815,
    )

    // Inner lower-right curve
    ..cubicTo(
      width * 0.77,
      height * 0.81,
      width * 0.84,
      height * 0.78,
      width * 0.84,
      height * 0.70,
    )

    // Inner right wall
    ..lineTo(
      width * 0.84,
      height * 0.45,
    )

    // Inner right shoulder
    ..cubicTo(
      width * 0.84,
      height * 0.38,
      width * 0.73,
      height * 0.32,
      width * 0.61,
      height * 0.315,
    )

    ..close();

  canvas.drawPath(chamberPath, cavityPaint);

  // ------------------------------------------------------------
  // LPG LEVEL
  // Bottom-to-top percentage fill, clipped to the chamber.
  // ------------------------------------------------------------

  if (percentage > 0) {
    const chamberTopFraction = 0.315;
    const chamberBottomFraction = 0.815;

    final chamberTop = height * chamberTopFraction;
    final chamberBottom = height * chamberBottomFraction;
    final chamberHeight = chamberBottom - chamberTop;

    final liquidHeight =
        chamberHeight * (percentage / 100.0);

    final liquidTop =
        chamberBottom - liquidHeight;

    canvas.save();

    canvas.clipPath(chamberPath);

    canvas.drawRect(
      Rect.fromLTRB(
        0,
        liquidTop,
        width,
        chamberBottom,
      ),
      liquidPaint,
    );

    canvas.restore();
  }

  // ------------------------------------------------------------
  // CYLINDER NECK
  // Short neck between body and protective collar.
  // ------------------------------------------------------------

  final neckRect = RRect.fromRectAndRadius(
    Rect.fromLTRB(
      width * 0.39,
      height * 0.225,
      width * 0.61,
      height * 0.30,
    ),
    Radius.circular(width * 0.025),
  );

  canvas.drawRRect(neckRect, navyPaint);

  // ------------------------------------------------------------
  // PROTECTIVE COLLAR / GUARDS
  // Two broad side guards surrounding the central valve.
  // ------------------------------------------------------------

  final leftGuard = Path()
    ..moveTo(width * 0.27, height * 0.265)
    ..lineTo(width * 0.27, height * 0.075)
    ..quadraticBezierTo(
      width * 0.27,
      height * 0.025,
      width * 0.34,
      height * 0.025,
    )
    ..lineTo(width * 0.42, height * 0.035)
    ..lineTo(width * 0.40, height * 0.105)
    ..lineTo(width * 0.40, height * 0.255)
    ..close();

  final rightGuard = Path()
    ..moveTo(width * 0.73, height * 0.265)
    ..lineTo(width * 0.73, height * 0.075)
    ..quadraticBezierTo(
      width * 0.73,
      height * 0.025,
      width * 0.66,
      height * 0.025,
    )
    ..lineTo(width * 0.58, height * 0.035)
    ..lineTo(width * 0.60, height * 0.105)
    ..lineTo(width * 0.60, height * 0.255)
    ..close();

  canvas.drawPath(leftGuard, navyPaint);
  canvas.drawPath(rightGuard, navyPaint);

  // ------------------------------------------------------------
  // VALVE ASSEMBLY
  // Central valve visible between the protective guards.
  // ------------------------------------------------------------

  final valveStem = RRect.fromRectAndRadius(
    Rect.fromLTRB(
      width * 0.475,
      height * 0.14,
      width * 0.525,
      height * 0.235,
    ),
    Radius.circular(width * 0.015),
  );

  canvas.drawRRect(valveStem, navyPaint);

  final valveBody = RRect.fromRectAndRadius(
    Rect.fromLTRB(
      width * 0.445,
      height * 0.155,
      width * 0.555,
      height * 0.205,
    ),
    Radius.circular(width * 0.025),
  );

  canvas.drawRRect(valveBody, navyPaint);

  // Valve wheel
  canvas.drawOval(
    Rect.fromLTRB(
      width * 0.40,
      height * 0.095,
      width * 0.60,
      height * 0.145,
    ),
    detailStroke,
  );

  canvas.drawLine(
    Offset(width * 0.43, height * 0.12),
    Offset(width * 0.57, height * 0.12),
    detailStroke,
  );

  canvas.drawLine(
    Offset(centerX, height * 0.10),
    Offset(centerX, height * 0.145),
    detailStroke,
  );
}

  @override
  bool shouldRepaint(_LpgCylinderPainter oldDelegate) {
    return oldDelegate.fillPercentage != fillPercentage ||
        oldDelegate.fillColor != fillColor;
  }
}
