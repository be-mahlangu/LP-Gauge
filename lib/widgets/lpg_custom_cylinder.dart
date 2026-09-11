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

    // Cylinder dimensions
    final handleWidth = width * 0.6;
    final handleHeight = height * 0.12;
    final handleTopRadius = width * 0.08;

    final shoulderTopWidth = width * 0.5;
    final shoulderBottomWidth = width * 0.75;
    final shoulderHeight = height * 0.15;

    final bodyHeight = height * 0.55;
    final bodyRadius = width * 0.375;

    final baseHeight = height * 0.12;
    final baseRadius = width * 0.38;

    // Stroke and fill paints
    final strokePaint = Paint()
      ..color = const Color(0xFF3D485E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;

    final emptyPaint = Paint()
      ..color = const Color(0xFFF4F5F7)
      ..style = PaintingStyle.fill;

    // Starting positions
    double currentY = 0;

    // 1. Handle/Collar (at top)
    final handlePath = Path();
    handlePath.moveTo((width - handleWidth) / 2, currentY);
    handlePath.quadraticBezierTo(
      (width - handleWidth) / 2 - handleTopRadius,
      currentY + handleHeight / 2,
      (width - handleWidth) / 2,
      currentY + handleHeight,
    );
    handlePath.lineTo((width + handleWidth) / 2, currentY + handleHeight);
    handlePath.quadraticBezierTo(
      (width + handleWidth) / 2 + handleTopRadius,
      currentY + handleHeight / 2,
      (width + handleWidth) / 2,
      currentY,
    );
    handlePath.close();
    
    canvas.drawPath(handlePath, emptyPaint);
    canvas.drawPath(handlePath, strokePaint);

    currentY += handleHeight;

    // 2. Shoulder/Neck (tapered from narrow to wider)
    final shoulderStartX = (width - shoulderTopWidth) / 2;
    final shoulderStartXRight = (width + shoulderTopWidth) / 2;
    final shoulderEndX = (width - shoulderBottomWidth) / 2;
    final shoulderEndXRight = (width + shoulderBottomWidth) / 2;

    final shoulderPath = Path();
    shoulderPath.moveTo(shoulderStartX, currentY);
    shoulderPath.lineTo(shoulderEndX, currentY + shoulderHeight);
    shoulderPath.lineTo(shoulderEndXRight, currentY + shoulderHeight);
    shoulderPath.lineTo(shoulderStartXRight, currentY);
    shoulderPath.close();

    canvas.drawPath(shoulderPath, emptyPaint);
    canvas.drawPath(shoulderPath, strokePaint);

    currentY += shoulderHeight;

    // 3. Main Body (rounded cylinder)
    final bodyCenterX = width / 2;
    final bodyTopY = currentY;
    final bodyBottomY = currentY + bodyHeight;
    final bodyLeftX = bodyCenterX - bodyRadius;
    final bodyRightX = bodyCenterX + bodyRadius;

    // Calculate fill height based on percentage (bottom-to-top)
    final fillHeight = (bodyHeight * fillPercentage) / 100;
    final fillTopY = bodyBottomY - fillHeight;

    // Draw body outline
    final bodyPath = Path();
    // Top of body (flat)
    bodyPath.lineTo(bodyCenterX - bodyRadius * 0.9, bodyTopY);
    // Left side (curve)
    bodyPath.quadraticBezierTo(
      bodyLeftX,
      bodyTopY + bodyHeight * 0.25,
      bodyLeftX,
      bodyTopY + bodyHeight * 0.5,
    );
    // Left side (bottom part)
    bodyPath.quadraticBezierTo(
      bodyLeftX,
      bodyBottomY - bodyHeight * 0.25,
      bodyCenterX - bodyRadius * 0.95,
      bodyBottomY,
    );
    // Right side (bottom to top)
    bodyPath.quadraticBezierTo(
      bodyRightX,
      bodyBottomY - bodyHeight * 0.25,
      bodyRightX,
      bodyTopY + bodyHeight * 0.5,
    );
    // Right side (top part)
    bodyPath.quadraticBezierTo(
      bodyRightX,
      bodyTopY + bodyHeight * 0.25,
      bodyCenterX + bodyRadius * 0.9,
      bodyTopY,
    );
    bodyPath.close();

    // Draw empty body first
    canvas.drawPath(bodyPath, emptyPaint);

    // Draw fill (clipped to body)
    if (fillPercentage > 0) {
      final fillPath = Path();
      fillPath.addRect(Rect.fromLTRB(
        bodyLeftX * 0.95,
        fillTopY,
        bodyRightX * 0.95,
        bodyBottomY,
      ));

      // Clip fill to body shape
      final fillWithBody = Path.combine(
        PathOperation.intersect,
        bodyPath,
        fillPath,
      );
      canvas.drawPath(fillWithBody, fillPaint);
    }

    // Draw body outline
    canvas.drawPath(bodyPath, strokePaint);

    currentY = bodyBottomY;

    // 4. Base
    const baseBottomRadius = 0.35;
    
    final basePath = Path();
    basePath.moveTo(bodyCenterX - baseRadius, currentY);
    basePath.quadraticBezierTo(
      bodyCenterX - baseRadius * 1.1,
      currentY + baseHeight * 0.5,
      bodyCenterX - baseRadius * baseBottomRadius,
      currentY + baseHeight,
    );
    basePath.lineTo(
      bodyCenterX + baseRadius * baseBottomRadius,
      currentY + baseHeight,
    );
    basePath.quadraticBezierTo(
      bodyCenterX + baseRadius * 1.1,
      currentY + baseHeight * 0.5,
      bodyCenterX + baseRadius,
      currentY,
    );
    basePath.close();

    canvas.drawPath(basePath, emptyPaint);
    canvas.drawPath(basePath, strokePaint);
  }

  @override
  bool shouldRepaint(_LpgCylinderPainter oldDelegate) {
    return oldDelegate.fillPercentage != fillPercentage ||
        oldDelegate.fillColor != fillColor;
  }
}
