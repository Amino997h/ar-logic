import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../data/models/ar_models.dart';

class ProceduralCreaturePainter extends CustomPainter {
  final CreatureType type;
  final CreatureBehavior behavior;
  final double time;
  final bool excited;

  ProceduralCreaturePainter({
    required this.type,
    required this.behavior,
    required this.time,
    this.excited = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.62);
    final info = CreatureInfo.byType(type);

    double bobY = 0;
    double tilt = 0;
    double walkPhase = 0;

    switch (behavior) {
      case CreatureBehavior.idle:
        bobY = math.sin(time * 2.5) * 4;
        break;
      case CreatureBehavior.walking:
        bobY = -math.sin(time * 6.0).abs() * 8;
        walkPhase = math.sin(time * 6.0);
        tilt = math.sin(time * 3.0) * 0.05;
        break;
      case CreatureBehavior.sitting:
        bobY = 10 + math.sin(time * 1.8) * 2;
        break;
      case CreatureBehavior.sleeping:
        bobY = 18 + math.sin(time * 1.2) * 1.5;
        tilt = -0.08;
        break;
      case CreatureBehavior.action:
        bobY = -math.sin(time * 8.0).abs() * 24;
        tilt = math.sin(time * 8.0) * 0.14;
        break;
    }

    if (excited) {
      bobY -= 12 * math.sin(time * 12).abs();
    }

    // Ground contact shadow
    final shadowScale = (1.0 - (bobY.abs() / 90)).clamp(0.45, 1.0);
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.48)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, size.height * 0.79),
        width: 112 * shadowScale,
        height: 26 * shadowScale,
      ),
      shadowPaint,
    );

    canvas.save();
    canvas.translate(center.dx, center.dy + bobY);
    canvas.rotate(tilt);

    switch (type) {
      case CreatureType.cat:
        _drawCat(canvas, info.color, walkPhase);
        break;
      case CreatureType.dog:
        _drawDog(canvas, info.color, walkPhase);
        break;
      case CreatureType.dinosaur:
        _drawDino(canvas, info.color, walkPhase);
        break;
      case CreatureType.bird:
        _drawBird(canvas, info.color, walkPhase);
        break;
    }

    canvas.restore();

    if (behavior == CreatureBehavior.sleeping) {
      _drawZzz(canvas, Offset(center.dx + 38, center.dy - 58));
    }
  }

  void _drawCat(Canvas canvas, Color base, double walkPhase) {
    final bodyPaint = Paint()..color = base;
    final darkPaint = Paint()..color = const Color(0xFF4E342E);
    final bellyPaint = Paint()..color = const Color(0xFFFFF3E0);

    // Tail
    final tailPath = Path()
      ..moveTo(28, 12)
      ..quadraticBezierTo(
        68,
        -10 + math.sin(time * 4) * 18,
        54,
        -40 + math.cos(time * 4) * 10,
      );
    canvas.drawPath(
      tailPath,
      Paint()
        ..color = base
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round,
    );

    // Legs
    if (behavior != CreatureBehavior.sleeping) {
      _drawLeg(canvas, Offset(-22 + walkPhase * 10, 26), base, 10, 28);
      _drawLeg(canvas, Offset(18 - walkPhase * 10, 26), base, 10, 28);
    }

    // Body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-40, -16, 78, 48),
        const Radius.circular(24),
      ),
      bodyPaint,
    );
    canvas.drawOval(const Rect.fromLTWH(-24, -4, 42, 30), bellyPaint);

    // Head
    canvas.drawCircle(const Offset(-28, -28), 26, bodyPaint);

    // Ears
    final leftEar = Path()
      ..moveTo(-48, -40)
      ..lineTo(-44, -68)
      ..lineTo(-26, -50)
      ..close();
    final rightEar = Path()
      ..moveTo(-22, -50)
      ..lineTo(-10, -68)
      ..lineTo(-4, -38)
      ..close();
    canvas.drawPath(leftEar, bodyPaint);
    canvas.drawPath(rightEar, bodyPaint);

    // Eyes
    if (behavior == CreatureBehavior.sleeping) {
      _drawClosedEyes(canvas, const Offset(-36, -30), const Offset(-20, -30));
    } else {
      canvas.drawCircle(const Offset(-36, -30), 3.8, darkPaint);
      canvas.drawCircle(const Offset(-20, -30), 3.8, darkPaint);
      canvas.drawCircle(const Offset(-37, -31), 1.3, Paint()..color = Colors.white);
      canvas.drawCircle(const Offset(-21, -31), 1.3, Paint()..color = Colors.white);
    }

    // Nose
    canvas.drawCircle(const Offset(-28, -22), 3.2, Paint()..color = const Color(0xFFF06292));
  }

  void _drawDog(Canvas canvas, Color base, double walkPhase) {
    final bodyPaint = Paint()..color = base;
    final earPaint = Paint()..color = const Color(0xFF5D4037);
    final muzzlePaint = Paint()..color = const Color(0xFFD7CCC8);

    // Wagging tail
    canvas.drawLine(
      const Offset(34, 6),
      Offset(60, -18 + math.sin(time * 9) * 14),
      Paint()
        ..color = earPaint.color
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round,
    );

    if (behavior != CreatureBehavior.sleeping) {
      _drawLeg(canvas, Offset(-24 + walkPhase * 9, 26), base, 11, 28);
      _drawLeg(canvas, Offset(18 - walkPhase * 9, 26), base, 11, 28);
    }

    // Body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-44, -14, 86, 48),
        const Radius.circular(24),
      ),
      bodyPaint,
    );

    // Head
    canvas.drawCircle(const Offset(-32, -26), 27, bodyPaint);

    // Floppy ears
    canvas.drawOval(const Rect.fromLTWH(-58, -32, 14, 34), earPaint);
    canvas.drawOval(const Rect.fromLTWH(-18, -32, 14, 34), earPaint);

    // Muzzle
    canvas.drawOval(const Rect.fromLTWH(-46, -24, 28, 18), muzzlePaint);
    canvas.drawCircle(const Offset(-32, -19), 4.5, Paint()..color = Colors.black87);

    // Eyes
    if (behavior == CreatureBehavior.sleeping) {
      _drawClosedEyes(canvas, const Offset(-41, -33), const Offset(-23, -33));
    } else {
      canvas.drawCircle(const Offset(-41, -33), 3.8, Paint()..color = Colors.black87);
      canvas.drawCircle(const Offset(-23, -33), 3.8, Paint()..color = Colors.black87);
    }
  }

  void _drawDino(Canvas canvas, Color base, double walkPhase) {
    final bodyPaint = Paint()..color = base;
    final spikePaint = Paint()..color = const Color(0xFF15803D);
    final bellyPaint = Paint()..color = const Color(0xFFBBF7D0);

    // Spikes
    for (int i = 0; i < 4; i++) {
      final x = -6.0 + i * 16;
      final spike = Path()
        ..moveTo(x, -16 + i * 3)
        ..lineTo(x + 8, -30 + i * 4)
        ..lineTo(x + 16, -12 + i * 3)
        ..close();
      canvas.drawPath(spike, spikePaint);
    }

    // Tail
    final tail = Path()
      ..moveTo(22, 6)
      ..lineTo(74, -2 + math.sin(time * 4) * 6)
      ..lineTo(28, 28)
      ..close();
    canvas.drawPath(tail, bodyPaint);

    if (behavior != CreatureBehavior.sleeping) {
      _drawLeg(canvas, Offset(-16 + walkPhase * 11, 24), base, 14, 30);
      _drawLeg(canvas, Offset(14 - walkPhase * 11, 24), base, 14, 30);
    }

    // Body
    canvas.drawOval(const Rect.fromLTWH(-36, -18, 72, 54), bodyPaint);
    canvas.drawOval(const Rect.fromLTWH(-26, -2, 40, 32), bellyPaint);

    // Neck & head
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-52, -56, 48, 34),
        const Radius.circular(14),
      ),
      bodyPaint,
    );

    // Eye
    if (behavior == CreatureBehavior.sleeping) {
      _drawClosedEyes(canvas, const Offset(-38, -42), const Offset(-26, -42));
    } else {
      canvas.drawCircle(const Offset(-36, -43), 4.5, Paint()..color = Colors.white);
      canvas.drawCircle(const Offset(-37, -43), 2.5, Paint()..color = Colors.black);
    }

    // Roar wave
    if (behavior == CreatureBehavior.action) {
      final wavePaint = Paint()
        ..color = Colors.cyanAccent.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      canvas.drawArc(
        const Rect.fromLTWH(-86, -54, 34, 34),
        2.3,
        1.7,
        false,
        wavePaint,
      );
    }
  }

  void _drawBird(Canvas canvas, Color base, double walkPhase) {
    final bodyPaint = Paint()..color = base;
    final wingPaint = Paint()..color = const Color(0xFF0284C7);
    final beakPaint = Paint()..color = const Color(0xFFFBBF24);

    final flap = behavior == CreatureBehavior.action
        ? math.sin(time * 16) * 24
        : math.sin(time * 4) * 6;

    // Legs
    canvas.drawLine(const Offset(-8, 22), const Offset(-10, 42), beakPaint..strokeWidth = 4);
    canvas.drawLine(const Offset(10, 22), const Offset(12, 42), beakPaint..strokeWidth = 4);

    // Body
    canvas.drawOval(const Rect.fromLTWH(-36, -24, 72, 54), bodyPaint);

    // Wing
    final wing = Path()
      ..moveTo(-4, -8)
      ..quadraticBezierTo(44, -36 - flap, 46, 12 - flap * 0.4)
      ..quadraticBezierTo(18, 24, -4, 12)
      ..close();
    canvas.drawPath(wing, wingPaint);

    // Head
    canvas.drawCircle(const Offset(-22, -26), 22, bodyPaint);

    // Beak
    final beak = Path()
      ..moveTo(-42, -28)
      ..lineTo(-62, -20)
      ..lineTo(-42, -14)
      ..close();
    canvas.drawPath(beak, beakPaint);

    // Eye
    canvas.drawCircle(const Offset(-28, -30), 3.6, Paint()..color = Colors.black87);
    canvas.drawCircle(const Offset(-29, -31), 1.2, Paint()..color = Colors.white);
  }

  void _drawLeg(Canvas canvas, Offset topLeft, Color color, double w, double h) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(topLeft.dx, topLeft.dy, w, h),
        const Radius.circular(6),
      ),
      Paint()..color = color.withValues(alpha: 0.92),
    );
  }

  void _drawClosedEyes(Canvas canvas, Offset left, Offset right) {
    final p = Paint()
      ..color = Colors.black87
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(left + const Offset(-5, 0), left + const Offset(5, 0), p);
    canvas.drawLine(right + const Offset(-5, 0), right + const Offset(5, 0), p);
  }

  void _drawZzz(Canvas canvas, Offset origin) {
    final tp = TextPainter(
      text: TextSpan(
        text: 'Zzz',
        style: TextStyle(
          color: Colors.cyanAccent.withValues(alpha: 0.55 + math.sin(time * 2) * 0.35),
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, origin + Offset(0, -math.sin(time * 2) * 6));
  }

  @override
  bool shouldRepaint(covariant ProceduralCreaturePainter oldDelegate) {
    return oldDelegate.time != time ||
        oldDelegate.type != type ||
        oldDelegate.behavior != behavior ||
        oldDelegate.excited != excited;
  }
}
