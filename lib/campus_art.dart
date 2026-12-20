import 'dart:math';
import 'package:flutter/material.dart';

const ink = Color(0xff112f34),
    paper = Color(0xfff8f6ef),
    gold = Color(0xffffc45b),
    teal = Color(0xff00685e),
    fog = Color(0xffdceee5),
    rust = Color(0xff99472f);

/// İzmir kıyılarından esinlenen, çevrimdışı çizilen senaryo kapağı.
class CampusArt extends CustomPainter {
  const CampusArt();
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 380, size.height / 286);
    const light = Color(0xffffefcb),
        orange = Color(0xffec7847),
        red = Color(0xffb84d35),
        pine = Color(0xff154e50),
        jade = Color(0xff348476),
        stone = Color(0xffffce88),
        sun = Color(0xffffefac);
    final brush = Paint();
    final rng = Random(17);
    void box(double x, double y, double w, double h, Color k) =>
        c.drawRect(Rect.fromLTWH(x, y, w, h), brush..color = k);
    void circle(double x, double y, double r, Color k) =>
        c.drawCircle(Offset(x, y), r, brush..color = k);
    void shape(List<double> pts, Color k) {
      final path = Path()..moveTo(pts[0], pts[1]);
      for (var i = 2; i < pts.length; i += 2) {
        path.lineTo(pts[i], pts[i + 1]);
      }
      c.drawPath(path..close(), brush..color = k);
    }

    void arch(double x, double y, double width, double height, Color k) {
      circle(x, y, width / 2, k);
      box(x - width / 2, y, width, height, k);
    }

    void cypress(double x, double base, double h, Color k) {
      box(x - 1.4, base - h * .24, 2.8, h * .24, ink);
      for (final side in [-1, 1]) {
        final w = h * .11 * side;
        c.drawPath(
          Path()
            ..moveTo(x, base - h)
            ..cubicTo(
              x + w * .3,
              base - h * .88,
              x + 1.7 * w,
              base - h * .12,
              x,
              base - h * .13,
            )
            ..close(),
          brush..color = side == 1 ? ink : k,
        );
      }
    }

    const bounds = Rect.fromLTWH(0, 0, 380, 286);
    c.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xff75c4bc), Color(0xffffdf9b), Color(0xfff59161)],
          stops: [0, .43, .7],
        ).createShader(bounds),
    );
    circle(276, 87, 52, sun);
    for (final p in [
      const Offset(5, 51),
      const Offset(242, 104),
      const Offset(321, 70),
      const Offset(68, 99),
    ]) {
      for (int i = 0; i < 5; i++) {
        final left = p.dx + rng.nextDouble() * 40;
        box(
          left,
          p.dy + rng.nextDouble() * 6,
          26 + rng.nextDouble() * 44,
          1 + rng.nextDouble() * 2,
          light,
        );
      }
    }
    for (final o in [
      const Offset(78, 78),
      const Offset(102, 67),
      const Offset(126, 76),
      const Offset(310, 42),
    ]) {
      c.drawPath(
        Path()
          ..moveTo(o.dx - 7, o.dy - 3)
          ..quadraticBezierTo(o.dx - 3, o.dy - 3, o.dx, o.dy)
          ..quadraticBezierTo(o.dx + 3, o.dy - 5, o.dx + 8, o.dy - 5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = ink,
      );
    }
    shape([
      0,
      113,
      34,
      131,
      81,
      104,
      135,
      143,
      213,
      110,
      245,
      125,
      279,
      113,
      316,
      134,
      356,
      107,
      380,
      122,
      380,
      192,
      0,
      192,
    ], const Color(0xff92aca0));
    shape([
      0,
      134,
      41,
      143,
      86,
      130,
      134,
      158,
      230,
      145,
      274,
      159,
      380,
      129,
      380,
      197,
      0,
      197,
    ], const Color(0xff4c9592));
    for (int i = 0; i < 80; i++) {
      final h = 3 + rng.nextDouble() * 12;
      box(i * 5, 169 - h, 4, h, i % 3 == 0 ? stone : light);
    }
    box(0, 169, 380, 70, jade);
    for (int i = 0; i < 72; i++) {
      box(
        rng.nextDouble() * 380,
        169 + rng.nextDouble() * 30,
        rng.nextDouble() * 20,
        1,
        light,
      );
    }
    for (int i = 0; i < 34; i++) {
      circle(i * 12, 209 - rng.nextDouble() * 12, 18, pine);
    }
    // İki kanat ve ortadaki saat kulesi.
    box(65, 154, 250, 67, stone);
    shape([56, 154, 84, 134, 296, 134, 324, 154], red);
    shape([56, 154, 84, 134, 296, 134, 294, 139], orange);
    box(60, 153, 260, 5, ink);
    for (int i = 0; i < 14; i++) {
      final x = 79 + i * 17.0;
      arch(x, 173, 10, 10, pine);
      box(x - 4, 173, 2, 9, teal);
      arch(x, 201, 12, 20, ink);
    }
    box(62, 186, 256, 3, light);
    box(161, 89, 58, 98, light);
    box(204, 89, 15, 98, stone);
    box(157, 90, 66, 6, ink);
    box(177, 66, 26, 20, light);
    box(189, 21, 2, 39, ink);
    shape([191, 22, 214, 28, 191, 34], red);
    shape([157, 90, 190, 42, 223, 90], red);
    shape([157, 90, 190, 42, 199, 90], orange);
    box(163, 98, 4, 49, stone);
    box(210, 98, 4, 49, orange);
    circle(190, 118, 18, ink);
    circle(190, 118, 15, light);
    for (int i = 0; i < 12; i++) {
      final a = pi * i / 6;
      circle(190 + 12.5 * cos(a), 118 + 12.5 * sin(a), .9, pine);
    }
    c.drawPath(
      Path()
        ..moveTo(184, 114)
        ..lineTo(190, 118)
        ..lineTo(198, 111),
      Paint()
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke
        ..color = ink,
    );
    box(128, 170, 124, 51, light);
    box(133, 173, 114, 48, pine);
    shape([118, 169, 190, 137, 262, 169], red);
    shape([128, 166, 190, 139, 252, 166], light);
    shape([144, 163, 190, 144, 236, 163], stone);
    circle(190, 156, 5, red);
    arch(190, 195, 21, 26, ink);
    box(180, 198, 20, 23, orange);
    box(189, 198, 2, 23, red);
    for (final x in [132.0, 150.0, 168.0, 212.0, 230.0, 248.0]) {
      box(x - 4, 172, 8, 49, light);
      box(x + 2, 172, 3, 49, stone);
      box(x - 6, 172, 12, 4, light);
      box(x - 6, 216, 12, 6, light);
    }
    box(0, 222, 380, 64, jade);
    for (int i = 0; i < 4; i++) {
      box(122 - i * 5, 221 + i * 4, 136 + i * 10, 4, light);
      box(122 - i * 5, 224 + i * 4, 136 + i * 10, 1, rust);
    }
    shape([161, 237, 212, 237, 311, 286, 87, 286], stone);
    shape([161, 237, 202, 237, 159, 258, 254, 286, 87, 286], light);
    for (final x in [19.0, 56.0, 89.0, 305.0, 335.0, 373.0]) {
      cypress(x, 233, 80 + rng.nextDouble() * 92, pine);
    }
    for (int side = 0; side < 2; side++) {
      c.save();
      if (side == 1) {
        c.translate(380, 0);
        c.scale(-1, 1);
      }
      for (int i = 0; i < 12; i++) {
        final x = i * 10.0;
        circle(x, 234 + x * .2, 20 + rng.nextDouble() * 12, pine);
        circle(x, 240 + x * .32, 18 + rng.nextDouble() * 21, ink);
        for (int j = 0; j < 3; j++) {
          circle(
            x + rng.nextDouble() * 12,
            228 + x * .3 + rng.nextDouble() * 40,
            1.8,
            j == 0 ? gold : orange,
          );
        }
      }
      for (int i = 0; i < 7; i++) {
        final x = i * 17.0;
        shape([
          x - 6,
          286,
          x - 15,
          252 + rng.nextDouble() * 30,
          x + 7,
          286,
        ], jade);
      }
      c.restore();
    }
  }

  @override
  bool shouldRepaint(CampusArt oldDelegate) => false;
}
