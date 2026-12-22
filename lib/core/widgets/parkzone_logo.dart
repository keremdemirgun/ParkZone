import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/pz_theme.dart';

class SlantedBottomClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height);
    path.lineTo(size.width, size.height - 42);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class ParkZoneLogo extends StatelessWidget {
  final double size;
  final double borderRadius;
  final bool showBackground;

  const ParkZoneLogo({
    super.key,
    this.size = 120,
    this.borderRadius = 24,
    this.showBackground = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: showBackground
          ? BoxDecoration(
              color: Pz.blue,
              borderRadius: BorderRadius.circular(borderRadius),
            )
          : null,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(showBackground ? borderRadius : 0),
        child: CustomPaint(
          size: Size(size, size),
          painter: _ExactLogoPainter(),
        ),
      ),
    );
  }
}

class _ExactLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 200.0;
    canvas.save();
    canvas.scale(scale, scale);

    final outerOvalRect =
        Rect.fromCenter(center: const Offset(100, 166), width: 166, height: 34);
    final innerOvalRect =
        Rect.fromCenter(center: const Offset(100, 166), width: 110, height: 20);

    canvas.drawOval(
      outerOvalRect,
      Paint()
        ..color = const Color(0xFF062AC8)
        ..style = PaintingStyle.fill,
    );
    canvas.drawOval(
      outerOvalRect,
      Paint()
        ..color = const Color(0xFF386BF6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2,
    );
    canvas.drawOval(
      innerOvalRect,
      Paint()
        ..color = const Color(0xFF8AB4FF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.6,
    );

    const pinCenter = Offset(100, 58);
    const pinRadius = 39.0;

    final pinPath = Path()
      ..moveTo(100, 126)
      ..lineTo(66.2, 77.5)
      ..arcTo(
        Rect.fromCircle(center: pinCenter, radius: pinRadius),
        2.618,
        4.1888,
        false,
      )
      ..close();
    canvas.drawPath(pinPath, Paint()..color = Colors.white);
    canvas.drawCircle(pinCenter, 23.5, Paint()..color = const Color(0xFF0535E8));

    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'P',
        style: TextStyle(
          color: Pz.gold,
          fontSize: 32,
          fontWeight: FontWeight.w900,
          fontFamily: 'Roboto',
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        pinCenter.dx - textPainter.width / 2,
        pinCenter.dy - textPainter.height / 2,
      ),
    );

    final carPaint = Paint()
      ..color = Pz.carRed
      ..style = PaintingStyle.fill;

    final roofPath = Path()
      ..moveTo(74, 140)
      ..lineTo(84, 125)
      ..lineTo(116, 125)
      ..lineTo(126, 140)
      ..close();
    canvas.drawPath(roofPath, carPaint);

    final windowPaint = Paint()
      ..color = const Color(0xFFC7DEFF)
      ..style = PaintingStyle.fill;

    canvas.drawPath(
      Path()
        ..moveTo(79.5, 139)
        ..lineTo(86.5, 128.5)
        ..lineTo(98, 128.5)
        ..lineTo(98, 139)
        ..close(),
      windowPaint,
    );

    canvas.drawPath(
      Path()
        ..moveTo(102, 139)
        ..lineTo(102, 128.5)
        ..lineTo(113.5, 128.5)
        ..lineTo(120.5, 139)
        ..close(),
      windowPaint,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(100, 148), width: 72, height: 19),
        const Radius.circular(9.5),
      ),
      carPaint,
    );

    final tirePaint = Paint()..color = const Color(0xFF031766);
    final rimPaint = Paint()..color = Colors.white;

    canvas.drawCircle(const Offset(80, 158), 9.5, tirePaint);
    canvas.drawCircle(const Offset(80, 158), 3.8, rimPaint);
    canvas.drawCircle(const Offset(120, 158), 9.5, tirePaint);
    canvas.drawCircle(const Offset(120, 158), 3.8, rimPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ParkPin extends StatelessWidget {
  final double size;
  final Color color;

  const ParkPin({
    super.key,
    required this.size,
    this.color = Pz.mapBlue,
  });

  @override
  Widget build(BuildContext context) {
    final height = size * 1.25;
    return SizedBox(
      width: size,
      height: height,
      child: Stack(
        children: [
          CustomPaint(
            size: Size(size, height),
            painter: _PinPainter(color),
          ),
          Positioned(
            top: 0,
            left: 0,
            width: size,
            height: size,
            child: Center(
              child: Container(
                width: size * 0.55,
                height: size * 0.55,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  'P',
                  textAlign: TextAlign.center,
                  textHeightBehavior: const TextHeightBehavior(
                    applyHeightToFirstAscent: false,
                    applyHeightToLastDescent: false,
                  ),
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w900,
                    fontSize: size * 0.34,
                    height: 1,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PinPainter extends CustomPainter {
  final Color color;
  _PinPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final center = Offset(r, r);
    final d = size.height - r;
    final alpha = math.acos(r / d);

    final path = Path()
      ..moveTo(r, size.height)
      ..lineTo(r - r * math.sin(alpha), r + r * math.cos(alpha))
      ..arcTo(
        Rect.fromCircle(center: center, radius: r),
        math.pi / 2 + alpha,
        2 * math.pi - 2 * alpha,
        false,
      )
      ..close();

    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _PinPainter oldDelegate) =>
      oldDelegate.color != color;
}

class GoogleG extends StatelessWidget {
  final double size;
  const GoogleG({super.key, this.size = 22});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _GPainter()),
      );
}

class _GPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48, size.height / 48);
    canvas.drawPath(
      Path()
        ..moveTo(24, 9.5)
        ..cubicTo(27.54, 9.5, 30.71, 10.72, 33.21, 13.1)
        ..lineTo(40.06, 6.25)
        ..cubicTo(35.9, 2.38, 30.47, 0, 24, 0)
        ..cubicTo(14.62, 0, 6.51, 5.38, 2.56, 13.22)
        ..lineTo(10.54, 19.41)
        ..cubicTo(12.43, 13.72, 17.74, 9.5, 24, 9.5)
        ..close(),
      Paint()..color = const Color(0xFFEA4335),
    );
    canvas.drawPath(
      Path()
        ..moveTo(46.98, 24.55)
        ..cubicTo(46.98, 22.98, 46.83, 21.46, 46.6, 20)
        ..lineTo(24, 20)
        ..lineTo(24, 29.02)
        ..lineTo(36.94, 29.02)
        ..cubicTo(36.36, 31.98, 34.68, 34.5, 32.16, 36.2)
        ..lineTo(39.89, 42.2)
        ..cubicTo(44.4, 38.02, 46.98, 31.84, 46.98, 24.55)
        ..close(),
      Paint()..color = const Color(0xFF4285F4),
    );
    canvas.drawPath(
      Path()
        ..moveTo(10.53, 28.59)
        ..cubicTo(10.05, 27.14, 9.77, 25.6, 9.77, 24)
        ..cubicTo(9.77, 22.4, 10.04, 20.86, 10.53, 19.41)
        ..lineTo(2.55, 13.22)
        ..cubicTo(0.92, 16.46, 0, 20.12, 0, 24)
        ..cubicTo(0, 27.88, 0.92, 31.54, 2.56, 34.78)
        ..lineTo(10.53, 28.59)
        ..close(),
      Paint()..color = const Color(0xFFFBBC05),
    );
    canvas.drawPath(
      Path()
        ..moveTo(24, 48)
        ..cubicTo(30.48, 48, 35.93, 45.87, 39.89, 42.19)
        ..lineTo(32.16, 36.19)
        ..cubicTo(30.01, 37.64, 27.24, 38.49, 24, 38.49)
        ..cubicTo(17.74, 38.49, 12.43, 34.27, 10.53, 28.58)
        ..lineTo(2.55, 34.77)
        ..cubicTo(6.51, 42.62, 14.62, 48, 24, 48)
        ..close(),
      Paint()..color = const Color(0xFF34A853),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SocialLabel extends StatelessWidget {
  final bool apple;
  const SocialLabel({super.key, required this.apple});

  @override
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            apple
                ? Icon(
                    Icons.apple,
                    size: 22,
                    color: isDark(context) ? Colors.white : Colors.black,
                  )
                : const GoogleG(size: 18),
            const SizedBox(width: 8),
            Text(
              apple ? 'Apple ile' : 'Google ile',
              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );
}
