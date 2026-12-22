import 'dart:math' as math;
import 'package:flutter/material.dart';

/// FinLog's lakeside illustration, drawn at the device's native resolution.
class LakeScene extends StatelessWidget {
  const LakeScene({super.key});

  @override
  Widget build(BuildContext context) => const RepaintBoundary(
        child: CustomPaint(painter: _Landscape(), size: Size.infinite),
      );
}

class _Landscape extends CustomPainter {
  const _Landscape();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final random = math.Random(11);
    final brush = Paint();
    final w = size.width;
    final h = size.height;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(
        Offset.zero & size,
        brush
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xffacdfdf), Color(0xffffedc7), Color(0xffffbc7a)],
            stops: [0, .49, .7],
          ).createShader(Offset.zero & size));
    brush.shader = null;

    // Anchor the shoreline to the bottom even on tall tablet layouts.
    final scale = math.min(w / 400, h / 242);
    canvas.translate(0, h - scale * 260);
    canvas.scale(w / 400, scale);
    void fill(Path path, int color) =>
        canvas.drawPath(path, brush..color = Color(color));
    void line(double x, double y, double length, int color,
        [double height = 1]) {
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(x, y, length, height), const Radius.circular(3)),
          brush..color = Color(color));
    }

    canvas.save();
    canvas.translate(292, 99);
    canvas.scale(scale * 400 / w, 1);
    for (final r in [68.0, 54.0, 41.0]) {
      canvas.drawCircle(
          Offset.zero,
          r,
          brush
            ..color =
                r == 41 ? const Color(0xffffaa55) : const Color(0x30fffad8));
    }
    canvas.restore();
    for (final cloud in [
      (24.0, 103.0, 43.0),
      (188.0, 83.0, 28.0),
      (318.0, 91.0, 54.0),
      (126.0, 115.0, 36.0)
    ]) {
      final (x, y, l) = cloud;
      line(x, y, l, 0xbffff8df, 2);
      line(x + 9, y - 3, l * .55, 0x99fff8df, 2);
      line(x + l * .75, y + 4, l * .5, 0x88fff8df);
    }
    fill(
        Path()
          ..moveTo(0, 122)
          ..lineTo(58, 107)
          ..quadraticBezierTo(102, 136, 145, 93)
          ..lineTo(160, 83)
          ..lineTo(173, 85)
          ..quadraticBezierTo(235, 135, 272, 119)
          ..lineTo(321, 102)
          ..lineTo(359, 116)
          ..lineTo(400, 90)
          ..lineTo(400, 180)
          ..lineTo(0, 180),
        0xff8fbab0);
    fill(
        Path()
          ..moveTo(0, 102)
          ..cubicTo(75, 89, 87, 162, 192, 137)
          ..cubicTo(233, 122, 240, 165, 326, 121)
          ..lineTo(400, 109)
          ..lineTo(400, 176)
          ..lineTo(0, 176),
        0xff549f99);
    fill(
        Path()
          ..moveTo(400, 82)
          ..cubicTo(364, 89, 339, 133, 317, 134)
          ..quadraticBezierTo(292, 135, 228, 167)
          ..lineTo(400, 173),
        0xff267b78);
    fill(
        Path()
          ..moveTo(0, 120)
          ..cubicTo(55, 112, 74, 145, 128, 150)
          ..quadraticBezierTo(190, 154, 210, 168)
          ..lineTo(0, 169),
        0xff1b6a65);

    const lake = Rect.fromLTWH(0, 166, 400, 94);
    canvas.drawRect(
        lake,
        brush
          ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xffa9d9c6),
                Color(0xff48a99f),
                Color(0xff147c78)
              ]).createShader(lake));
    brush.shader = null;
    for (var i = 0; i < 85; i++) {
      line(
          random.nextDouble() * 400,
          168 + random.nextDouble() * 86,
          3 + random.nextDouble() * 28,
          i.isEven ? 0x55ecffe4 : 0x33217071,
          1.2);
    }
    for (var i = 0; i < 25; i++) {
      final length = 8 + random.nextDouble() * 30;
      line(292 - length / 2 + (random.nextDouble() - .5) * (14 + i),
          166 + i * 2.3, length, 0xbaffdf96, 1.6);
    }
    for (final bird in [
      (221.0, 62.0, 6.0),
      (240.0, 53.0, 4.5),
      (241.0, 73.0, 3.5)
    ]) {
      final (x, y, r) = bird;
      fill(
          Path()
            ..moveTo(x - r, y)
            ..quadraticBezierTo(x - r * .4, y - 1, x, y + 2)
            ..quadraticBezierTo(x + r * .4, y - 2, x + r, y - 1)
            ..quadraticBezierTo(x + r * .4, y, x, y + 4)
            ..quadraticBezierTo(x - r * .5, y, x - r, y),
          0xff174d48);
    }

    // Two sails, hull and their reflection.
    line(222, 134, 1.4, 0xff173f3e, 63);
    fill(
        Path()
          ..moveTo(220, 135)
          ..quadraticBezierTo(210, 164, 185, 192)
          ..lineTo(220, 192),
        0xfffff7db);
    fill(
        Path()
          ..moveTo(225, 148)
          ..lineTo(245, 191)
          ..lineTo(225, 191),
        0xffff9458);
    fill(
        Path()
          ..moveTo(184, 195)
          ..quadraticBezierTo(220, 199, 252, 194)
          ..lineTo(243, 202)
          ..lineTo(194, 202),
        0xff073f3e);
    for (var i = 0; i < 6; i++) {
      line(191 + random.nextDouble() * 17, 204 + i * 3,
          28 + random.nextDouble() * 13, i == 0 ? 0x8813514f : 0x77fff2bb, 1.5);
    }

    void shore(int color) {
      fill(
          Path()
            ..moveTo(0, 133)
            ..cubicTo(80, 142, 66, 178, 151, 184)
            ..lineTo(0, 185),
          color);
      for (var i = 0; i < 34; i++) {
        final x = random.nextDouble() * 105;
        final y = 137 + x * .41;
        final height = (1 - x / 120) * (20 + random.nextDouble() * 46);
        fill(
            Path()
              ..moveTo(x - 6, y + 4)
              ..lineTo(x, y - height)
              ..lineTo(x + 7, y + 5),
            color);
      }
    }

    shore(0xff104f4d);
    canvas.save();
    canvas.translate(400, 9);
    canvas.scale(-.77, 1);
    shore(0xff105955);
    canvas.restore();

    // Foreground foliage.
    for (final side in [1, -1]) {
      canvas.save();
      if (side == -1) {
        canvas.translate(400, 0);
        canvas.scale(-1, 1);
      }
      for (var i = 0; i < 32; i++) {
        final x = random.nextDouble() * 172;
        final y = 218 + x * .36;
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(random.nextDouble() * 1.9 - .5);
        final length = 16 + random.nextDouble() * 44;
        fill(
            Path()
              ..moveTo(0, 10)
              ..quadraticBezierTo(-19, -length * .65, 0, -length)
              ..quadraticBezierTo(14, -length * .53, 0, 10),
            [0xff106459, 0xff0d5249, 0xff348476][i % 3]);
        canvas.restore();
      }
      fill(
          Path()
            ..moveTo(0, 182)
            ..quadraticBezierTo(66, 235, 196, 260)
            ..lineTo(0, 260),
          0xff083f3e);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Landscape oldDelegate) => false;
}
